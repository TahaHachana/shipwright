# An overlay port: how vcpkg builds a library that isn't in its registry.

# anyascii exports no symbols for a Windows DLL: build it statically only.
vcpkg_check_linkage(ONLY_STATIC_LIBRARY)

vcpkg_from_github(
  OUT_SOURCE_PATH SOURCE_PATH
  REPO anyascii/anyascii
  REF 0.3.3
  SHA512 677ced9d922d2fa2fb950e3e039454059d98d5998b5629c60ec4ddad402ab6ae0cb3090df7ebcb745c1835274dc1b4cca580f9d474502f54654e82215e3ea544
)

# Upstream's impl/c/CMakeLists.txt builds extra programs, installs nothing, and
# requires CMake < 3.5 compatibility (removed in CMake 4): use our own.
file(COPY "${CMAKE_CURRENT_LIST_DIR}/CMakeLists.txt" DESTINATION "${SOURCE_PATH}/impl/c")

vcpkg_cmake_configure(SOURCE_PATH "${SOURCE_PATH}/impl/c")
vcpkg_cmake_install()
vcpkg_cmake_config_fixup()
file(REMOVE_RECURSE "${CURRENT_PACKAGES_DIR}/debug/include")
vcpkg_install_copyright(FILE_LIST "${SOURCE_PATH}/LICENSE")
