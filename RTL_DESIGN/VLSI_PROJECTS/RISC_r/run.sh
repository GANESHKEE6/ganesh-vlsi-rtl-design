#!/bin/bash
# Compile a C program on this laptop, send it to the board, and run it on the RISC-V core.
#   ./run.sh sw/examples/hello.c
set -e
SRC=${1:?usage: ./run.sh program.c}
BOARD=${BOARD:-xilinx@192.168.2.99}
here=$(cd "$(dirname "$0")" && pwd)
OUT="$here/build/$(basename "${SRC%.c}")"
make -s -C "$here/sw" prog SRC="$(realpath "$SRC")" OUT="$OUT"
scp -q "$OUT/text.bin" "$OUT/data.bin" $BOARD:riscv/
ssh $BOARD "bash riscv/rv_run.sh"
