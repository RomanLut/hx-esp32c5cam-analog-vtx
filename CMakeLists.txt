cmake_minimum_required(VERSION 3.16.0)
# Without it ESP-IDF asks git for a version, which fails in a repository without commits.
set(PROJECT_VER "0.1")
include($ENV{IDF_PATH}/tools/cmake/project.cmake)
project(hx-esp32c5cam-analog-vtx)
# Has to come before the linker scripts of ESP-IDF, so it cannot belong to a component. In this form, because PlatformIO
# leaves out memory.ld when it finds an option that starts with -Wl,-T.
target_link_options(${CMAKE_PROJECT_NAME}.elf PRIVATE "SHELL:-T ${CMAKE_SOURCE_DIR}/main/iq_memory.ld")
