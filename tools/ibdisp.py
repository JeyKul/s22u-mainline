#!/usr/bin/env python3
# List the compute dispatches / draws of ibslots files with their shader state.
# Usage: tools/ibdisp.py slot.ibd...   (prints per IB: dw offset, op, COMPUTE_PGM, RSRC1/2, threads)
import struct, sys
for f in sys.argv[1:]:
    d = open(f, 'rb').read(); o = 0
    while o + 24 <= len(d):
        m, dep, n, lo, hi, r = struct.unpack_from('<6I', d, o)
        if m != 0x1bd0: break
        ib = struct.unpack_from('<%dI' % n, d, o + 24); o += 24 + n * 4
        if dep == 0x80: continue
        st = {}; i = 0
        while i < n:
            h = ib[i]
            if h >> 30 != 3: i += 1; continue
            op = (h >> 8) & 0xff; c = ((h >> 16) & 0x3fff) + 2
            if op == 0x76:
                for k in range(2, c): st[0x2c00 + (ib[i + 1] & 0xffff) + k - 2] = ib[i + k]
            if op in (0x15, 0x16):
                print('%s %x+%5x %s pgm %08x rsrc1 %08x rsrc2 %08x rsrc3 %08x thr %d,%d,%d lim %08x tmp %08x' % (f, hi << 32 | lo, i,
                      'DIRECT' if op == 0x15 else 'INDIR ', st.get(0x2e0c, 0), st.get(0x2e12, 0), st.get(0x2e13, 0), st.get(0x2e28, 0),
                      st.get(0x2e07, 0), st.get(0x2e08, 0), st.get(0x2e09, 0), st.get(0x2e15, 0), st.get(0x2e18, 0)))
            i += c
