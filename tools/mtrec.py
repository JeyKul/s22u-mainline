#!/usr/bin/env python3
# Record /dev/input/event1 for N seconds, summarise multitouch frames.
import struct, sys, time, select, os, fcntl
EV_SYN, EV_KEY, EV_ABS = 0, 1, 3
ABS_MT_SLOT, ABS_MT_TOUCH_MAJOR, ABS_MT_POSITION_X, ABS_MT_POSITION_Y, ABS_MT_TRACKING_ID, ABS_MT_PRESSURE = 0x2f, 0x30, 0x35, 0x36, 0x39, 0x3a
dev = sys.argv[1] if len(sys.argv) > 1 else '/dev/input/event1'
dur = float(sys.argv[2]) if len(sys.argv) > 2 else 15
f = os.open(dev, os.O_RDONLY)
fmt = 'llHHi'; sz = struct.calcsize(fmt)
slot = 0; slots = {}; frames = 0; maxc = 0; events = []; prev = set(); log = []
t0 = time.time(); last_t = None; gaps = []
while time.time() - t0 < dur:
    r, _, _ = select.select([f], [], [], 0.5)
    if not r: continue
    data = os.read(f, sz * 64)
    for i in range(0, len(data), sz):
        s, us, typ, code, val = struct.unpack(fmt, data[i:i+sz])
        t = s + us / 1e6
        if typ == EV_ABS:
            if code == ABS_MT_SLOT: slot = val
            elif code == ABS_MT_TRACKING_ID:
                if val < 0: slots.pop(slot, None)
                else: slots[slot] = {'id': val}
            elif code in (ABS_MT_POSITION_X, ABS_MT_POSITION_Y) and slot in slots:
                slots[slot]['x' if code == ABS_MT_POSITION_X else 'y'] = val
        elif typ == EV_SYN and code == 0:
            frames += 1
            cur = set(slots)
            if last_t: gaps.append(t - last_t)
            last_t = t
            maxc = max(maxc, len(cur))
            if cur != prev:
                log.append('%7.3f %d touches: %s' % (t - t0, len(cur), ' '.join('s%d(id%d %s,%s)' % (k, v['id'], v.get('x'), v.get('y')) for k, v in sorted(slots.items()))))
            prev = cur
gaps.sort()
print('frames %d, max simultaneous %d, frame interval median %.1f ms max %.1f ms' % (frames, maxc, 1000 * gaps[len(gaps)//2] if gaps else 0, 1000 * gaps[-1] if gaps else 0))
print('\n'.join(log[:80]))
