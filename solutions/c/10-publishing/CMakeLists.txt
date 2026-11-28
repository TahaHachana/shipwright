# 3.25 is what Debian 12 ships: the oldest CMake we promise to support.
cmake_minimum_required(VERSION 3.25)

project(slug
  VERSION 0.1.0
  DESCRIPTION "Turn any text into a clean, URL-friendly slug"
  HOMEPAGE_URL "https://github.com/your-user/slug"
  LANGUAGES C
)

include(GNUInstallDirs)
include(GenerateExportHeader)
include(CMakePackageConfigHelpers)

# Install rules by default only when slug is the top-level project: a project
# that embeds slug with FetchContent decides what it installs.
option(SLUG_INSTALL "Generate install rules for slug" ${PROJECT_IS_TOP_LEVEL})

# anyascii transliterates Unicode to ASCII. C has no standard package
# manager, so we fetch the exact release from source, verified by its SHA-256.
include(FetchContent)
FetchContent_Declare(anyascii
  URL https://github.com/anyascii/anyascii/archive/refs/tags/0.3.3.tar.gz
  URL_HASH SHA256=cdd3caa392e37bed1d829343050345218a324e5ed2f5c5bd263458bcbe00d337
  DOWNLOAD_EXTRACT_TIMESTAMP TRUE
  # Upstream's impl/c/CMakeLists.txt also builds a program and a test, and
  # requires compatibility with CMake < 3.5, which CMake 4 removed. Point
  # SOURCE_SUBDIR at a directory without a CMakeLists.txt: CMake then only
  # downloads, and we compile the one file we need ourselves.
  SOURCE_SUBDIR do-not-build
)
FetchContent_MakeAvailable(anyascii)

# Third-party code gets its own target: our warning settings don't apply to it.
# An OBJECT library: its compiled code ends up inside libslug itself.
add_library(slug_anyascii OBJECT ${anyascii_SOURCE_DIR}/impl/c/anyascii.c)
target_include_directories(slug_anyascii PUBLIC ${anyascii_SOURCE_DIR}/impl/c)
set_target_properties(slug_anyascii PROPERTIES
  POSITION_INDEPENDENT_CODE ON
  COMPILE_WARNING_AS_ERROR OFF
  # Don't export anyascii's symbols from a shared libslug: they would clash
  # with a program's own copy of anyascii.
  C_VISIBILITY_PRESET hidden
)

# Strict warnings for our own targets, but only when slug is the project being
# built: never impose warning flags on projects that consume slug. Turning
# them into errors is up to the build (see CMakePresets.json).
function(slug_warnings target)
  if(PROJECT_IS_TOP_LEVEL)
    if(MSVC)
      target_compile_options(${target} PRIVATE /W4)
      # MSVC flags standard functions such as strerror() as "unsafe" (C4996)
      # and suggests non-portable *_s replacements. We stay portable.
      target_compile_definitions(${target} PRIVATE _CRT_SECURE_NO_WARNINGS)
    else()
      target_compile_options(${target} PRIVATE
        -Wall -Wextra -Wpedantic -Wshadow -Wconversion -Wsign-conversion
        -Wstrict-prototypes -Wmissing-prototypes -Wcast-qual -Wformat=2
      )
    endif()
  endif()
endfunction()

# The library. Code that uses it links to slug::slug. Static by default;
# -DBUILD_SHARED_LIBS=ON builds a shared library.
add_library(slug src/slug.c)
add_library(slug::slug ALIAS slug)
target_include_directories(slug
  PUBLIC
    $<BUILD_INTERFACE:${PROJECT_SOURCE_DIR}/include>
    $<BUILD_INTERFACE:${PROJECT_BINARY_DIR}/include> # the generated slug_export.h
    $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>
  PRIVATE src
)
# BUILD_INTERFACE: link the objects in, without making anyascii part of the
# library's public interface.
target_link_libraries(slug PRIVATE $<BUILD_INTERFACE:slug_anyascii>)
# C11, without compiler-specific extensions, for this target and its users.
target_compile_features(slug PUBLIC c_std_11)
set_target_properties(slug PROPERTIES
  C_EXTENSIONS OFF
  # Export only what is marked SLUG_EXPORT (Windows DLLs work this way anyway).
  C_VISIBILITY_PRESET hidden
  VERSION ${PROJECT_VERSION}
  # The ABI version in the file name: libslug.so.0.1. Before 1.0, a minor
  # release may break compatibility (SemVer), so it is part of the SOVERSION.
  SOVERSION ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
)
# Writes slug/slug_export.h, defining SLUG_EXPORT for this compiler and platform.
generate_export_header(slug EXPORT_FILE_NAME ${PROJECT_BINARY_DIR}/include/slug/slug_export.h)
if(NOT BUILD_SHARED_LIBS)
  # Users of the static library must not expect a DLL (dllimport on Windows).
  target_compile_definitions(slug PUBLIC SLUG_STATIC_DEFINE)
