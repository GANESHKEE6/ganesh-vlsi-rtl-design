/* Default demo (baked into the bitstream; shown after power-up/reload).
 * Only base RV32I is available: no multiply/divide, so no * / % on variables.
 * Avoid modifying initialised globals (RAM is not re-initialised by BTN0 reset).
 */
#include "rv.h"

static u32 is_prime(u32 n)
{
    if (n < 2) return 0;
    for (u32 d = 2; d < n; d++) {
        u32 t = n;
        while (t >= d) t -= d;          /* t = n mod d */
        if (t == 0) return 0;
    }
    return 1;
}

static const u32 schemes[6] = { 0x0F, 0x02, 0x38, 0x06, 0x03, 0x07 };
/* white/blue, green/black, black/white, yellow/black, cyan/black, white/black */

static void draw_static(void)
{
    clear_screen();
    fill_row(0, '=');
    puts_at(1, 26, "RV32I SINGLE-CYCLE COMPUTER");
    puts_at(2, 17, "PYNQ-Z2  |  25 MHz  |  640x480 text over HDMI");
    fill_row(3, '=');

    puts_at(5, 2, "Fibonacci numbers (additions only):");
    u32 a = 0, b = 1, row = 6, col = 2, k = 0;
    for (u32 i = 0; i < 24; i++) {
        put_dec(row, col, a, 6);
        u32 t = a + b; a = b; b = t;
        col += 12; k++;
        if (k == 6) { k = 0; col = 2; row++; }
    }

    puts_at(11, 2, "Prime numbers below 100:");
    row = 12; col = 2; k = 0;
    for (u32 n = 2; n < 100; n++) {
        if (is_prime(n)) {
            put_dec(row, col, n, 3);
            col += 5; k++;
            if (k == 13) { k = 0; col = 2; row++; }
        }
    }

    u32 sum = 0;
    for (u32 n = 1; n <= 100; n++) sum += n;
    puts_at(15, 2, "Sum of 1..100 =");
    put_dec(15, 18, sum, 5);

    fill_row(17, '-');
    puts_at(18, 2, "Live values (updated every frame):");
    puts_at(20, 2, "Frames  :");
    puts_at(21, 2, "Cycles  : 0x");
    puts_at(22, 2, "Buttons : BTN3 BTN2 BTN1  =");
    fill_row(27, '-');
    puts_at(28, 2, "BTN1: change colours    BTN2: redraw screen    BTN0: reset CPU");
}

int main(void)
{
    u32 scheme = 0, prev = 0, last;

    COLOR = schemes[0];
    draw_static();

    last = FRAME;
    for (;;) {
        while (FRAME == last) { }        /* wait for the next video frame */
        last = FRAME;

        u32 b = BTN;
        u32 pressed = b & ~prev;
        prev = b;

        if (pressed & 2u) {              /* BTN1: next colour scheme */
            scheme++;
            if (scheme == 6) scheme = 0;
            COLOR = schemes[scheme];
        }
        if (pressed & 4u) draw_static(); /* BTN2: redraw */

        put_dec(20, 12, last, 10);
        put_hex(21, 14, CYCLES);
        putc_at(22, 30, (char)('0' + ((b >> 3) & 1u)));
        putc_at(22, 31, (char)('0' + ((b >> 2) & 1u)));
        putc_at(22, 32, (char)('0' + ((b >> 1) & 1u)));
        LED = (last >> 4) & 0xFu;        /* heartbeat */
    }
}
