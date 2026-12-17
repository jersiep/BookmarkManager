cmake_minimum_required(VERSION 3.14)
project(runner LANGUAGES CXX)

# Define the application target. To change its name, change BINARY_NAME in the
# top-level CMakeLists.txt, not the value here, or `flutter run` will no longer
# work.
#
# Any new source files that you add to the application should be added here.
add_executable(${BINARY_NAME} WIN32
  "flutter_window.cpp"
  "main.cpp"
  "utils.cpp"
  "win32_window.cpp"
  "${FLUTTER_MANAGED_DIR}/generated_plugin_registrant.cc"
  "Runner.rc"
  "runner.exe.manifest"
)

# Apply the standard set of build settings. This can be removed for applications
# that need different build settings.
apply_standard_settings(${BINARY_NAME})

# Add preprocessor definitions for the build version.
target_compile_definitions(${BINARY_NAME} PRIVATE "FLUTTER_VERSION=\"${FLUTTER_VERSION}\"")
target_compile_definitions(${BINARY_NAME} PRIVATE "FLUTTER_VERSION_MAJOR=${FLUTTER_VERSION_MAJOR}")
target_compile_definitions(${BINARY_NAME} PRIVATE "FLUTTER_VERSION_MINOR=${FLUTTER_VERSION_MINOR}")
target_compile_definitions(${BINARY_NAME} PRIVATE "FLUTTER_VERSION_PATCH=${FLUTTER_VERSION_PATCH}")
target_compile_definitions(${BINARY_NAME} PRIVATE "FLUTTER_VERSION_BUILD=${FLUTTER_VERSION_BUILD}")

# Disable Windows macros that collide with C++ standard library functions.
target_compile_definitions(${BINARY_NAME} PRIVATE "NOMINMAX")

# Add dependency libraries and include directories. Add any application-specific
# dependencies here.
target_link_libraries(${BINARY_NAME} PRIVATE flutter flutter_wrapper_app)
target_link_libraries(${BINARY_NAME} PRIVATE "dwmapi.lib")
target_include_directories(${BINARY_NAME} PRIVATE "${CMAKE_SOURCE_DIR}" "${CMAKE_CURRENT_BINARY_DIR}")

# Generate app_metadata.h from .env / environment variables with open-source defaults.
set(_APP_COMPANY_NAME "com.example")
set(_APP_PRODUCT_NAME "Bookmark Manager")
set(_APP_LEGAL_COPYRIGHT "Copyright (c) 2026 Bookmark Manager Contributors")

if(DEFINED ENV{APP_ORG} AND NOT "$ENV{APP_ORG}" STREQUAL "")
  set(_APP_COMPANY_NAME "$ENV{APP_ORG}")
endif()
if(DEFINED ENV{APP_NAME} AND NOT "$ENV{APP_NAME}" STREQUAL "")
  set(_APP_PRODUCT_NAME "$ENV{APP_NAME}")
endif()
if(DEFINED ENV{APP_COPYRIGHT} AND NOT "$ENV{APP_COPYRIGHT}" STREQUAL "")
  set(_APP_LEGAL_COPYRIGHT "$ENV{APP_COPYRIGHT}")
endif()

set(_ROOT_ENV_FILE "${CMAKE_SOURCE_DIR}/../.env")
if(EXISTS "${_ROOT_ENV_FILE}")
  set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${_ROOT_ENV_FILE}")
  file(STRINGS "${_ROOT_ENV_FILE}" _ENV_LINES ENCODING UTF-8)
  foreach(_ENV_LINE IN LISTS _ENV_LINES)
    string(STRIP "${_ENV_LINE}" _ENV_LINE)
    if(_ENV_LINE MATCHES "^APP_ORG=(.+)$")
      string(STRIP "${CMAKE_MATCH_1}" _VAL)
      string(REGEX REPLACE "^[\"'](.*)[\"']$" "\\1" _VAL "${_VAL}")
      if(NOT "${_VAL}" STREQUAL "")
        set(_APP_COMPANY_NAME "${_VAL}")
      endif()
    elseif(_ENV_LINE MATCHES "^APP_NAME=(.+)$")
      string(STRIP "${CMAKE_MATCH_1}" _VAL)
      string(REGEX REPLACE "^[\"'](.*)[\"']$" "\\1" _VAL "${_VAL}")
      if(NOT "${_VAL}" STREQUAL "")
        set(_APP_PRODUCT_NAME "${_VAL}")
      endif()
    elseif(_ENV_LINE MATCHES "^APP_COPYRIGHT=(.+)$")
      string(STRIP "${CMAKE_MATCH_1}" _VAL)
      string(REGEX REPLACE "^[\"'](.*)[\"']$" "\\1" _VAL "${_VAL}")
      if(NOT "${_VAL}" STREQUAL "")
        set(_APP_LEGAL_COPYRIGHT "${_VAL}")
      endif()
    endif()
  endforeach()
endif()

foreach(_VAR IN ITEMS _APP_COMPANY_NAME _APP_PRODUCT_NAME _APP_LEGAL_COPYRIGHT)
  string(REPLACE "\\" "\\\\" ${_VAR} "${${_VAR}}")
  string(REPLACE "\"" "\\\"" ${_VAR} "${${_VAR}}")
endforeach()

file(WRITE "${CMAKE_CURRENT_BINARY_DIR}/app_metadata.h"
  "#pragma once\n"
  "#define APP_COMPANY_NAME \"${_APP_COMPANY_NAME}\"\n"
  "#define APP_PRODUCT_NAME \"${_APP_PRODUCT_NAME}\"\n"
  "#define APP_LEGAL_COPYRIGHT \"${_APP_LEGAL_COPYRIGHT}\"\n"
)

# Run the Flutter tool portions of the build. This must not be removed.
add_dependencies(${BINARY_NAME} flutter_assemble)
