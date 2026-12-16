#!/usr/bin/env python3
# bin2hex.py in.bin out.hex fill  -> 1024 little-endian 32-bit words, one per line
import sys, os
b = open(sys.argv[1], "rb").read() if os.path.exists(sys.argv[1]) else b""
b += b"\0" * (-len(b) % 4)
w = [int.from_bytes(b[i:i+4], "little") for i in range(0, len(b), 4)]
w += [int(sys.argv[3], 16)] * (1024 - len(w))
open(sys.argv[2], "w").write("".join("%08x\n" % x for x in w))
