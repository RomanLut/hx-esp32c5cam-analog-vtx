#pragma once

#include <cstdint>

#include "esp_attr.h"
#include "hal/uart_ll.h"
#include "hal/usb_serial_jtag_ll.h"

// Console input straight from the hardware, because the drivers need interrupts, which are off while the picture is sent.
// Boards with a USB-UART bridge use UART0, boards with the USB pins of the chip its own USB port. Both work.
namespace vtx
{

//===================================================================================
//===================================================================================
// Tells whether any byte waits.
FORCE_INLINE_ATTR bool consoleHasInput()
{
    return uart_ll_get_rxfifo_len(&UART0) != 0 || usb_serial_jtag_ll_rxfifo_data_available() != 0;
}

//===================================================================================
//===================================================================================
// Takes one byte. Returns false when there is none.
inline bool consoleRead(uint8_t& byte)
{
    if (uart_ll_get_rxfifo_len(&UART0) != 0)
    {
        uart_ll_read_rxfifo(&UART0, &byte, 1);
        return true;
    }
    return usb_serial_jtag_ll_read_rxfifo(&byte, 1) == 1;
}

} // namespace vtx
