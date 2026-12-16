#!/bin/bash
# runs on the board as the xilinx user: root + XRT + PYNQ environment, then load the program
cd /home/xilinx/riscv
echo xilinx | sudo -S -p '' bash -c '
  for f in /etc/profile.d/xrt_setup.sh /etc/profile.d/pynq_venv.sh; do [ -f "$f" ] && source "$f"; done
  cd /home/xilinx/riscv && python3 rv_run.py "$@"' _ "$@"
