# 3.25 is what Debian 12 ships: the oldest CMake we promise to support.
cmake_minimum_required(VERSION 3.25)

project(slug
  VERSION 0.2.0
  DESCRIPTION "Turn any text into a clean, URL-friendly slug"
  HOMEPAGE_URL "https://github.com/your-user/slug"
  LANGUAGES CXX
)

include(GNUInstallDirs)
include(GenerateExportHeader)
include(CMakePackageConfigHelpers)

# When another project (or a vcpkg port) builds slug, it may want just the
# library, and not install anything.
option(SLUG_BUILD_CLI "Build the slug command-line tool" ${PROJECT_IS_TOP_LEVEL})
option(SLUG_INSTALL "Generate install rules for slug" ${PROJECT_IS_TOP_LEVEL})

# Dependencies come from vcpkg (see vcpkg.json): configure with
#   -DCMAKE_TOOLCHAIN_FILE=$VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake
# anyascii isn't in vcpkg's registry; it's built by the overlay port in ports/.
find_package(anyascii CONFIG REQUIRED)
if(SLUG_BUILD_CLI)
  find_package(CLI11 CONFIG REQUIRED)
endif()

# Strict warnings for our own targets, but only when slug is the project being
# built: never impose warning flags on projects that consume slug. Turning
# them into errors is up to the build (see CMakePresets.json).
function(slug_warnings target)
  if(PROJECT_IS_TOP_LEVEL)
    if(MSVC)
      # /permissive-: standard conformance. /utf-8: our sources are UTF-8.
      target_compile_options(${target} PRIVATE /W4 /permissive- /utf-8)
      # MSVC flags standard functions such as strerror() as "unsafe" (C4996)
      # and suggests non-portable *_s replacements. We stay portable.
      target_compile_definitions(${target} PRIVATE _CRT_SECURE_NO_WARNINGS)
    else()
      target_compile_options(${target} PRIVATE
        -Wall -Wextra -Wpedantic -Wshadow -Wconversion -Wsign-conversion
        -Wnon-virtual-dtor -Wold-style-cast -Wcast-qual -Wformat=2
        -Woverloaded-virtual -Wnull-dereference
      )
    endif()
  endif()
endfunction()

# The library. Code that uses it links to slug::slug. Static by default;
# -DBUILD_SHARED_LIBS=ON builds a shared library.
add_library(slug src/slug.cpp)
add_library(slug::slug ALIAS slug)
target_include_directories(slug
  PUBLIC
    $<BUILD_INTERFACE:${PROJECT_SOURCE_DIR}/include>
    $<BUILD_INTERFACE:${PROJECT_BINARY_DIR}/include> # the generated slug_export.hpp
    $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>
  PRIVATE src
)
target_link_libraries(slug PRIVATE anyascii::anyascii)
# C++20, without compiler-specific extensions, for this target and its users.
target_compile_features(slug PUBLIC cxx_std_20)
set_target_properties(slug PROPERTIES
  CXX_EXTENSIONS OFF
  # Export only what is marked SLUG_EXPORT (Windows DLLs work this way anyway).
  CXX_VISIBILITY_PRESET hidden
  VISIBILITY_INLINES_HIDDEN ON
  VERSION ${PROJECT_VERSION}
  # The ABI version in the file name: libslug.so.0.1. Before 1.0, a minor
  # release may break compatibility (SemVer), so it is part of the SOVERSION.
  SOVERSION ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
)
# Writes slug/slug_export.hpp, defining SLUG_EXPORT for this compiler and platform.
generate_export_header(slug EXPORT_FILE_NAME ${PROJECT_BINARY_DIR}/include/slug/slug_export.hpp)
if(NOT BUILD_SHARED_LIBS)
  # Users of the static library must not expect a DLL (dllimport on Windows).
  target_compile_definitions(slug PUBLIC SLUG_STATIC_DEFINE)
endif()
# The version has one source of truth: project(VERSION) above.
target_compile_definitions(slug PRIVATE SLUG_VERSION="${PROJECT_VERSION}")
slug_warnings(slug)

# The command-line tool, installed as `slug`.
if(SLUG_BUILD_CLI)
  add_executable(slug-cli cli/main.cpp)
  target_link_libraries(slug-cli PRIVATE slug::slug CLI11::CLI11)
  set_target_properties(slug-cli PROPERTIES OUTPUT_NAME slug CXX_EXTENSIONS OFF)
  # With a shared libslug, find it next to the installed program: ../lib.
  if(APPLE)
    set_target_properties(slug-cli PROPERTIES INSTALL_RPATH "@loader_path/../${CMAKE_INSTALL_LIBDIR}")
  elseif(UNIX)
    set_target_properties(slug-cli PROPERTIES INSTALL_RPATH "$ORIGIN/../${CMAKE_INSTALL_LIBDIR}")
  endif()
  slug_warnings(slug-cli)
endif()

# Installation: cmake --install build --prefix <dir>
# Two components: "dev" (library, headers, CMake package) and "cli" (the
# program and its manual page). cmake --install --component cli installs one.
if(SLUG_INSTALL)
  install(TARGETS slug
    EXPORT slugTargets
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR} COMPONENT dev
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR} COMPONENT dev
    ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR} COMPONENT dev
  )
  install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR} COMPONENT dev)
  install(FILES ${PROJECT_BINARY_DIR}/include/slug/slug_export.hpp
    DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}/slug COMPONENT dev)
  foreach(component dev cli)
    install(FILES LICENSE README.md CHANGELOG.md
      DESTINATION ${CMAKE_INSTALL_DOCDIR} COMPONENT ${component})
  endforeach()
  if(SLUG_BUILD_CLI)
    install(TARGETS slug-cli RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR} COMPONENT cli)
    install(FILES docs/slug.1 DESTINATION ${CMAKE_INSTALL_MANDIR}/man1 COMPONENT cli)
  endif()

  # For CMake users: find_package(slug) and target slug::slug.
  set(config_dir ${CMAKE_INSTALL_DATADIR}/slug)
  install(EXPORT slugTargets NAMESPACE slug:: DESTINATION ${config_dir} COMPONENT dev)
  configure_package_config_file(cmake/slugConfig.cmake.in
    ${PROJECT_BINARY_DIR}/slugConfig.cmake INSTALL_DESTINATION ${config_dir})
  # Before 1.0, only versions with the same minor number are compatible.
  write_basic_package_version_file(${PROJECT_BINARY_DIR}/slugConfigVersion.cmake
    COMPATIBILITY SameMinorVersion)
  install(FILES ${PROJECT_BINARY_DIR}/slugConfig.cmake ${PROJECT_BINARY_DIR}/slugConfigVersion.cmake
    DESTINATION ${config_dir} COMPONENT dev)
endif()

# Tests: only when slug is the top-level project, not when another project
# pulls it in with add_subdirectory() or FetchContent.
if(PROJECT_IS_TOP_LEVEL)
  include(CTest) # adds the BUILD_TESTING option, ON by default
  if(BUILD_TESTING)
    add_subdirectory(tests)
  endif()
endif()
