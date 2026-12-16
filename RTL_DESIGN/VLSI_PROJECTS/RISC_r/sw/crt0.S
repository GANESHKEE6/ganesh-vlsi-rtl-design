        .section .text.start
        .globl _start
_start:
        li    sp, 0x9000          # top of the 4 KB data RAM (0x8000 + 0x1000)
        call  main
1:      j     1b
