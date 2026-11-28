# 3.25 is what Debian 12 ships: the oldest CMake we promise to support.
cmake_minimum_required(VERSION 3.25)

project(slug
  VERSION 0.1.0
  DESCRIPTION "Turn any text into a clean, URL-friendly slug"
  HOMEPAGE_URL "https://github.com/your-user/slug"
  LANGUAGES C
)

# The library. Code that uses it links to slug::slug.
add_library(slug src/slug.c)
add_library(slug::slug ALIAS slug)
target_include_directories(slug PUBLIC include PRIVATE src)
# C11, without compiler-specific extensions, for this target and its users.
target_compile_features(slug PUBLIC c_std_11)
set_target_properties(slug PROPERTIES C_EXTENSIONS OFF)
# The version has one source of truth: project(VERSION) above.
target_compile_definitions(slug PRIVATE SLUG_VERSION="${PROJECT_VERSION}")

# The command-line tool, installed as `slug`.
add_executable(slug-cli cli/main.c)
target_link_libraries(slug-cli PRIVATE slug::slug)
set_target_properties(slug-cli PROPERTIES OUTPUT_NAME slug C_EXTENSIONS OFF)

# Tests: only when slug is the top-level project, not when another project
# pulls it in with add_subdirectory() or FetchContent.
if(PROJECT_IS_TOP_LEVEL)
  include(CTest) # adds the BUILD_TESTING option, ON by default
  if(BUILD_TESTING)
    add_subdirectory(tests)
  endif()
endif()
