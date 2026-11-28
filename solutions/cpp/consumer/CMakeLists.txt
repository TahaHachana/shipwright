cmake_minimum_required(VERSION 3.25)
project(blog_permalinks LANGUAGES CXX)

# slug comes from vcpkg (see vcpkg.json): configure with
#   -DCMAKE_TOOLCHAIN_FILE=$VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake
# Without vcpkg, the same works against a `cmake --install` of slug, with
# -DCMAKE_PREFIX_PATH=<prefix> (and anyascii installed too).
find_package(slug 0.1 CONFIG REQUIRED)

add_executable(blog_permalinks main.cpp)
target_link_libraries(blog_permalinks PRIVATE slug::slug)
