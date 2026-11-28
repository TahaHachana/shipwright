# The vcpkg port for slug itself: what you would submit to the vcpkg registry
# (microsoft/vcpkg, under ports/slug) once v0.1.0 is tagged.
vcpkg_from_github(
  OUT_SOURCE_PATH SOURCE_PATH
  REPO your-user/slug
  REF v${VERSION}
  SHA512 0 # vcpkg prints the real hash on the first attempt
)

vcpkg_cmake_configure(
  SOURCE_PATH "${SOURCE_PATH}"
  OPTIONS
    -DSLUG_BUILD_CLI=OFF  # the library only: no CLI11 needed
    -DSLUG_INSTALL=ON
    -DBUILD_TESTING=OFF
)
vcpkg_cmake_install()
vcpkg_cmake_config_fixup()
file(REMOVE_RECURSE "${CURRENT_PACKAGES_DIR}/debug/include" "${CURRENT_PACKAGES_DIR}/debug/share")
vcpkg_install_copyright(FILE_LIST "${SOURCE_PATH}/LICENSE")
