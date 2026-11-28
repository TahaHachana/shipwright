# Shipwright probe: builds the reader's library with add_subdirectory and runs
# the official spec vectors against it.
cmake_minimum_required(VERSION 3.25)
project(shipwright_probe LANGUAGES CXX)

add_subdirectory(${READER_DIR} reader)

set(vectors_inc ${CMAKE_CURRENT_BINARY_DIR}/vectors.inc)
add_custom_command(OUTPUT ${vectors_inc}
  COMMAND ${CMAKE_COMMAND} -DINPUT=${VECTORS} -DOUTPUT=${vectors_inc}
          -P ${CMAKE_CURRENT_SOURCE_DIR}/gen_vectors.cmake
  DEPENDS ${VECTORS} ${CMAKE_CURRENT_SOURCE_DIR}/gen_vectors.cmake)

add_executable(probe probe.cpp ${vectors_inc})
target_include_directories(probe PRIVATE ${CMAKE_CURRENT_BINARY_DIR})
target_link_libraries(probe PRIVATE slug::slug)
target_compile_options(probe PRIVATE $<$<CXX_COMPILER_ID:MSVC>:/utf-8>)
if(UNICODE)
  target_compile_definitions(probe PRIVATE PROBE_UNICODE)
endif()
