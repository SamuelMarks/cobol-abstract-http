# @file tests/CMakeLists.txt
# @brief Builds C89 bridge unit/OOM tests, ABI layout oracle, mock loopback
#        server, COBOL subsystem tests, and all 10 COBOL standard suites.

add_library(cah_test_abi_oracle STATIC
    "${CMAKE_CURRENT_SOURCE_DIR}/c/test_abi_layout.c"
    "$<$<BOOL:$<IF:$<STREQUAL:${CMAKE_SOURCE_DIR},>,0,1>>:${CMAKE_SOURCE_DIR}/tools/cah_tool_io.c>"
)
set_target_properties(cah_test_abi_oracle PROPERTIES
    C_STANDARD 90
    C_STANDARD_REQUIRED ON
    C_EXTENSIONS OFF
)
target_include_directories(cah_test_abi_oracle PUBLIC
    "${CMAKE_SOURCE_DIR}/include"
    "${CMAKE_SOURCE_DIR}/generated"
)
if(COBOL_ABSTRACT_HTTP_STRICT_LINT AND NOT MSVC)
    target_compile_options(cah_test_abi_oracle PRIVATE
        -std=c89 -pedantic -Wall -Wextra -Werror
        -Wstrict-prototypes -Wmissing-prototypes -Wold-style-definition
        -Wdeclaration-after-statement -Wshadow -Wconversion
        $<$<BOOL:${APPLE}>:-Wno-deprecated-declarations>
    )
endif()
if(COBOL_ABSTRACT_HTTP_ENABLE_COVERAGE AND CMAKE_C_COMPILER_ID MATCHES "GNU|Clang|AppleClang")
    target_compile_options(cah_test_abi_oracle PRIVATE -O0 -g --coverage)
    target_link_options(cah_test_abi_oracle PUBLIC --coverage)
endif()
if(COBOL_ABSTRACT_HTTP_ENABLE_ASAN AND CMAKE_C_COMPILER_ID MATCHES "GNU|Clang|AppleClang")
    target_compile_options(cah_test_abi_oracle PRIVATE -O1 -g -fno-omit-frame-pointer -fsanitize=address,undefined)
    target_link_options(cah_test_abi_oracle PUBLIC -fsanitize=address,undefined)
endif()
target_link_libraries(cah_test_abi_oracle PUBLIC cobol_abstract_http_static)

if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/c/mock_loopback_server.c")
    add_library(cah_mock_server STATIC
        "${CMAKE_CURRENT_SOURCE_DIR}/c/mock_loopback_server.c"
    )
    set_target_properties(cah_mock_server PROPERTIES
        C_STANDARD 90
        C_STANDARD_REQUIRED ON
        C_EXTENSIONS OFF
    )
    target_include_directories(cah_mock_server PUBLIC
        "${CMAKE_CURRENT_SOURCE_DIR}/c"
        "${CMAKE_SOURCE_DIR}/include"
    )
    if(APPLE)
        target_compile_options(cah_mock_server PRIVATE -Wno-deprecated-declarations)
    endif()
    target_link_libraries(cah_mock_server PUBLIC
        cobol_abstract_http_static
        $<$<BOOL:${WIN32}>:ws2_32>
    )
    if(COBOL_ABSTRACT_HTTP_ENABLE_COVERAGE AND CMAKE_C_COMPILER_ID MATCHES "GNU|Clang|AppleClang")
        target_link_options(cah_mock_server PUBLIC --coverage)
    endif()
    if(COBOL_ABSTRACT_HTTP_ENABLE_ASAN AND CMAKE_C_COMPILER_ID MATCHES "GNU|Clang|AppleClang")
        target_compile_options(cah_mock_server PRIVATE -O1 -g -fno-omit-frame-pointer -fsanitize=address,undefined)
        target_link_options(cah_mock_server PUBLIC -fsanitize=address,undefined)
    endif()
endif()

