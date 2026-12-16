#!/bin/bash
# Icarus Verilog simulations. Run from anywhere:  ./sim/run_sim.sh
set -e
cd "$(dirname "$0")"
(cd ../sw && make clean >/dev/null && make >/dev/null)                       # default demo into the bitstream
(cd ../sw && make prog SRC=examples/hello.c OUT=../build/hello >/dev/null)   # program to load at run time
python3 bin2hex.py ../build/hello/text.bin imem.hex 00000013
python3 bin2hex.py ../build/hello/data.bin dmem.hex 00000000
echo "== TMDS encoder test =="
iverilog -g2012 -o tmds.vvp tmds_tb.v ../rtl/tmds_encoder.v && vvp tmds.vvp | grep -v finish
echo "== Run-time loading: default demo runs, then hello.c is loaded; one frame is dumped (~2-3 min) =="
iverilog -g2012 -DSIM_NO_MMCM -DDUMP_AFTER=3 -o loader.vvp loader_tb.v ../rtl/*.v
vvp loader.vvp | grep -v finish
python3 -c "from PIL import Image; Image.open('frame.ppm').save('frame.png'); print('wrote sim/frame.png - hello.c should be on screen, not the demo')" || \
  echo "(install python3-pil to convert frame.ppm to PNG)"
