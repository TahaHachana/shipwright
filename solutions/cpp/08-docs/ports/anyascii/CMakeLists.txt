# Replaces upstream's impl/c/CMakeLists.txt (see portfile.cmake): builds the
# library and installs it as a CMake package, anyascii::anyascii.
cmake_minimum_required(VERSION 3.25)
project(anyascii VERSION 0.3.3 LANGUAGES C)

add_library(anyascii anyascii.c)
# Only ever a static library, linked into others: keep its symbols out of
# their exported interface (a shared libslug must not export "anyascii").
set_target_properties(anyascii PROPERTIES C_VISIBILITY_PRESET hidden)
target_include_directories(anyascii PUBLIC
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>
  $<INSTALL_INTERFACE:include>
)

install(TARGETS anyascii EXPORT anyascii-targets ARCHIVE DESTINATION lib)
install(FILES anyascii.h DESTINATION include)
install(EXPORT anyascii-targets
  NAMESPACE anyascii::
  FILE anyascii-config.cmake
  DESTINATION share/anyascii
)
