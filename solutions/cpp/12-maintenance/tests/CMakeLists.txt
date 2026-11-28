# Catch2, the test framework, from vcpkg (see vcpkg.json).
find_package(Catch2 3 CONFIG REQUIRED)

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
slug_warnings(slug_tests)
# slug::detail is hidden in a shared library: only test it against the static one.
if(NOT BUILD_SHARED_LIBS)
  target_compile_definitions(slug_tests PRIVATE SLUG_TEST_INTERNALS)
endif()

# Register every Catch2 test case as its own CTest test.
include(Catch)
catch_discover_tests(slug_tests)

if(NOT SLUG_BUILD_CLI)
  return()
endif()

# CLI integration tests: run the real `slug` binary through run_cli.cmake,
# which works the same on every OS (no shell needed). In the arguments below,
# `|` separates command-line arguments and `\n` stands for a newline.
function(cli_test name)
  cmake_parse_arguments(PARSE_ARGV 1 arg "" "ARGS;ENV;STDIN;OUTPUT;OUTPUT_PREFIX;ERROR;EXIT_CODE" "")
  if(NOT DEFINED arg_EXIT_CODE)
    set(arg_EXIT_CODE 0)
  endif()
  add_test(NAME cli_${name}
    COMMAND ${CMAKE_COMMAND}
      -DSLUG=$<TARGET_FILE:slug-cli>
      -DNAME=${name}
      "-DARGS=${arg_ARGS}"
      "-DENV=${arg_ENV}"
      "-DSTDIN=${arg_STDIN}"
      "-DEXPECTED_OUTPUT=${arg_OUTPUT}"
      "-DEXPECTED_OUTPUT_PREFIX=${arg_OUTPUT_PREFIX}"
      "-DEXPECTED_ERROR=${arg_ERROR}"
      -DEXPECTED_EXIT_CODE=${arg_EXIT_CODE}
      -P ${CMAKE_CURRENT_SOURCE_DIR}/run_cli.cmake
  )
endfunction()

cli_test(argument ARGS "Hello, World!" OUTPUT "hello-world\\n")
cli_test(several_arguments ARGS "Hello|big|World" OUTPUT "hello-big-world\\n")
cli_test(stdin STDIN "First Post\\nCrème Brûlée\\n\\n" OUTPUT "first-post\\ncreme-brulee\\n\\n")
cli_test(options ARGS "--sep|_|--max|9|--keep-case|One Two Three" OUTPUT "One_Two\\n")
cli_test(short_options ARGS "-s|.|-m|7|one two three" OUTPUT "one.two\\n")
cli_test(equals_form ARGS "--sep=_|one two" OUTPUT "one_two\\n")
cli_test(options_after_text ARGS "one two|--sep|_" OUTPUT "one_two\\n")
cli_test(end_of_options ARGS "--|--not-an-option" OUTPUT "not-an-option\\n")
cli_test(invalid_separator ARGS "--sep|x|text" EXIT_CODE 2 ERROR "invalid separator 'x'")
cli_test(long_separator ARGS "--sep=ab|text" EXIT_CODE 2 ERROR "exactly one character")
cli_test(negative_max ARGS "--max|-1|text" EXIT_CODE 2 ERROR "--max")
cli_test(missing_value ARGS "--sep" EXIT_CODE 2 ERROR "--sep")
cli_test(unknown_option ARGS "--nope" EXIT_CODE 2 ERROR "--nope")
cli_test(help ARGS "--help" OUTPUT_PREFIX "Turn text into clean, URL-friendly slugs.")
cli_test(short_help ARGS "-h" OUTPUT_PREFIX "Turn text into clean, URL-friendly slugs.")
cli_test(version ARGS "--version" OUTPUT "slug ${PROJECT_VERSION}\\n")
cli_test(environment ENV "SLUG_SEP=_|SLUG_MAX=9" ARGS "one two three" OUTPUT "one_two\\n")
cli_test(options_override_environment ENV "SLUG_SEP=_" ARGS "--sep|.|one two" OUTPUT "one.two\\n")
cli_test(invalid_environment ENV "SLUG_SEP=x" ARGS "text" EXIT_CODE 2 ERROR "SLUG_SEP: invalid separator 'x'")
cli_test(invalid_environment_length ENV "SLUG_SEP=ab" ARGS "text" EXIT_CODE 2 ERROR "SLUG_SEP")
cli_test(invalid_environment_max ENV "SLUG_MAX=ten" ARGS "text" EXIT_CODE 2 ERROR "--max")
