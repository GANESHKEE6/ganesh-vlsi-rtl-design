/* fibonacci.c - prints one Fibonacci number per half second until it overflows */
#include "rv.h"

int main(void)
{
    COLOR = 0x06;                                   /* yellow on black */
    clear_screen();
    puts_at(0, 2, "Fibonacci sequence (adds only)");

    u32 a = 0, b = 1, row = 2;
    for (u32 i = 0; i < 40; i++) {
        puts_at(row, 2, "F(");
        put_dec(row, 4, i, 2);
        puts_at(row, 6, ") =");
        put_dec(row, 10, a, 10);
        u32 t = a + b; a = b; b = t;
        row++;
        if (row == 28) { row = 2; }
        for (u32 k = 0; k < 30; k++) wait_frame();  /* ~0.5 s */
        LED = i & 0xF;
    }
    puts_at(29, 2, "done (32-bit overflow after F(47))");
    for (;;) { }
}
