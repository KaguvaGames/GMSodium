cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party: libsodium, vendored and compiled into the extension.
#
#  - third_party/libsodium/src is src/libsodium of the libsodium 1.0.22 release tarball
#    (https://github.com/jedisct1/libsodium/releases/tag/1.0.22-RELEASE, ISC licence, minisign signature checked with
#    libsodium's published key), plus include/sodium/version.h taken from builds/msvc/version.h. The *.S files are
#    kept but not built (no HAVE_AMD64_ASM: every algorithm has a C implementation).
#    To update: replace src/ with the new release's src/libsodium, copy its builds/msvc/version.h to
#    src/include/sodium/version.h, change LIBSODIUM_VERSION below and compare the macros with the release's build.zig.
#  - libsodium has no CMake build of its own: the configure results that matter are set below per platform, the same
#    ones its build.zig sets. CPU-specific code (SSSE3/AVX2/AVX-512, ARM crypto) is compiled with target attributes
#    inside libsodium and picked at run time (sodium_runtime_has_*), so no -m flags are needed.
#  - Built as an OBJECT library whose objects go straight into our library (EXT_MAIN_TARGET): the shared library on
#    desktop / Android and the static library in the iOS xcframework (a separate static library would be left out of
#    the iOS .a). Nothing extra to ship.
# =============================================================================

enable_language(C)
add_library(ext_third_party INTERFACE)

set(LIBSODIUM_VERSION "1.0.22")
set(SODIUM_ROOT "${CMAKE_CURRENT_LIST_DIR}/libsodium")
set(SODIUM_SRC "${SODIUM_ROOT}/src")

if(NOT EXISTS "${SODIUM_SRC}/include/sodium.h" OR NOT EXISTS "${SODIUM_SRC}/include/sodium/version.h")
  message(FATAL_ERROR "[third_party] libsodium sources not found. Searched: ${SODIUM_SRC}/include/sodium.h, "
                      "${SODIUM_SRC}/include/sodium/version.h")
endif()

file(GLOB_RECURSE SODIUM_C_FILES CONFIGURE_DEPENDS "${SODIUM_SRC}/*.c")
add_library(tp_sodium OBJECT ${SODIUM_C_FILES})
set_target_properties(tp_sodium PROPERTIES POSITION_INDEPENDENT_CODE ON C_VISIBILITY_PRESET hidden C_STANDARD 11)
target_include_directories(tp_sodium PUBLIC "${SODIUM_SRC}/include" PRIVATE "${SODIUM_SRC}/include/sodium")
target_compile_definitions(tp_sodium PUBLIC SODIUM_STATIC=1 PRIVATE NATIVE_LITTLE_ENDIAN=1)

# 64-bit targets have a 128-bit integer type (faster Curve25519 / Poly1305)
if(CMAKE_SIZEOF_VOID_P EQUAL 8 AND NOT MSVC)
  target_compile_definitions(tp_sodium PRIVATE HAVE_TI_MODE=1)
endif()

# CPU
if(CMAKE_OSX_ARCHITECTURES)
  set(_sodium_archs "${CMAKE_OSX_ARCHITECTURES}")
else()
  set(_sodium_archs "${CMAKE_SYSTEM_PROCESSOR}")
endif()
string(TOLOWER "${_sodium_archs}" _sodium_archs)
set(_SODIUM_X86_DEFS HAVE_CPUID=1 HAVE_MMINTRIN_H=1 HAVE_EMMINTRIN_H=1 HAVE_PMMINTRIN_H=1 HAVE_TMMINTRIN_H=1
    HAVE_SMMINTRIN_H=1 HAVE_AVXINTRIN_H=1 HAVE_AVX2INTRIN_H=1 HAVE_AVX512FINTRIN_H=1 HAVE_WMMINTRIN_H=1 HAVE_RDRAND=1)
if(MSVC)
  # libsodium's private/common.h enables the intrinsics for MSVC itself
