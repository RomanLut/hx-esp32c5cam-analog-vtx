cmake_minimum_required(VERSION 3.16.0)
# Without it ESP-IDF asks git for a version, which fails in a repository without commits.
set(PROJECT_VER "0.1")
include($ENV{IDF_PATH}/tools/cmake/project.cmake)
project(hx-esp32c5cam-analog-vtx)