if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/c/test_cah_bridge.c")
    add_executable(test_cah_bridge
        "${CMAKE_CURRENT_SOURCE_DIR}/c/test_cah_bridge.c"
    )
    set_target_properties(test_cah_bridge PROPERTIES
        C_STANDARD 90
        C_STANDARD_REQUIRED ON
        C_EXTENSIONS OFF
        ENABLE_EXPORTS ON
    )
    if(MINGW)
        target_link_options(test_cah_bridge PRIVATE "-Wl,--export-all-symbols")
    endif()
    target_include_directories(test_cah_bridge PRIVATE
        "${CMAKE_CURRENT_SOURCE_DIR}/c"
        "${CMAKE_SOURCE_DIR}/include"
        "${CMAKE_SOURCE_DIR}/generated"
    )
    target_include_directories(test_cah_bridge SYSTEM PRIVATE ${LIBCOB_INCLUDE_DIRS})
    target_link_libraries(test_cah_bridge PRIVATE
        cobol_abstract_http_static
        cah_test_abi_oracle
        $<$<TARGET_EXISTS:cah_mock_server>:cah_mock_server>
    )
    if(COBOL_ABSTRACT_HTTP_STRICT_LINT AND NOT MSVC)
        target_compile_options(test_cah_bridge PRIVATE
            -std=c89 -pedantic -Wall -Wextra -Werror
            -Wstrict-prototypes -Wmissing-prototypes -Wold-style-definition
            -Wdeclaration-after-statement -Wshadow -Wconversion
            $<$<BOOL:${APPLE}>:-Wno-deprecated-declarations>
        )
    endif()
    if(COBOL_ABSTRACT_HTTP_ENABLE_COVERAGE AND CMAKE_C_COMPILER_ID MATCHES "GNU|Clang|AppleClang")
        target_link_options(test_cah_bridge PRIVATE --coverage)
    endif()
    if(COBOL_ABSTRACT_HTTP_ENABLE_ASAN AND CMAKE_C_COMPILER_ID MATCHES "GNU|Clang|AppleClang")
        target_compile_options(test_cah_bridge PRIVATE -O1 -g -fno-omit-frame-pointer -fsanitize=address,undefined)
        target_link_options(test_cah_bridge PRIVATE -fsanitize=address,undefined)
    endif()
    add_test(NAME c89_bridge_suite COMMAND test_cah_bridge)
endif()

# Helper to build a COBOL executable linked against cobol_abstract_http_static
function(cah_add_cobol_test test_name cbl_file)
    if(NOT EXISTS "${cbl_file}")
        return()
    endif()
    set(_extra_cobc_flags ${ARGN})
    set(_obj "${CMAKE_CURRENT_BINARY_DIR}/${test_name}${CMAKE_C_OUTPUT_EXTENSION}")
    add_custom_command(
        OUTPUT "${_obj}"
        COMMAND ${CAH_COBC_CMD}
            -x -c -fstatic-call
            -Wall -Wextra -Werror
            ${_extra_cobc_flags}
            -I "${CMAKE_SOURCE_DIR}/include"
            -I "${CMAKE_SOURCE_DIR}/generated"
            -I "${CMAKE_SOURCE_DIR}/include/dialects/cobol60"
            -I "${CMAKE_SOURCE_DIR}/include/dialects/cobol61"
            -I "${CMAKE_SOURCE_DIR}/include/dialects/cobol61ext"
            -I "${CMAKE_SOURCE_DIR}/include/dialects/cobol65"
            -I "${CMAKE_SOURCE_DIR}/include/dialects/cobol68"
            -I "${CMAKE_SOURCE_DIR}/include/dialects/cobol74"
            -I "${CMAKE_SOURCE_DIR}/include/dialects/cobol2002"
            -I "${CMAKE_SOURCE_DIR}/include/dialects/cobol2014"
            -I "${CMAKE_SOURCE_DIR}/include/dialects/cobol2023"
            -o "${_obj}"
            "${cbl_file}"
        DEPENDS "${cbl_file}" cobol_abstract_http_static
        COMMENT "Compiling COBOL test ${test_name}"
        VERBATIM
    )
    add_executable(${test_name} "${_obj}")
    set_target_properties(${test_name} PROPERTIES
        LINKER_LANGUAGE C
        ENABLE_EXPORTS ON
    )
    if(MINGW)
        target_link_options(${test_name} PRIVATE "-Wl,--export-all-symbols")
    endif()
    target_link_libraries(${test_name} PRIVATE
        cobol_abstract_http_static
        cah_test_abi_oracle
        $<$<TARGET_EXISTS:cah_mock_server>:cah_mock_server>
        ${LIBCOB_LIBS_LIST}
    )
    if(COBOL_ABSTRACT_HTTP_ENABLE_COVERAGE AND CMAKE_C_COMPILER_ID MATCHES "GNU|Clang|AppleClang")
        target_link_options(${test_name} PRIVATE --coverage)
    endif()
    add_test(NAME "${test_name}" COMMAND "${test_name}")
