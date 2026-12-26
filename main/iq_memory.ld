/* Puts the buffers of the library for the radio tests into parts of the player's memory banks that are free (iq_radio.h
 * has the plan). They take 45 KB, and all other data has to fit in front of the banks. The library does not need them for
 * what this firmware does with it, apart from its start. IqRadio::init() clears them. */
SECTIONS
{
    .vtx_library1 0x40837c00 (NOLOAD) :
    {
        _vtx_library1_start = .;
        *librftest.a:mac_common.*(.bss.txbuffer)
        _vtx_library1_end = .;
    }
    .vtx_library3 0x40855c00 (NOLOAD) :
    {
        _vtx_library3_start = .;
        *librftest.a:mac_common.*(.bss.RX_aplkbk .bss.RX_ampdu_entry0_buf .bss.RX_bufflk .bss.RX_aplenbk .bss.RX_ampdu_entrysd0_buf)
        _vtx_library3_end = .;
    }
    .vtx_library2 0x40850200 (NOLOAD) :
    {
        _vtx_library2_start = .;
        *librftest.a:mac_common.*(.bss.RX_ampdu_buff0_buf)
        _vtx_library2_end = .;
    }
}
INSERT AFTER .dram0.bss;

ASSERT(_vtx_library1_end <= 0x4083d800, "The first buffer of the library overlaps the tables in bank 1")
ASSERT(_vtx_library2_end <= 0x40854200, "The second buffer of the library overlaps the tables in bank 2")
ASSERT(_vtx_library3_end <= 0x40857800, "The small buffers of the library run into the samples of bank 2")
ASSERT(_vtx_library3_end - _vtx_library3_start >= 4720, "Not all small buffers of the library were found")
ASSERT(_vtx_library1_end > _vtx_library1_start && _vtx_library2_end > _vtx_library2_start, "The buffers of the library were not found")
ASSERT(_bss_end <= 0x40820000, "The data runs into the memory banks of the player")
