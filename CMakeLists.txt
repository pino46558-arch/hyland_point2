cmake_minimum_required(VERSION 3.16)
project(hyland_point LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_C_STANDARD 11)

option(RPI5_ES31 "Build for Raspberry Pi 5 / Batocera ARM64 using OpenGL ES 3.1" OFF)
option(USE_SYSTEM_RAYLIB "Use system-installed Raylib if available" OFF)

# Detect ARM64 / Batocera Linux automatically as convenience
if(CMAKE_SYSTEM_PROCESSOR MATCHES "aarch64|arm64" AND UNIX AND NOT APPLE)
    message(STATUS "Detected Linux ARM64 target (Raspberry Pi 5 / Batocera compatible)")
endif()

if(RPI5_ES31)
    # Raylib 5.5 CMake enum uses "ES 3.0" (defines GRAPHICS_API_OPENGL_ES3, native on OpenGL ES 3.1 / RPi 5)
    set(OPENGL_VERSION "ES 3.0" CACHE STRING "OpenGL version" FORCE)
    add_compile_definitions(GRAPHICS_API_OPENGL_ES3)
else()
    if(NOT DEFINED OPENGL_VERSION)
        set(OPENGL_VERSION "3.3" CACHE STRING "OpenGL version")
    endif()
endif()

# Locate or build Raylib 5.5
set(LOCAL_RAYLIB_DIR "${CMAKE_SOURCE_DIR}/third_party/raylib-5.5")

if(EXISTS "${LOCAL_RAYLIB_DIR}/CMakeLists.txt" AND NOT USE_SYSTEM_RAYLIB)
    message(STATUS "Using bundled Raylib sources at ${LOCAL_RAYLIB_DIR}")
    set(BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
    set(BUILD_GAMES OFF CACHE BOOL "" FORCE)
    set(ENABLE_WAYLAND OFF CACHE BOOL "" FORCE)
    if(RPI5_ES31)
        set(PLATFORM "DRM" CACHE STRING "" FORCE)
        set(OPENGL_VERSION "ES 3.0" CACHE STRING "" FORCE)
    else()
        set(PLATFORM "Desktop" CACHE STRING "" FORCE)
    endif()
    add_subdirectory("${LOCAL_RAYLIB_DIR}" "${CMAKE_BINARY_DIR}/raylib" EXCLUDE_FROM_ALL)
else()
    find_package(raylib QUIET)
    if(NOT raylib_FOUND)
        include(FetchContent)
        message(STATUS "Fetching Raylib 5.5 via FetchContent...")
        set(BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
        set(BUILD_GAMES OFF CACHE BOOL "" FORCE)
        if(RPI5_ES31)
            set(PLATFORM "DRM" CACHE STRING "" FORCE)
            set(OPENGL_VERSION "ES 3.0" CACHE STRING "" FORCE)
        else()
            set(PLATFORM "Desktop" CACHE STRING "" FORCE)
        endif()
        FetchContent_Declare(
            raylib
            GIT_REPOSITORY https://github.com/raysan5/raylib.git
            GIT_TAG 5.5
            GIT_SHALLOW TRUE
        )
        FetchContent_MakeAvailable(raylib)
    endif()
endif()

set(SOURCES
    src/main.cpp
    src/world.cpp
    src/player.cpp
    src/crafting.cpp
    src/phone_ui.cpp
    src/npc_ai.cpp
    src/save.cpp
)

add_executable(${PROJECT_NAME} ${SOURCES})

target_include_directories(${PROJECT_NAME} PRIVATE "${CMAKE_SOURCE_DIR}/include")
target_link_libraries(${PROJECT_NAME} PRIVATE raylib)

if(MSVC)
    target_compile_options(${PROJECT_NAME} PRIVATE /W3 /permissive-)
else()
    target_compile_options(${PROJECT_NAME} PRIVATE -Wall -Wextra -Wno-missing-field-initializers)
    if(NOT CMAKE_BUILD_TYPE)
        set(CMAKE_BUILD_TYPE Release)
    endif()
endif()

if(WIN32)
    target_link_libraries(${PROJECT_NAME} PRIVATE opengl32 gdi32 winmm)
    if(MINGW)
        target_link_options(${PROJECT_NAME} PRIVATE -static-libgcc -static-libstdc++ -Wl,-Bstatic -lwinpthread -Wl,-Bdynamic)
    endif()
elseif(UNIX AND NOT APPLE)
    target_link_libraries(${PROJECT_NAME} PRIVATE m pthread dl rt)
    if(RPI5_ES31)
        target_link_libraries(${PROJECT_NAME} PRIVATE GLESv2 EGL drm gbm atomic)
    else()
        target_link_libraries(${PROJECT_NAME} PRIVATE GL X11)
    endif()
endif()

# Place output directly in build root so ./savegame.json stays alongside executable
set_target_properties(${PROJECT_NAME} PROPERTIES
    RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}"
)
