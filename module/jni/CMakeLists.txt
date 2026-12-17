cmake_minimum_required(VERSION 3.18.1)
project(yasvara_zygisk LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

add_library(yasvara_zygisk SHARED
    main.cpp
)

target_link_libraries(yasvara_zygisk
    log
    dl
)

set_target_properties(yasvara_zygisk PROPERTIES
    OUTPUT_NAME "yasvara_zygisk"
    LINK_FLAGS "-s -Wl,--gc-sections"
)
