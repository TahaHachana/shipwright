# 3.25 is what Debian 12 ships: the oldest CMake we promise to support.
cmake_minimum_required(VERSION 3.25)

project(slug
  VERSION 0.1.0
  DESCRIPTION "Turn any text into a clean, URL-friendly slug"
  HOMEPAGE_URL "https://github.com/your-user/slug"
  LANGUAGES C
)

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

# The library. Code that uses it links to slug::slug.
add_library(slug src/slug.c)
add_library(slug::slug ALIAS slug)
target_include_directories(slug PUBLIC include PRIVATE src)
# BUILD_INTERFACE: link the objects in, without making anyascii part of the
# library's public interface.
target_link_libraries(slug PRIVATE $<BUILD_INTERFACE:slug_anyascii>)
# C11, without compiler-specific extensions, for this target and its users.
target_compile_features(slug PUBLIC c_std_11)
set_target_properties(slug PROPERTIES C_EXTENSIONS OFF)
# The version has one source of truth: project(VERSION) above.
target_compile_definitions(slug PRIVATE SLUG_VERSION="${PROJECT_VERSION}")
slug_warnings(slug)

# The command-line tool, installed as `slug`.
add_executable(slug-cli cli/main.c)
target_link_libraries(slug-cli PRIVATE slug::slug)
set_target_properties(slug-cli PROPERTIES OUTPUT_NAME slug C_EXTENSIONS OFF)
slug_warnings(slug-cli)

# Tests: only when slug is the top-level project, not when another project
# pulls it in with add_subdirectory() or FetchContent.
if(PROJECT_IS_TOP_LEVEL)
  include(CTest) # adds the BUILD_TESTING option, ON by default
  if(BUILD_TESTING)
    add_subdirectory(tests)
  endif()
endif()
