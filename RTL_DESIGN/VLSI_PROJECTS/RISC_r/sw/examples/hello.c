/* hello.c - first program loaded at run time */
#include "rv.h"

int main(void)
{
    COLOR = 0x02;                                   /* green on black */
    clear_screen();
    puts_at(2, 10, "Hello from a program loaded at run time!");
    puts_at(4, 10, "RV32I single-cycle core on the PYNQ-Z2 FPGA");
    puts_at(7, 10, "Frames :");
    puts_at(8, 10, "Buttons:");
    puts_at(10, 10, "Edit this file, run ./run.sh again.");

    for (;;) {
        wait_frame();
        put_dec(7, 19, FRAME, 10);
        u32 b = BTN;
        putc_at(8, 19, (char)('0' + ((b >> 3) & 1u)));
        putc_at(8, 20, (char)('0' + ((b >> 2) & 1u)));
        putc_at(8, 21, (char)('0' + ((b >> 1) & 1u)));
        LED = (FRAME >> 3) & 0xFu;
    }
}
