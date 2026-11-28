# Catch2, the test framework, fetched at a pinned release (stage 5 moves it to
# a package manager).
include(FetchContent)
FetchContent_Declare(Catch2
  URL https://github.com/catchorg/Catch2/archive/refs/tags/v3.16.1.tar.gz
  URL_HASH SHA256=d16bd1b8b2364918bd472cb216394acb93bde6784890df0d91bccfb3f28d777d
  DOWNLOAD_EXTRACT_TIMESTAMP TRUE
)
FetchContent_MakeAvailable(Catch2)

# Turn the shared spec vectors into a C++ table at build time, so the tests
# need no JSON library. Regenerated whenever vectors.json changes.
set(vectors_inc ${CMAKE_CURRENT_BINARY_DIR}/vectors.inc)
add_custom_command(
  OUTPUT ${vectors_inc}
  COMMAND ${CMAKE_COMMAND}
          -DINPUT=${CMAKE_CURRENT_SOURCE_DIR}/data/vectors.json
          -DOUTPUT=${vectors_inc}
          -P ${CMAKE_CURRENT_SOURCE_DIR}/gen_vectors.cmake
  DEPENDS data/vectors.json gen_vectors.cmake
  COMMENT "Generating vectors.inc from vectors.json"
)

add_executable(slug_tests test_slug.cpp test_vectors.cpp ${vectors_inc})
target_link_libraries(slug_tests PRIVATE slug::slug Catch2::Catch2WithMain)
# The generated table, and the internal header for slug::detail.
target_include_directories(slug_tests PRIVATE ${CMAKE_CURRENT_BINARY_DIR} ${PROJECT_SOURCE_DIR}/src)
# The table contains UTF-8 string literals; MSVC needs to be told.
target_compile_options(slug_tests PRIVATE $<$<CXX_COMPILER_ID:MSVC>:/utf-8>)
set_target_properties(slug_tests PROPERTIES CXX_EXTENSIONS OFF)

# Register every Catch2 test case as its own CTest test.
include(Catch)
catch_discover_tests(slug_tests)
