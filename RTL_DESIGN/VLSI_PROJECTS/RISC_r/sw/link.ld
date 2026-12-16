/* Harvard layout: instruction ROM is at 0x0 (pc), data RAM is a separate memory.
   Data addresses 0x8000.. map onto the 4 KB data RAM (hardware uses address bits [11:2]). */
OUTPUT_ARCH(riscv)
ENTRY(_start)
SECTIONS
{
  . = 0x00000000;
  .text   : { *(.text.start) *(.text*) }
  . = 0x00008000;
  .rodata : { *(.rodata*) *(.srodata*) }
  .data   : { *(.data*) *(.sdata*) }
  .bss    : { *(.bss*) *(.sbss*) *(COMMON) }
}
