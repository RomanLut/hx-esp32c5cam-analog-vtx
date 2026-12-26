idf_component_register(SRCS "main.cpp" "iq_radio.cpp" "field_player.cpp" "iq_units.S" "camera.cpp" "osd.cpp" "osd_font.S"
                       PRIV_REQUIRES esp_phy esp_wifi bt nvs_flash esp_timer heap hal soc esp_hw_support esp_driver_gpio esp_driver_i2c esp_driver_ledc
                       INCLUDE_DIRS ".")
# After the option for size that the rest of the firmware is compiled with.
target_compile_options(${COMPONENT_LIB} PRIVATE -O2)
