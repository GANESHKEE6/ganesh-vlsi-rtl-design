#!/usr/bin/env python3
"""Runs ON the PYNQ board (as root).  Loads the RISC-V SoC bitstream, then writes a compiled program into
the CPU's instruction memory and data RAM and starts it.   Usage:  python3 rv_run.py [text.bin [data.bin]]
Can also be imported in a Jupyter notebook:  from rv_run import RV; rv = RV(); rv.load("text.bin", "data.bin")
"""
import os, sys, time
from pynq import Overlay, MMIO

HERE = os.path.dirname(os.path.abspath(__file__))
BIT = os.path.join(HERE, "rv_soc.bit")          # rv_soc.hwh must sit next to it
NOP = 0x00000013

def read_words(path, fill):
    data = open(path, "rb").read() if path and os.path.exists(path) else b""
    data += b"\0" * (-len(data) % 4)
    w = [int.from_bytes(data[i:i + 4], "little") for i in range(0, len(data), 4)]
    if len(w) > 1024:
        raise SystemExit("%s is larger than 4 KB" % path)
    return len(w), w + [fill] * (1024 - len(w))

class RV:
    def __init__(self, bit=BIT):
        self.ol = Overlay(bit)                   # downloads the bitstream and sets the PL clock
        d = self.ol.ip_dict
        self.data = MMIO(d["axi_gpio_data"]["phys_addr"], 0x1000)
        self.ctl = MMIO(d["axi_gpio_ctl"]["phys_addr"], 0x1000)
        self.tog, self.hold = 0, 0
        magic = self.ctl.read(0x08) >> 16
        if magic != 0xB1D5:
            raise RuntimeError("loader status magic is 0x%04X, expected 0xB1D5 - wrong bitstream?" % magic)
        self._ctl(0, 0)

    def _ctl(self, target, addr):
        self.ctl.write(0x00, (self.tog << 31) | (target << 30) | (self.hold << 29) | addr)

    def _write(self, target, addr, word):
        self.data.write(0x00, word)
        self.tog ^= 1
        self._ctl(target, addr)
        t0 = time.time()
        while (self.ctl.read(0x08) & 1) != self.tog:     # wait for acknowledge
            if time.time() - t0 > 1.0:
                raise RuntimeError("loader did not acknowledge (is the CPU clock running?)")

    def load(self, text_bin, data_bin=None):
        n_text, text = read_words(text_bin, NOP)
        n_data, data = read_words(data_bin, 0)
        self.hold = 1; self._ctl(0, 0)            # stop the CPU
        time.sleep(0.01)
        for i, w in enumerate(text): self._write(0, i, w)
        for i, w in enumerate(data): self._write(1, i, w)
        self.hold = 0; self._ctl(0, 0)            # start it from address 0
        return n_text, n_data

    def stop(self):
        self.hold = 1; self._ctl(0, 0)

if __name__ == "__main__":
    text = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "text.bin")
    data = sys.argv[2] if len(sys.argv) > 2 else os.path.join(HERE, "data.bin")
    rv = RV()
    n_text, n_data = rv.load(text, data)
    print("loaded %d instructions and %d data words - program is running" % (n_text, n_data))