endif()
# The version has one source of truth: project(VERSION) above.
target_compile_definitions(slug PRIVATE SLUG_VERSION="${PROJECT_VERSION}")
slug_warnings(slug)

# The command-line tool, installed as `slug`.
add_executable(slug-cli cli/main.c)
target_link_libraries(slug-cli PRIVATE slug::slug)
set_target_properties(slug-cli PROPERTIES OUTPUT_NAME slug C_EXTENSIONS OFF)
# With a shared libslug, find it next to the installed program: ../lib.
if(APPLE)
  set_target_properties(slug-cli PROPERTIES INSTALL_RPATH "@loader_path/../${CMAKE_INSTALL_LIBDIR}")
elseif(UNIX)
  set_target_properties(slug-cli PROPERTIES INSTALL_RPATH "$ORIGIN/../${CMAKE_INSTALL_LIBDIR}")
endif()
slug_warnings(slug-cli)

# Installation: cmake --install build --prefix <dir>
if(SLUG_INSTALL)
  install(TARGETS slug slug-cli
    EXPORT slugTargets
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR}
  )
  install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
  install(FILES ${PROJECT_BINARY_DIR}/include/slug/slug_export.h
    DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}/slug)
  install(FILES docs/slug.1 DESTINATION ${CMAKE_INSTALL_MANDIR}/man1)
  # Both licenses travel with the binaries: anyascii's code is inside libslug.
  install(FILES LICENSE README.md CHANGELOG.md DESTINATION ${CMAKE_INSTALL_DOCDIR})
  install(FILES ${anyascii_SOURCE_DIR}/LICENSE
    DESTINATION ${CMAKE_INSTALL_DOCDIR} RENAME LICENSE.anyascii)

  # For CMake users: find_package(slug) and target slug::slug.
  set(config_dir ${CMAKE_INSTALL_LIBDIR}/cmake/slug)
  install(EXPORT slugTargets NAMESPACE slug:: DESTINATION ${config_dir})
  configure_package_config_file(cmake/slugConfig.cmake.in
    ${PROJECT_BINARY_DIR}/slugConfig.cmake INSTALL_DESTINATION ${config_dir})
  # Before 1.0, only versions with the same minor number are compatible.
  write_basic_package_version_file(${PROJECT_BINARY_DIR}/slugConfigVersion.cmake
    COMPATIBILITY SameMinorVersion)
  install(FILES ${PROJECT_BINARY_DIR}/slugConfig.cmake ${PROJECT_BINARY_DIR}/slugConfigVersion.cmake
    DESTINATION ${config_dir})

  # For everyone else (Make, Meson, ...): pkg-config --cflags --libs slug.
  if(NOT BUILD_SHARED_LIBS)
    set(SLUG_PC_CFLAGS "-DSLUG_STATIC_DEFINE")
  endif()
  configure_file(cmake/slug.pc.in ${PROJECT_BINARY_DIR}/slug.pc @ONLY)
  install(FILES ${PROJECT_BINARY_DIR}/slug.pc DESTINATION ${CMAKE_INSTALL_LIBDIR}/pkgconfig)
endif()

# Tests: only when slug is the top-level project, not when another project
# pulls it in with add_subdirectory() or FetchContent.
if(PROJECT_IS_TOP_LEVEL)
  include(CTest) # adds the BUILD_TESTING option, ON by default
  if(BUILD_TESTING)
    add_subdirectory(tests)
  endif()
endif()
