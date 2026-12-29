cmake_minimum_required(VERSION 3.16)
project(VoiceJumpCore LANGUAGES CXX)

add_library(voicejump_core
    src/sound_detector.cpp
)

target_include_directories(voicejump_core
    PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include
)

target_compile_features(voicejump_core PUBLIC cxx_std_17)
