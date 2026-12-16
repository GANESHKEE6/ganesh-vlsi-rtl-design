/* ganesh_core.c - animated text on the RV32I computer:
 *   1. "ganesh rv32i core" is typed one letter at a time with a blinking cursor
 *   2. then it bounces left and right across the screen, changing colour at each wall
 */
#include "rv.h"

#define LEN   17                 /* length of the text */
#ifndef TYPE_FRAMES
#define TYPE_FRAMES 6            /* frames per typed letter (60 frames = 1 second) */
#endif
#ifndef MOVE_FRAMES
#define MOVE_FRAMES 2            /* frames per 1-column step while bouncing */
#endif

static void delay(u32 frames)
{
    while (frames) { wait_frame(); frames--; }
}

static void draw(u32 row, u32 x, const char *s, char blank)
{
    for (u32 i = 0; i < LEN; i++) putc_at(row, x + i, blank ? ' ' : s[i]);
}

static const u32 colors[6] = { 0x02, 0x03, 0x06, 0x05, 0x04, 0x07 };
/* green, cyan, yellow, magenta, red, white  (all on black) */

int main(void)
{
    static const char msg[] = "ganesh rv32i core";
    const u32 row = 14;
    u32 x = 31;                              /* centred: (80 - 17) / 2 */

    COLOR = colors[0];
    clear_screen();

    /* 1. typewriter effect */
    for (u32 i = 0; i < LEN; i++) {
        putc_at(row, x + i, msg[i]);
        putc_at(row, x + i + 1, '_');        /* cursor */
        LED = i & 0xF;
        delay(TYPE_FRAMES);
    }
    for (u32 k = 0; k < 6; k++) {            /* blink the cursor */
        putc_at(row, x + LEN, (k & 1) ? ' ' : '_');
        delay(15);
    }
    putc_at(row, x + LEN, ' ');
    puts_at(17, 24, "single-cycle RISC-V on PYNQ-Z2");
    delay(30);

    /* 2. bouncing text */
    u32 right = 1, c = 0;
    for (;;) {
        wait_frame();                        /* draw in the vertical blank: no tearing */
        draw(row, x, msg, 1);                /* erase */
        if (right) {
            if (x >= 80 - LEN) { right = 0; c++; if (c == 6) c = 0; COLOR = colors[c]; }
            else x++;
        } else {
            if (x == 0) { right = 1; c++; if (c == 6) c = 0; COLOR = colors[c]; }
            else x--;
        }
        draw(row, x, msg, 0);
        LED = x & 0xF;
        delay(MOVE_FRAMES - 1);
    }
}
