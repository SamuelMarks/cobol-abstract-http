# @file src/CMakeLists.txt
# @brief Builds static (libcobol_abstract_http.a) and shared
#        (libcobol_abstract_http.dylib/.so/.dll) libraries from C89 FFI shims,
#        C89 handle/buffer/callback bridge units, and COBOL SDK modules.

set(CAH_C89_BRIDGE_SOURCES
    "${CMAKE_SOURCE_DIR}/generated/c_abstract_http_cobol_shim.c"
    "${CMAKE_CURRENT_SOURCE_DIR}/ffi/cah_cobol_registry.c"
    "${CMAKE_CURRENT_SOURCE_DIR}/ffi/cah_cobol_bridge.c"
    "${CMAKE_CURRENT_SOURCE_DIR}/ffi/cah_cobol_callbacks.c"
    "${CMAKE_CURRENT_SOURCE_DIR}/ffi/cah_cobol_comm60.c"
)

set(CAH_COPYBOOK_DEPS
    "${CMAKE_SOURCE_DIR}/generated/c_abstract_http.cpy"
    "${CMAKE_SOURCE_DIR}/include/cah-err.cpy"
    "${CMAKE_SOURCE_DIR}/include/cah-types.cpy"
)

if(EXISTS "${CMAKE_SOURCE_DIR}/include/cobol-abstract-http.cpy")
    list(APPEND CAH_COPYBOOK_DEPS "${CMAKE_SOURCE_DIR}/include/cobol-abstract-http.cpy")
endif()

set(CAH_COBOL_SDK_CANDIDATES
    "${CMAKE_SOURCE_DIR}/generated/cobol_abstract_http_raw.cbl"
    "${CMAKE_CURRENT_SOURCE_DIR}/core/CAHERRF.cbl"
    "${CMAKE_CURRENT_SOURCE_DIR}/core/CAHTYPV.cbl"
    "${CMAKE_CURRENT_SOURCE_DIR}/core/CAHSTR.cbl"
    "${CMAKE_CURRENT_SOURCE_DIR}/http/CAHINIT.cbl"
    "${CMAKE_CURRENT_SOURCE_DIR}/http/CAHHDR.cbl"
    "${CMAKE_CURRENT_SOURCE_DIR}/http/CAHCKIE.cbl"
    "${CMAKE_CURRENT_SOURCE_DIR}/http/CAHPART.cbl"
    "${CMAKE_CURRENT_SOURCE_DIR}/http/CAHREQ.cbl"
    "${CMAKE_CURRENT_SOURCE_DIR}/http/CAHSEND.cbl"
    "${CMAKE_CURRENT_SOURCE_DIR}/http/CAHRES.cbl"
    "${CMAKE_CURRENT_SOURCE_DIR}/http/CAHMULT.cbl"
    "${CMAKE_CURRENT_SOURCE_DIR}/auth/CAHAUTH.cbl"
    "${CMAKE_CURRENT_SOURCE_DIR}/auth/CAHOAU2.cbl"
    "${CMAKE_CURRENT_SOURCE_DIR}/stream/CAHWS.cbl"
    "${CMAKE_CURRENT_SOURCE_DIR}/stream/CAHSSE.cbl"
    "${CMAKE_CURRENT_SOURCE_DIR}/modality/CAHLOOP.cbl"
    "${CMAKE_CURRENT_SOURCE_DIR}/modality/CAHTHRD.cbl"
    "${CMAKE_CURRENT_SOURCE_DIR}/modality/CAHCORO.cbl"
    "${CMAKE_CURRENT_SOURCE_DIR}/modality/CAHACT.cbl"
    "${CMAKE_CURRENT_SOURCE_DIR}/modality/CAHPROC.cbl"
    "${CMAKE_CURRENT_SOURCE_DIR}/modality/CAHCMP.cbl"
    "${CMAKE_CURRENT_SOURCE_DIR}/dialects/cobol60/CAH60AD.cbl"
    "${CMAKE_CURRENT_SOURCE_DIR}/dialects/cobol61/CAH61AD.cbl"
    "${CMAKE_CURRENT_SOURCE_DIR}/dialects/cobol61ext/CAH61XAD.cbl"
    "${CMAKE_CURRENT_SOURCE_DIR}/dialects/cobol65/CAH65AD.cbl"
    "${CMAKE_CURRENT_SOURCE_DIR}/dialects/cobol74/CAH74URL.cbl"
    "${CMAKE_CURRENT_SOURCE_DIR}/dialects/cobol2002/CAHOO.cbl"
    "${CMAKE_CURRENT_SOURCE_DIR}/dialects/cobol2014/CAH14DYN.cbl"
    "${CMAKE_CURRENT_SOURCE_DIR}/dialects/cobol2023/CAH23JSN.cbl"
)

