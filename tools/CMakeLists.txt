# @file tools/CMakeLists.txt
# @brief Builds and installs self-hosted COBOL verification CLI executables
#        (cah-doc-check, cah-type-check, cah-lint, and optional coverage tools).

add_library(cah_tool_io_lib STATIC
    "${CMAKE_CURRENT_SOURCE_DIR}/cah_tool_io.c"
)
set_target_properties(cah_tool_io_lib PROPERTIES
    C_STANDARD 90
    C_STANDARD_REQUIRED ON
    C_EXTENSIONS OFF
    POSITION_INDEPENDENT_CODE ON
)
target_include_directories(cah_tool_io_lib PUBLIC
    "${CMAKE_SOURCE_DIR}/include"
)
if(COBOL_ABSTRACT_HTTP_STRICT_LINT AND NOT MSVC)
    target_compile_options(cah_tool_io_lib PRIVATE
        -std=c89
        -pedantic
        -Wall
        -Wextra
        -Werror
        -Wstrict-prototypes
        -Wmissing-prototypes
        -Wold-style-definition
        -Wdeclaration-after-statement
        -Wshadow
        -Wconversion
        $<$<BOOL:${APPLE}>:-Wno-deprecated-declarations>
    )
endif()
if(COBOL_ABSTRACT_HTTP_ENABLE_COVERAGE AND CMAKE_C_COMPILER_ID MATCHES "GNU|Clang|AppleClang")
    target_compile_options(cah_tool_io_lib PUBLIC -O0 -g --coverage)
    target_link_options(cah_tool_io_lib PUBLIC --coverage)
endif()

set(_CAH_INSTALLED_TOOLS "")

function(cah_add_tool_executable exe_name cbl_basename)
    set(_cbl_path "${CMAKE_CURRENT_SOURCE_DIR}/${cbl_basename}.cbl")
    if(NOT EXISTS "${_cbl_path}")
        return()
    endif()
    set(_obj "${CMAKE_CURRENT_BINARY_DIR}/${cbl_basename}${CMAKE_C_OUTPUT_EXTENSION}")
    set(_extra_objs "")
    foreach(_extra_cbl IN LISTS ARGN)
        if(EXISTS "${_extra_cbl}")
            get_filename_component(_extra_we "${_extra_cbl}" NAME_WE)
            set(_extra_obj "${CMAKE_CURRENT_BINARY_DIR}/${_extra_we}${CMAKE_C_OUTPUT_EXTENSION}")
            add_custom_command(
                OUTPUT "${_extra_obj}"
                COMMAND "${COBC_EXECUTABLE}"
                    -c -fstatic-call
                    --fixed
                    -Wall -Wextra -Werror -Wcolumn-overflow
                    -I "${CMAKE_SOURCE_DIR}/include"
                    -o "${_extra_obj}"
                    "${_extra_cbl}"
                DEPENDS "${_extra_cbl}" "${CMAKE_SOURCE_DIR}/include/cah_tool_io.h"
                COMMENT "Compiling COBOL helper object ${_extra_we}"
                VERBATIM
            )
            list(APPEND _extra_objs "${_extra_obj}")
        endif()
    endforeach()
    add_custom_command(
        OUTPUT "${_obj}"
        COMMAND "${COBC_EXECUTABLE}"
            -x -c -fstatic-call
            --fixed
            -Wall -Wextra -Werror -Wcolumn-overflow
            -I "${CMAKE_SOURCE_DIR}/include"
            -o "${_obj}"
            "${_cbl_path}"
        DEPENDS "${_cbl_path}" "${CMAKE_SOURCE_DIR}/include/cah_tool_io.h"
        COMMENT "Compiling COBOL CLI tool ${exe_name}"
        VERBATIM
    )
    add_executable(${exe_name} "${_obj}" ${_extra_objs})
    set_target_properties(${exe_name} PROPERTIES LINKER_LANGUAGE C)
    target_link_libraries(${exe_name} PRIVATE
        cah_tool_io_lib
        ${LIBCOB_LIBS_LIST}
    )
    if(COBOL_ABSTRACT_HTTP_ENABLE_COVERAGE AND CMAKE_C_COMPILER_ID MATCHES "GNU|Clang|AppleClang")
        target_link_options(${exe_name} PRIVATE --coverage)
    endif()
    set(_list "${_CAH_INSTALLED_TOOLS}")
    list(APPEND _list "${exe_name}")
    set(_CAH_INSTALLED_TOOLS "${_list}" PARENT_SCOPE)
endfunction()

cah_add_tool_executable(cah-doc-check CAHDOCC)
cah_add_tool_executable(cah-type-check CAHTYPC)
cah_add_tool_executable(cah-lint CAHLINT)
cah_add_tool_executable(cah-inst CAHINST)
if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/CAHCOVR.cbl")
    cah_add_tool_executable(cah-cov-check CAHCOVC "${CMAKE_CURRENT_SOURCE_DIR}/CAHCOVR.cbl")
else()
    cah_add_tool_executable(cah-cov-check CAHCOVC)
endif()

if(_CAH_INSTALLED_TOOLS)
    install(TARGETS ${_CAH_INSTALLED_TOOLS}
        RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}"
    )
endif()
