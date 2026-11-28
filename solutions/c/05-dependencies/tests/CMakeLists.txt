# Turn the shared spec vectors into a C table at build time, so the C tests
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

add_executable(test_slug test_slug.c ${vectors_inc})
target_link_libraries(test_slug PRIVATE slug::slug)
# The generated table, and the internal header for slug__truncate.
target_include_directories(test_slug PRIVATE ${CMAKE_CURRENT_BINARY_DIR} ${PROJECT_SOURCE_DIR}/src)
# The table contains UTF-8 string literals; MSVC needs to be told.
target_compile_options(test_slug PRIVATE $<$<C_COMPILER_ID:MSVC>:/utf-8>)
set_target_properties(test_slug PROPERTIES C_EXTENSIONS OFF)

add_test(NAME slug_tests COMMAND test_slug)
