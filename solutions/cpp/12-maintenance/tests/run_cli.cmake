# Runs the slug binary once and checks its exit code, stdout and stderr.
# See cli_test() in tests/CMakeLists.txt. stdout must equal EXPECTED_OUTPUT, or
# start with EXPECTED_OUTPUT_PREFIX; stderr must contain EXPECTED_ERROR (or be
# empty if none is given).

string(REPLACE "|" ";" args "${ARGS}")
string(REPLACE "\\n" "\n" stdin "${STDIN}")
string(REPLACE "\\n" "\n" expected_output "${EXPECTED_OUTPUT}")

set(input_file "${CMAKE_CURRENT_BINARY_DIR}/cli_${NAME}.stdin")
file(WRITE "${input_file}" "${stdin}")

# Start from a clean environment for our variables, so the developer's own
# SLUG_SEP or SLUG_MAX can't affect the tests, then set the test's ones.
string(REPLACE "|" ";" env "${ENV}")
execute_process(
  COMMAND ${CMAKE_COMMAND} -E env --unset=SLUG_SEP --unset=SLUG_MAX ${env} "${SLUG}" ${args}
  INPUT_FILE "${input_file}"
  OUTPUT_VARIABLE output
  ERROR_VARIABLE error
  RESULT_VARIABLE exit_code
)
string(REPLACE "\r\n" "\n" output "${output}") # Windows text mode

if(NOT exit_code STREQUAL EXPECTED_EXIT_CODE)
  message(FATAL_ERROR "exit code ${exit_code}, expected ${EXPECTED_EXIT_CODE}\nstderr: ${error}")
endif()
if(EXPECTED_OUTPUT_PREFIX)
  string(FIND "${output}" "${EXPECTED_OUTPUT_PREFIX}" position)
  if(NOT position EQUAL 0)
    message(FATAL_ERROR "stdout does not start with '${EXPECTED_OUTPUT_PREFIX}':\n${output}")
  endif()
elseif(NOT output STREQUAL expected_output)
  message(FATAL_ERROR "stdout:\n[${output}]\nexpected:\n[${expected_output}]")
endif()
if(EXPECTED_ERROR)
  string(FIND "${error}" "${EXPECTED_ERROR}" position)
  if(position EQUAL -1)
    message(FATAL_ERROR "stderr does not contain '${EXPECTED_ERROR}':\n${error}")
  endif()
elseif(NOT error STREQUAL "")
  message(FATAL_ERROR "unexpected stderr:\n${error}")
endif()