file(MAKE_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/cob_objs")

set(CAH_COBOL_OBJECTS "")
foreach(_cbl_src IN LISTS CAH_COBOL_SDK_CANDIDATES)
    if(EXISTS "${_cbl_src}")
        get_filename_component(_cbl_we "${_cbl_src}" NAME_WE)
        set(_cbl_obj "${CMAKE_CURRENT_BINARY_DIR}/cob_objs/${_cbl_we}${CMAKE_C_OUTPUT_EXTENSION}")

        set(_cobc_call_flag "-fstatic-call")
        set(_cobc_fmt_flags "--fixed" "-Wcolumn-overflow")
        set(_cobc_post_warn_flags "")
        if(_cbl_src MATCHES "cobol_abstract_http_raw\\.cbl$")
            set(_cobc_call_flag "")
            set(_cobc_fmt_flags "--free")
        elseif(_cbl_src MATCHES "/dialects/cobol60/")
            set(_cobc_fmt_flags "--fixed" "-conf=${CMAKE_SOURCE_DIR}/config/dialects/cobol60.conf" "-Wcolumn-overflow")
            set(_cobc_post_warn_flags "-Wno-terminator")
        elseif(_cbl_src MATCHES "/dialects/cobol61/")
            set(_cobc_fmt_flags "--fixed" "-conf=${CMAKE_SOURCE_DIR}/config/dialects/cobol61.conf" "-Wcolumn-overflow")
            set(_cobc_post_warn_flags "-Wno-terminator")
        elseif(_cbl_src MATCHES "/dialects/cobol61ext/")
            set(_cobc_fmt_flags "--fixed" "-conf=${CMAKE_SOURCE_DIR}/config/dialects/cobol61ext.conf" "-Wcolumn-overflow")
            set(_cobc_post_warn_flags "-Wno-terminator")
        elseif(_cbl_src MATCHES "/dialects/cobol65/")
            set(_cobc_fmt_flags "--fixed" "-conf=${CMAKE_SOURCE_DIR}/config/dialects/cobol65.conf" "-Wcolumn-overflow")
            set(_cobc_post_warn_flags "-Wno-terminator")
        elseif(_cbl_src MATCHES "/dialects/cobol74/")
            set(_cobc_fmt_flags "--fixed" "-conf=${CMAKE_SOURCE_DIR}/config/dialects/cobol74.conf" "-Wcolumn-overflow")
            set(_cobc_post_warn_flags "-Wno-terminator")
        elseif(_cbl_src MATCHES "/dialects/cobol2002/")
            set(_cobc_fmt_flags "--free" "-conf=${CMAKE_SOURCE_DIR}/config/dialects/cobol2002.conf")
            set(_cobc_post_warn_flags "-Wno-pending")
        elseif(_cbl_src MATCHES "/dialects/cobol2014/")
            set(_cobc_fmt_flags "--free" "-conf=${CMAKE_SOURCE_DIR}/config/dialects/cobol2014.conf")
        elseif(_cbl_src MATCHES "/dialects/cobol2023/")
            set(_cobc_fmt_flags "--free" "-conf=${CMAKE_SOURCE_DIR}/config/dialects/cobol2023.conf")
        endif()

        set(_cobc_pic_flags "")
        if(UNIX AND NOT APPLE)
            set(_cobc_pic_flags "-A" "-fPIC")
        endif()

        add_custom_command(
            OUTPUT "${_cbl_obj}"
            COMMAND "${COBC_EXECUTABLE}"
                -c ${_cobc_call_flag}
                ${_cobc_pic_flags}
                ${_cobc_fmt_flags}
                -Wall -Wextra -Werror
                ${_cobc_post_warn_flags}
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
                -o "${_cbl_obj}"
                "${_cbl_src}"
            DEPENDS "${_cbl_src}" ${CAH_COPYBOOK_DEPS}
            COMMENT "Compiling COBOL SDK object ${_cbl_we}"
            VERBATIM
        )
        list(APPEND CAH_COBOL_OBJECTS "${_cbl_obj}")
    endif()
endforeach()

add_custom_target(cah_cobol_objs DEPENDS ${CAH_COBOL_OBJECTS})

function(cah_configure_c89_target tgt)
    set_target_properties(${tgt} PROPERTIES
        C_STANDARD 90
        C_STANDARD_REQUIRED ON
        C_EXTENSIONS OFF
        POSITION_INDEPENDENT_CODE ON
    )
    target_include_directories(${tgt}
        PUBLIC
            "$<BUILD_INTERFACE:${CMAKE_SOURCE_DIR}/include>"
            "$<BUILD_INTERFACE:${CMAKE_SOURCE_DIR}/generated>"
            "$<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>"
    )
    target_include_directories(${tgt} SYSTEM PRIVATE ${LIBCOB_INCLUDE_DIRS})
    target_compile_definitions(${tgt} PUBLIC
        $<$<BOOL:${C_ABSTRACT_HTTP_ENABLE_WEBSOCKETS}>:C_ABSTRACT_HTTP_ENABLE_WEBSOCKETS=1>
        $<$<BOOL:${C_ABSTRACT_HTTP_ENABLE_SSE}>:C_ABSTRACT_HTTP_ENABLE_SSE=1>
        $<$<BOOL:${C_ABSTRACT_HTTP_MULTIPLATFORM_INTEGRATION}>:C_ABSTRACT_HTTP_MULTIPLATFORM_INTEGRATION=1>
    )
    if(COBOL_ABSTRACT_HTTP_STRICT_LINT AND NOT MSVC)
        target_compile_options(${tgt} PRIVATE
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
        target_compile_options(${tgt} PUBLIC -O0 -g --coverage)
        target_link_options(${tgt} PUBLIC --coverage)
    endif()
    if(COBOL_ABSTRACT_HTTP_ENABLE_ASAN AND CMAKE_C_COMPILER_ID MATCHES "GNU|Clang|AppleClang")
        target_compile_options(${tgt} PUBLIC -O1 -g -fno-omit-frame-pointer -fsanitize=address,undefined)
        target_link_options(${tgt} PUBLIC -fsanitize=address,undefined)
    endif()
    target_link_libraries(${tgt} PUBLIC c-abstract-http ${LIBCOB_LIBS_LIST})
endfunction()

# Static Archive: libcobol_abstract_http.a
add_library(cobol_abstract_http_static STATIC
    ${CAH_C89_BRIDGE_SOURCES}
    ${CAH_COBOL_OBJECTS}
)
if(MSVC)
    set(_cah_static_out_name cobol_abstract_http_static)
else()
    set(_cah_static_out_name cobol_abstract_http)
endif()
set_target_properties(cobol_abstract_http_static PROPERTIES
    OUTPUT_NAME "${_cah_static_out_name}"
    LINKER_LANGUAGE C
)
add_dependencies(cobol_abstract_http_static cah_cobol_objs)
cah_configure_c89_target(cobol_abstract_http_static)

# Shared Library: libcobol_abstract_http.dylib / .so / .dll
add_library(cobol_abstract_http_shared SHARED
    ${CAH_C89_BRIDGE_SOURCES}
    ${CAH_COBOL_OBJECTS}
)
set_target_properties(cobol_abstract_http_shared PROPERTIES
    OUTPUT_NAME cobol_abstract_http
    VERSION "${PROJECT_VERSION}"
    SOVERSION 0
    LINKER_LANGUAGE C
)
add_dependencies(cobol_abstract_http_shared cah_cobol_objs)
if(WIN32)
    set_target_properties(cobol_abstract_http_shared PROPERTIES WINDOWS_EXPORT_ALL_SYMBOLS ON)
endif()
cah_configure_c89_target(cobol_abstract_http_shared)

add_library(cobol-abstract-http::static ALIAS cobol_abstract_http_static)
add_library(cobol-abstract-http::shared ALIAS cobol_abstract_http_shared)

# Install rules
install(TARGETS cobol_abstract_http_static cobol_abstract_http_shared
    ARCHIVE DESTINATION "${CMAKE_INSTALL_LIBDIR}"
    LIBRARY DESTINATION "${CMAKE_INSTALL_LIBDIR}"
    RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}"
)
install(DIRECTORY "${CMAKE_SOURCE_DIR}/include/"
    DESTINATION "${CMAKE_INSTALL_INCLUDEDIR}/cobol-abstract-http"
)
install(FILES
    "${CMAKE_SOURCE_DIR}/generated/c_abstract_http.cpy"
    "${CMAKE_SOURCE_DIR}/generated/c_abstract_http_cobol_shim.h"
    DESTINATION "${CMAKE_INSTALL_INCLUDEDIR}/cobol-abstract-http"
)
