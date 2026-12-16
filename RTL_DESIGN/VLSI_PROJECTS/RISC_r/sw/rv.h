/* Helpers for programs running on the RV32I single-cycle computer (RV32I only: no * / %). */
#ifndef RV_H
#define RV_H
typedef unsigned int u32;

#define IO(a)   (*(volatile u32 *)(a))
#define LED     IO(0x10000000)
#define BTN     IO(0x10000004)   /* bit0 = BTN0 ... bit3 = BTN3 */
#define CYCLES  IO(0x10000008)   /* free-running @ 25 MHz       */
#define COLOR   IO(0x1000000C)   /* {bg[2:0], fg[2:0]}, each {R,G,B} */
#define FRAME   IO(0x10000010)   /* frame counter, 60 per second */
#define VRAM    ((volatile unsigned char *)0x30000000)

static inline void putc_at(u32 row, u32 col, char c) { VRAM[(row << 7) + col] = (unsigned char)c; }

static inline void puts_at(u32 row, u32 col, const char *s)
{
    while (*s) { putc_at(row, col, *s); s++; col++; }
}

static inline void fill_row(u32 row, char c)
{
    for (u32 col = 0; col < 80; col++) putc_at(row, col, c);
}

static inline void clear_screen(void)
{
    for (u32 r = 0; r < 30; r++) fill_row(r, ' ');
}

static const u32 rv_p10[10] = { 1000000000u, 100000000u, 10000000u, 1000000u, 100000u,
                                10000u, 1000u, 100u, 10u, 1u };

/* fixed-width decimal (width 1..10) without division */
static inline void put_dec(u32 row, u32 col, u32 v, u32 width)
{
    for (u32 i = 10 - width; i < 10; i++) {
        u32 d = 0;
        while (v >= rv_p10[i]) { v -= rv_p10[i]; d++; }
        putc_at(row, col, (char)('0' + d));
        col++;
    }
}

static inline void put_hex(u32 row, u32 col, u32 v)
{
    for (u32 i = 0; i < 8; i++) {
        u32 n = (v >> (28 - 4 * i)) & 0xF;
        putc_at(row, col + i, (char)(n < 10 ? '0' + n : 'A' + n - 10));
    }
}

static inline void wait_frame(void)
{
    u32 f = FRAME;
    while (FRAME == f) { }
}
#endif
