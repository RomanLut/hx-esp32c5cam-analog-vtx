idf_component_register(SRCS "main.cpp" "fm_radio.cpp" "field_player.cpp" "fm_play_groups.S" "fm_play_color.S" "camera.cpp" "osd.cpp" "osd_font.S"
                       PRIV_REQUIRES esp_phy esp_wifi bt nvs_flash esp_timer hal soc esp_hw_support esp_driver_gpio esp_driver_i2c esp_driver_ledc
                       INCLUDE_DIRS ".")
