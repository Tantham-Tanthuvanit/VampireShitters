cmake_minimum_required(VERSION 3.20)

project(VampireShitters
    VERSION 0.1.0
    DESCRIPTION "C++ raylib project"
    LANGUAGES CXX
)

# C++ standard
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# Export compile_commands.json for IDE / clangd IntelliSense
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# Output directories
set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/lib")
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/lib")
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")

# Allow finding locally installed packages (e.g. ~/.local) as well as system packages
list(APPEND CMAKE_PREFIX_PATH "$ENV{HOME}/.local")

# Prefer an already-installed raylib package; otherwise fetch and build raylib automatically
set(RAYLIB_VERSION 5.5)
find_package(raylib QUIET)

if(NOT raylib_FOUND)
    message(STATUS "raylib not found in system/prefix paths; fetching raylib ${RAYLIB_VERSION} via FetchContent...")
    include(FetchContent)
    set(FETCHCONTENT_QUIET OFF)
    set(BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
    set(BUILD_GAMES OFF CACHE BOOL "" FORCE)

    FetchContent_Declare(
        raylib
        GIT_REPOSITORY https://github.com/raysan5/raylib.git
        GIT_TAG ${RAYLIB_VERSION}
        GIT_SHALLOW TRUE
        GIT_PROGRESS TRUE
    )
    FetchContent_MakeAvailable(raylib)
endif()

# Collect sources (or list explicitly as the project grows)
file(GLOB_RECURSE PROJECT_SOURCES CONFIGURE_DEPENDS
    "${CMAKE_CURRENT_SOURCE_DIR}/src/*.cpp"
    "${CMAKE_CURRENT_SOURCE_DIR}/src/*.c"
)

add_executable(${PROJECT_NAME} ${PROJECT_SOURCES})

target_include_directories(${PROJECT_NAME}
    PRIVATE
        "${CMAKE_CURRENT_SOURCE_DIR}/include"
        "${CMAKE_CURRENT_SOURCE_DIR}/src"
)

target_link_libraries(${PROJECT_NAME}
    PRIVATE
        raylib
)

# Asset path macro so assets resolve cleanly regardless of working directory
target_compile_definitions(${PROJECT_NAME}
    PRIVATE
        ASSETS_PATH="${CMAKE_CURRENT_SOURCE_DIR}/assets/"
)

# Sensible compiler warnings
if(MSVC)
    target_compile_options(${PROJECT_NAME} PRIVATE /W4)
else()
    target_compile_options(${PROJECT_NAME} PRIVATE -Wall -Wextra -Wpedantic)
endif()

# On macOS, raylib requires Cocoa/IOKit/CoreVideo frameworks when statically linked
if(APPLE)
    target_link_libraries(${PROJECT_NAME} PRIVATE
        "-framework IOKit"
        "-framework Cocoa"
        "-framework OpenGL"
    )
endif()
