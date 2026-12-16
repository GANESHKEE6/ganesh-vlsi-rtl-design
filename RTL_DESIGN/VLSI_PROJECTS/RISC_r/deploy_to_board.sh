#!/bin/bash
# One-time (and after every new bitstream): copy the bitstream + loader to the board.
set -e
BOARD=${BOARD:-xilinx@192.168.2.99}
here=$(cd "$(dirname "$0")" && pwd)
ssh $BOARD "mkdir -p riscv"
scp "$here/out/rv_soc.bit" "$here/out/rv_soc.hwh" "$here/board/rv_run.py" "$here/board/rv_run.sh" $BOARD:riscv/
echo "deployed to $BOARD:~/riscv"
