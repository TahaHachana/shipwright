cmake_minimum_required(VERSION 3.25)
project(blog_permalinks LANGUAGES C)

# Pick ONE way to get slug (see stage 10, task 10.5):
#
# 1. An installed copy (cmake --install, a distro package, vcpkg...). Point
#    CMake at it with -DCMAKE_PREFIX_PATH=/path/to/prefix if needed:
find_package(slug 0.1 REQUIRED)
#
# 2. From source, straight from your GitHub repository, pinned to a tag:
#      include(FetchContent)
#      FetchContent_Declare(slug
#        GIT_REPOSITORY https://github.com/your-user/slug
#        GIT_TAG v0.1.0)
#      FetchContent_MakeAvailable(slug)
#
# 3. From a local checkout: add_subdirectory(../slug slug)
#
# Either way, the target to link is the same:

add_executable(blog_permalinks main.c)
target_link_libraries(blog_permalinks PRIVATE slug::slug)
