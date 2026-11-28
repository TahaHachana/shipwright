# Like ../10-publishing/ports/slug, but built from the local checkout instead of
# a GitHub tag: how you test a port before releasing. Overlay ports listed
# first win, so this one replaces the real port.
set(SOURCE_PATH "${CMAKE_CURRENT_LIST_DIR}/../../../10-publishing")

vcpkg_cmake_configure(
  SOURCE_PATH "${SOURCE_PATH}"
  OPTIONS
    -DSLUG_BUILD_CLI=OFF
    -DSLUG_INSTALL=ON
    -DBUILD_TESTING=OFF
)
vcpkg_cmake_install()
vcpkg_cmake_config_fixup()
file(REMOVE_RECURSE "${CURRENT_PACKAGES_DIR}/debug/include" "${CURRENT_PACKAGES_DIR}/debug/share")
vcpkg_install_copyright(FILE_LIST "${SOURCE_PATH}/LICENSE")
