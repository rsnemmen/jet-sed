cmake_minimum_required(VERSION 3.16)
project(jet_sed LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_library(jet_model src/jet_model.cpp)
target_include_directories(jet_model PUBLIC src)

add_executable(jet_cpp src/jet_main.cpp)
target_link_libraries(jet_cpp PRIVATE jet_model)

enable_testing()
find_package(Python3 COMPONENTS Interpreter)

add_test(
  NAME jet_cpp_default_smoke
  COMMAND jet_cpp
    --output ${CMAKE_BINARY_DIR}/jet_cpp_smoke.dat
    --mass-1e6-msun 3.2e2
    --ion-temperature-k 6.3e11
    --electron-temperature-k 1e9
    --beta 0.9
    --mass-loss-edd 3e-7
    --half-opening-angle-deg 5.73
    --viewing-angle-deg 30
    --lorentz-factor 10
    --z0-rs 10
    --p 2.2
    --epsilon-e 0.1
    --epsilon-b 0.01
    --xi-e 0.1
)

if(Python3_Interpreter_FOUND)
  add_test(
    NAME jet_cpp_default_regression
    COMMAND ${Python3_EXECUTABLE}
      ${CMAKE_SOURCE_DIR}/tests/regression_default.py
      --engine $<TARGET_FILE:jet_cpp>
  )
  add_test(
    NAME jet_cpp_golden_sed_regression
    COMMAND ${Python3_EXECUTABLE} -m pytest
      ${CMAKE_SOURCE_DIR}/tests/test_sed_regression.py
  )
endif()