elseif(APPLE AND _sodium_archs MATCHES ";")
  # one compile for several CPUs (universal macOS, simulator arm64 + x86_64): defines per architecture
  foreach(_d IN LISTS _SODIUM_X86_DEFS)
    target_compile_options(tp_sodium PRIVATE "SHELL:-Xarch_x86_64 -D${_d}")
  endforeach()
  target_compile_options(tp_sodium PRIVATE "SHELL:-Xarch_arm64 -DHAVE_ARMCRYPTO=1")
elseif(_sodium_archs MATCHES "x86_64|amd64")
  target_compile_definitions(tp_sodium PRIVATE ${_SODIUM_X86_DEFS})
elseif(_sodium_archs MATCHES "aarch64|arm64")
  target_compile_definitions(tp_sodium PRIVATE HAVE_ARMCRYPTO=1)
endif()

# Operating system (as libsodium's build.zig)
if(MSVC)
  target_compile_definitions(tp_sodium PRIVATE inline=__inline _CRT_SECURE_NO_WARNINGS)
  target_compile_options(tp_sodium PRIVATE /W1)   # third-party code: keep its warnings out of our /W4 build
else()
  target_compile_definitions(tp_sodium PRIVATE CONFIGURED=1 HAVE_INTTYPES_H=1 HAVE_STDINT_H=1 HAVE_ATOMIC_OPS=1
    HAVE_C11_MEMORY_FENCES=1 HAVE_GCC_MEMORY_FENCES=1 HAVE_INLINE_ASM=1 TLS=_Thread_local HAVE_CLOCK_GETTIME=1
    HAVE_NANOSLEEP=1 HAVE_POSIX_MEMALIGN=1 HAVE_SYS_PARAM_H=1 HAVE_MMAP=1 HAVE_MPROTECT=1 HAVE_MLOCK=1 HAVE_MADVISE=1
    HAVE_SYS_MMAN_H=1 HAVE_SYSCONF=1 HAVE_GETPID=1 HAVE_RAISE=1 HAVE_PTHREAD=1)
  target_compile_options(tp_sodium PRIVATE -w -fno-strict-aliasing -fno-strict-overflow -fwrapv)
  if(APPLE)
    target_compile_definitions(tp_sodium PRIVATE HAVE_ARC4RANDOM=1 HAVE_ARC4RANDOM_BUF=1 HAVE_MEMSET_S=1)
    # (the xcframework sub-builds say CMAKE_SYSTEM_NAME=Darwin with an iphoneos / appletv sysroot)
    if(CMAKE_SYSTEM_NAME STREQUAL "Darwin" AND NOT CMAKE_OSX_SYSROOT MATCHES "iphone|appletv|watch|xr")
      # macOS: getentropy() from <sys/random.h>. iOS / tvOS SDKs have neither: libsodium reads /dev/urandom there.
      target_compile_definitions(tp_sodium PRIVATE HAVE_GETENTROPY=1 HAVE_SYS_RANDOM_H=1)
    endif()
  elseif(ANDROID)
    # getrandom() only exists from API 28: without HAVE_GETRANDOM libsodium reads /dev/urandom (every API level)
    target_compile_definitions(tp_sodium PRIVATE _GNU_SOURCE=1)
  else()
    # Linux: getrandom() through <sys/random.h> (glibc 2.25+)
    target_compile_definitions(tp_sodium PRIVATE _GNU_SOURCE=1 HAVE_SYS_RANDOM_H=1 HAVE_GETRANDOM=1
      HAVE_SYS_AUXV_H=1 HAVE_WEAK_SYMBOLS=1)
  endif()
endif()

if(NOT EXT_MAIN_TARGET)
  set(EXT_MAIN_TARGET "${PROJECT_NAME}")
endif()
target_sources(${EXT_MAIN_TARGET} PRIVATE $<TARGET_OBJECTS:tp_sodium>)
target_include_directories(ext_third_party INTERFACE "${SODIUM_SRC}/include")
target_compile_definitions(ext_third_party INTERFACE SODIUM_STATIC=1)
if(WIN32)
  target_link_libraries(ext_third_party INTERFACE advapi32)   # RtlGenRandom (SystemFunction036)
elseif(UNIX AND NOT APPLE AND NOT ANDROID)
  target_link_libraries(ext_third_party INTERFACE pthread)
endif()
