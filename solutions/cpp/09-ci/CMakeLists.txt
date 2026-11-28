# 3.25 is what Debian 12 ships: the oldest CMake we promise to support.
cmake_minimum_required(VERSION 3.25)

project(slug
  VERSION 0.1.0
  DESCRIPTION "Turn any text into a clean, URL-friendly slug"
  HOMEPAGE_URL "https://github.com/your-user/slug"
  LANGUAGES CXX
)

# Dependencies come from vcpkg (see vcpkg.json): configure with
#   -DCMAKE_TOOLCHAIN_FILE=$VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake
# anyascii isn't in vcpkg's registry; it's built by the overlay port in ports/.
find_package(anyascii CONFIG REQUIRED)
find_package(CLI11 CONFIG REQUIRED)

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

# The library. Code that uses it links to slug::slug.
add_library(slug src/slug.cpp)
add_library(slug::slug ALIAS slug)
target_include_directories(slug PUBLIC include PRIVATE src)
target_link_libraries(slug PRIVATE anyascii::anyascii)
# C++20, without compiler-specific extensions, for this target and its users.
target_compile_features(slug PUBLIC cxx_std_20)
set_target_properties(slug PROPERTIES CXX_EXTENSIONS OFF)
# The version has one source of truth: project(VERSION) above.
target_compile_definitions(slug PRIVATE SLUG_VERSION="${PROJECT_VERSION}")
slug_warnings(slug)

# The command-line tool, installed as `slug`.
add_executable(slug-cli cli/main.cpp)
target_link_libraries(slug-cli PRIVATE slug::slug CLI11::CLI11)
set_target_properties(slug-cli PROPERTIES OUTPUT_NAME slug CXX_EXTENSIONS OFF)
slug_warnings(slug-cli)

# Tests: only when slug is the top-level project, not when another project
# pulls it in with add_subdirectory() or FetchContent.
if(PROJECT_IS_TOP_LEVEL)
  include(CTest) # adds the BUILD_TESTING option, ON by default
  if(BUILD_TESTING)
    add_subdirectory(tests)
  endif()
endif()