endfunction()

# Generated raw ABI test + cross-language ABI layout test
cah_add_cobol_test(test_cobol_raw_abi
    "${CMAKE_SOURCE_DIR}/generated/cobol_abstract_http_raw_test.cbl"
    "--free"
)
cah_add_cobol_test(test_cobol_gen_abi
    "${CMAKE_CURRENT_SOURCE_DIR}/cobol/TGENABI.cbl"
    "--fixed" "-Wcolumn-overflow"
)

# Callable (non-main) COBOL tool objects for test_cobol_TTOOLS
set(CAH_TOOL_TEST_OBJS "")
foreach(_tmod CAHDOCC CAHTYPC CAHLINT CAHINST CAHCOVR CAHCOVC)
    set(_tsrc "${CMAKE_SOURCE_DIR}/tools/${_tmod}.cbl")
    if(EXISTS "${_tsrc}")
        set(_tobj "${CMAKE_CURRENT_BINARY_DIR}/tool_sub_${_tmod}${CMAKE_C_OUTPUT_EXTENSION}")
        add_custom_command(
            OUTPUT "${_tobj}"
            COMMAND ${CAH_COBC_CMD}
                -c -fstatic-call --fixed
                -Wall -Wextra -Werror -Wcolumn-overflow
                -I "${CMAKE_SOURCE_DIR}/include"
                -o "${_tobj}"
                "${_tsrc}"
            DEPENDS "${_tsrc}"
            COMMENT "Compiling callable tool object ${_tmod}"
            VERBATIM
        )
        list(APPEND CAH_TOOL_TEST_OBJS "${_tobj}")
    endif()
endforeach()

# Core & Subsystem COBOL Test Suites
set(_cah_test_cc_flags "")
if(CMAKE_C_COMPILER_ID MATCHES "Clang")
    set(_cah_test_cc_flags "-A" "-Wno-invalid-source-encoding")
endif()
foreach(_suite TERRF THDLBUF THTTP TMULTI TOAUTH2 TWS TSSE TMOD)
    cah_add_cobol_test("test_cobol_${_suite}"
        "${CMAKE_CURRENT_SOURCE_DIR}/cobol/${_suite}.cbl"
        "--fixed" "-Wcolumn-overflow" ${_cah_test_cc_flags}
    )
endforeach()

if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/cobol/TTOOLS.cbl")
    set(_ttools_obj "${CMAKE_CURRENT_BINARY_DIR}/test_cobol_TTOOLS${CMAKE_C_OUTPUT_EXTENSION}")
    add_custom_command(
        OUTPUT "${_ttools_obj}"
        COMMAND ${CAH_COBC_CMD}
            -x -c -fstatic-call --fixed
            -Wall -Wextra -Werror -Wcolumn-overflow
            -I "${CMAKE_SOURCE_DIR}/include"
            -I "${CMAKE_SOURCE_DIR}/generated"
            -o "${_ttools_obj}"
            "${CMAKE_CURRENT_SOURCE_DIR}/cobol/TTOOLS.cbl"
        DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/cobol/TTOOLS.cbl" ${CAH_TOOL_TEST_OBJS}
        COMMENT "Compiling COBOL test test_cobol_TTOOLS"
        VERBATIM
    )
    add_executable(test_cobol_TTOOLS "${_ttools_obj}" ${CAH_TOOL_TEST_OBJS})
    set_target_properties(test_cobol_TTOOLS PROPERTIES
        LINKER_LANGUAGE C
        ENABLE_EXPORTS ON
    )
    if(MINGW)
        target_link_options(test_cobol_TTOOLS PRIVATE "-Wl,--export-all-symbols")
    endif()
    target_link_libraries(test_cobol_TTOOLS PRIVATE
        cobol_abstract_http_static
        cah_test_abi_oracle
        ${LIBCOB_LIBS_LIST}
    )
    if(COBOL_ABSTRACT_HTTP_ENABLE_COVERAGE AND CMAKE_C_COMPILER_ID MATCHES "GNU|Clang|AppleClang")
        target_link_options(test_cobol_TTOOLS PRIVATE --coverage)
    endif()
    add_test(
        NAME test_cobol_TTOOLS
        COMMAND test_cobol_TTOOLS
        WORKING_DIRECTORY "${CMAKE_SOURCE_DIR}"
    )
