cmake_minimum_required(VERSION 3.15...3.31)

project(cobol-abstract-http VERSION 0.1.0 LANGUAGES C)

include(GNUInstallDirs)
include(FetchContent)

# ------------------------------------------------------------------------------
# Top-Level cobol-abstract-http Options
# ------------------------------------------------------------------------------
set(_cah_default_upstream "${CMAKE_CURRENT_SOURCE_DIR}/../c-abstract-http")
if(DEFINED ENV{C_ABSTRACT_HTTP_SOURCE_DIR} AND EXISTS "$ENV{C_ABSTRACT_HTTP_SOURCE_DIR}/CMakeLists.txt")
    set(_cah_default_upstream "$ENV{C_ABSTRACT_HTTP_SOURCE_DIR}")
elseif(EXISTS "${_cah_default_upstream}/CMakeLists.txt")
    get_filename_component(_cah_default_upstream "${_cah_default_upstream}" REALPATH)
endif()
set(C_ABSTRACT_HTTP_SOURCE_DIR
    "${_cah_default_upstream}"
    CACHE PATH "Path to upstream c-abstract-http source repository"
)

option(COBOL_ABSTRACT_HTTP_BUILD_TESTING "Build C89 and 10-dialect COBOL test suites" ON)
option(COBOL_ABSTRACT_HTTP_BUILD_CLI_TOOLS "Build standalone GnuCOBOL CLI verifier binaries" ON)
option(COBOL_ABSTRACT_HTTP_ENABLE_COVERAGE "Enable gcov/llvm-cov coverage instrumentation" OFF)
option(COBOL_ABSTRACT_HTTP_ENABLE_ASAN "Enable AddressSanitizer and UndefinedBehaviorSanitizer" OFF)
option(COBOL_ABSTRACT_HTTP_STRICT_LINT "Enable strongest C89 and GnuCOBOL compiler warnings as errors" ON)

# ------------------------------------------------------------------------------
# Forward Upstream c-abstract-http Transport & Crypto Options
# ------------------------------------------------------------------------------
option(C_ABSTRACT_HTTP_ENABLE_WEBSOCKETS "Enable RFC 6455 WebSocket support" ON)
option(C_ABSTRACT_HTTP_ENABLE_SSE "Enable W3C Server-Sent Events support" ON)
option(C_ABSTRACT_HTTP_MULTIPLATFORM_INTEGRATION "Enable c-multiplatform modality adapters" ON)
option(C_ABSTRACT_HTTP_USE_RAW_SOCKETS "Use raw BSD/Winsock HTTP/1.1 transport" OFF)
option(C_ABSTRACT_HTTP_USE_APPLE "Use Apple CFNetwork/NSURLSession transport" OFF)
option(C_ABSTRACT_HTTP_USE_WINHTTP "Use WinHTTP transport" OFF)
option(C_ABSTRACT_HTTP_USE_WININET "Use WinINet transport" OFF)
option(C_ABSTRACT_HTTP_USE_LIBUV "Use libuv transport" OFF)
option(C_ABSTRACT_HTTP_USE_LIBEVENT "Use libevent transport" OFF)
option(C_ABSTRACT_HTTP_USE_LIBSOUP3 "Use libsoup3 transport" OFF)
option(C_ABSTRACT_HTTP_USE_LIBFETCH "Use libfetch transport" OFF)
option(C_ABSTRACT_HTTP_USE_PICOQUIC "Use picoquic HTTP/3 transport" OFF)
option(C_ABSTRACT_HTTP_USE_MSH3 "Use msh3 HTTP/3 transport" OFF)
option(C_ABSTRACT_HTTP_USE_XQUIC "Use xquic HTTP/3 transport" OFF)
option(C_ABSTRACT_HTTP_USE_LSQUIC "Use lsquic HTTP/3 transport" OFF)
option(C_ABSTRACT_HTTP_USE_NGHTTP3 "Use nghttp3 HTTP/3 transport" OFF)
option(C_ABSTRACT_HTTP_USE_OPENSSL "Use OpenSSL crypto provider" OFF)
option(C_ABSTRACT_HTTP_USE_MBEDTLS "Use mbedTLS crypto provider" OFF)
option(C_ABSTRACT_HTTP_USE_COMMONCRYPTO "Use Apple CommonCrypto provider" OFF)

set(C_ABSTRACT_HTTP_BUILD_TESTING OFF CACHE BOOL "Disable upstream c-abstract-http tests" FORCE)
set(BUILD_SHARED_LIBS OFF CACHE BOOL "Build upstream c-abstract-http as PIC static objects" FORCE)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

if(EXISTS "${C_ABSTRACT_HTTP_SOURCE_DIR}/CMakeLists.txt")
    add_subdirectory(
        "${C_ABSTRACT_HTTP_SOURCE_DIR}"
        "${CMAKE_BINARY_DIR}/c-abstract-http"
        EXCLUDE_FROM_ALL
    )
