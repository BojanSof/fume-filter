cmake_minimum_required(VERSION 3.21)
project(fume-filter LANGUAGES CXX)

include(CheckCXXCompilerFlag)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
check_cxx_compiler_flag("-std=c++23" HAS_CXX23)
check_cxx_compiler_flag("-std=c++20" HAS_CXX20)
if(HAS_CXX23)
    set(CMAKE_CXX_STANDARD 23)
elseif(HAS_CXX20)
    set(CMAKE_CXX_STANDARD 20)
else()
    set(CMAKE_CXX_STANDARD 17)
endif()
message(STATUS "Using C++${CMAKE_CXX_STANDARD}")

if(NOT CMAKE_CROSSCOMPILING)
    enable_testing()
    add_executable(control-tests tests/control_tests.cpp)
    target_include_directories(control-tests PRIVATE include)
    target_compile_options(control-tests PRIVATE -Wall -Wextra -Wpedantic -UNDEBUG)
    add_test(NAME control COMMAND control-tests)
    return()
endif()

if(NOT CMAKE_SYSTEM_PROCESSOR STREQUAL "avr" OR NOT AVR_MCU STREQUAL "attiny45")
    message(FATAL_ERROR "This board requires the ATtiny45 AVR toolchain")
endif()
enable_language(ASM)
set(elf fume-filter)
set(map "${CMAKE_CURRENT_BINARY_DIR}/fume-filter.map")
set(hex "${CMAKE_CURRENT_BINARY_DIR}/fume-filter.hex")
add_executable(${elf} src/main.cpp src/early_watchdog.S)
set_target_properties(${elf} PROPERTIES SUFFIX ".elf")
target_include_directories(${elf} PRIVATE include)
target_compile_definitions(${elf} PRIVATE F_CPU=8000000UL)
target_compile_options(${elf} PRIVATE
    -mmcu=${AVR_MCU}
    $<$<COMPILE_LANGUAGE:CXX>:-Os;-Wall;-Wextra;-Wpedantic;-ffunction-sections;-fdata-sections;-fno-exceptions;-fno-rtti;-fno-threadsafe-statics>
)
target_link_options(${elf} PRIVATE
    -mmcu=${AVR_MCU} -Wl,--gc-sections,-Map,${map})
# The map is produced by the linker. Declare it so Ninja tracks missing maps.
add_custom_command(TARGET ${elf} POST_BUILD
    COMMAND "${CMAKE_COMMAND}" -E true
    BYPRODUCTS "${map}"
    VERBATIM
)

add_custom_command(OUTPUT "${hex}"
    COMMAND "${CMAKE_COMMAND}" "-DSIZE=${AVR_SIZE}" "-DELF=$<TARGET_FILE:${elf}>"
        -P "${CMAKE_CURRENT_SOURCE_DIR}/cmake/check-size.cmake"
    COMMAND "${CMAKE_OBJCOPY}" -O ihex -j .text -j .data "$<TARGET_FILE:${elf}>" "${hex}"
    DEPENDS ${elf} "${CMAKE_CURRENT_SOURCE_DIR}/cmake/check-size.cmake"
    VERBATIM
)
add_custom_target(firmware ALL DEPENDS "${hex}")
include(cmake/avr-upload.cmake)