endif()

# 10-Standard COBOL Dialect Live Suites
cah_add_cobol_test(test_dialect_cobol60
    "${CMAKE_CURRENT_SOURCE_DIR}/dialects/TD60.cbl"
    "--fixed" "-conf=${CMAKE_SOURCE_DIR}/config/dialects/cobol60.conf" "-Wcolumn-overflow" "-Wno-terminator"
)
cah_add_cobol_test(test_dialect_cobol61
    "${CMAKE_CURRENT_SOURCE_DIR}/dialects/TD61.cbl"
    "--fixed" "-conf=${CMAKE_SOURCE_DIR}/config/dialects/cobol61.conf" "-Wcolumn-overflow" "-Wno-terminator"
)
cah_add_cobol_test(test_dialect_cobol61ext
    "${CMAKE_CURRENT_SOURCE_DIR}/dialects/TD61EXT.cbl"
    "--fixed" "-conf=${CMAKE_SOURCE_DIR}/config/dialects/cobol61ext.conf" "-Wcolumn-overflow" "-Wno-terminator"
)
cah_add_cobol_test(test_dialect_cobol65
    "${CMAKE_CURRENT_SOURCE_DIR}/dialects/TD65.cbl"
    "--fixed" "-conf=${CMAKE_SOURCE_DIR}/config/dialects/cobol65.conf" "-Wcolumn-overflow" "-Wno-terminator"
)
cah_add_cobol_test(test_dialect_cobol68
    "${CMAKE_CURRENT_SOURCE_DIR}/dialects/TD68.cbl"
    "--fixed" "-conf=${CMAKE_SOURCE_DIR}/config/dialects/cobol68.conf" "-Wcolumn-overflow" "-Wno-terminator"
)
cah_add_cobol_test(test_dialect_cobol74
    "${CMAKE_CURRENT_SOURCE_DIR}/dialects/TD74.cbl"
    "--fixed" "-conf=${CMAKE_SOURCE_DIR}/config/dialects/cobol74.conf" "-Wcolumn-overflow" "-Wno-terminator"
)
cah_add_cobol_test(test_dialect_cobol85
    "${CMAKE_CURRENT_SOURCE_DIR}/dialects/TD85.cbl"
    "--fixed" "-conf=${CMAKE_SOURCE_DIR}/config/dialects/cobol85.conf" "-Wcolumn-overflow"
)
cah_add_cobol_test(test_dialect_cobol2002
    "${CMAKE_CURRENT_SOURCE_DIR}/dialects/TD2002.cbl"
    "--free" "-conf=${CMAKE_SOURCE_DIR}/config/dialects/cobol2002.conf" "-Wno-pending" "-Wno-prototypes"
)
cah_add_cobol_test(test_dialect_cobol2014
    "${CMAKE_CURRENT_SOURCE_DIR}/dialects/TD2014.cbl"
    "--free" "-conf=${CMAKE_SOURCE_DIR}/config/dialects/cobol2014.conf"
)
cah_add_cobol_test(test_dialect_cobol2023
    "${CMAKE_CURRENT_SOURCE_DIR}/dialects/TD2023.cbl"
    "--free" "-conf=${CMAKE_SOURCE_DIR}/config/dialects/cobol2023.conf"
)

# Python Formatting & Pre-commit Tooling Unit Test Suite
find_package(Python3 COMPONENTS Interpreter QUIET)
if(Python3_Interpreter_FOUND AND EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/python/test_precommit_scripts.py")
    add_test(
        NAME python_precommit_suite
        COMMAND "${Python3_EXECUTABLE}" -m unittest discover
            -s "${CMAKE_CURRENT_SOURCE_DIR}/python"
            -p "test_*.py"
        WORKING_DIRECTORY "${CMAKE_SOURCE_DIR}"
    )
endif()