else()
    message(STATUS "c-abstract-http not found at ${C_ABSTRACT_HTTP_SOURCE_DIR}; fetching standalone via FetchContent")
    FetchContent_Declare(
        c_abstract_http
        GIT_REPOSITORY https://github.com/SamuelMarks/c-abstract-http.git
        GIT_TAG master
        GIT_SHALLOW TRUE
        EXCLUDE_FROM_ALL
    )
    FetchContent_MakeAvailable(c_abstract_http)
endif()

if(APPLE AND CMAKE_C_COMPILER_ID STREQUAL "GNU" AND TARGET c-abstract-http)
    # FSF GCC on macOS does not grant system-header immunity to Apple SDK
    # .framework headers (which contain // comments and C99 variadic macros).
    set_target_properties(c-abstract-http PROPERTIES C_EXTENSIONS ON)
    target_compile_options(c-abstract-http PRIVATE -w)
endif()

# ------------------------------------------------------------------------------
# GnuCOBOL (cobc + cob-config + libcob) Discovery
# ------------------------------------------------------------------------------
find_program(COBC_EXECUTABLE NAMES cobc REQUIRED)
find_program(COB_CONFIG_EXECUTABLE NAMES cob-config REQUIRED)

set(CAH_COBC_CMD "${COBC_EXECUTABLE}")
if(WIN32)
    get_filename_component(_cobc_bin_dir "${COBC_EXECUTABLE}" DIRECTORY)
    get_filename_component(_cobc_prefix "${_cobc_bin_dir}" DIRECTORY)
    set(_cobc_cfg_candidate "${_cobc_prefix}/share/gnucobol/config")
    if(NOT DEFINED ENV{COB_CONFIG_DIR} AND EXISTS "${_cobc_cfg_candidate}/default.conf")
        file(TO_NATIVE_PATH "${_cobc_cfg_candidate}" CAH_COB_CONFIG_DIR_NATIVE)
        set(CAH_COBC_CMD "${CMAKE_COMMAND}" -E env "COB_CONFIG_DIR=${CAH_COB_CONFIG_DIR_NATIVE}" "${COBC_EXECUTABLE}")
    endif()
endif()

set(_COB_CONFIG_CMD "${COB_CONFIG_EXECUTABLE}")
if(WIN32 AND NOT COB_CONFIG_EXECUTABLE MATCHES "\\.(exe|cmd|bat)$")
    find_program(CAH_SH_EXECUTABLE NAMES sh bash REQUIRED)
    set(_COB_CONFIG_CMD "${CAH_SH_EXECUTABLE}" "${COB_CONFIG_EXECUTABLE}")
endif()

execute_process(
    COMMAND ${_COB_CONFIG_CMD} --cflags
    OUTPUT_VARIABLE LIBCOB_CFLAGS_RAW
    OUTPUT_STRIP_TRAILING_WHITESPACE
    RESULT_VARIABLE _COB_CF_RC
)
execute_process(
    COMMAND ${_COB_CONFIG_CMD} --libs
    OUTPUT_VARIABLE LIBCOB_LIBS_RAW
    OUTPUT_STRIP_TRAILING_WHITESPACE
    RESULT_VARIABLE _COB_LB_RC
)

if(NOT _COB_CF_RC EQUAL 0 OR NOT _COB_LB_RC EQUAL 0)
    message(FATAL_ERROR "Failed to query cob-config --cflags / --libs")
endif()

separate_arguments(LIBCOB_CFLAGS_LIST NATIVE_COMMAND "${LIBCOB_CFLAGS_RAW}")
separate_arguments(LIBCOB_LIBS_LIST NATIVE_COMMAND "${LIBCOB_LIBS_RAW}")

set(LIBCOB_INCLUDE_DIRS "")
foreach(_tok IN LISTS LIBCOB_CFLAGS_LIST)
    if(_tok MATCHES "^-I(.+)")
        list(APPEND LIBCOB_INCLUDE_DIRS "${CMAKE_MATCH_1}")
    endif()
endforeach()

set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/lib")
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/lib")
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")

# ------------------------------------------------------------------------------
# Subdirectories (src/, tools/, and tests/)
# ------------------------------------------------------------------------------
add_subdirectory(src)

if(COBOL_ABSTRACT_HTTP_BUILD_CLI_TOOLS)
    add_subdirectory(tools)
endif()

if(EXISTS "${CMAKE_SOURCE_DIR}/config/dialects")
    install(DIRECTORY "${CMAKE_SOURCE_DIR}/config/dialects/"
        DESTINATION "${CMAKE_INSTALL_DATADIR}/cobol-abstract-http/dialects"
        FILES_MATCHING PATTERN "*.conf"
    )
endif()

if(COBOL_ABSTRACT_HTTP_BUILD_TESTING)
    enable_testing()
    add_subdirectory(tests)
endif()
