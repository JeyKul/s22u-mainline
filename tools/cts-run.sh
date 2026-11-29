#!/bin/bash
# Hang-tolerant VK-CTS run on the phone (deqp-vk in /root/cts, caselist.txt), output streamed to the PC.
# A GPU hang cannot be recovered (no reset) and some hangs freeze the whole SoC (the CL0 watchdog
# then reboots it): the running test is recorded as Hang (or Crash), the phone rebooted if needed,
# and the run continues with the next test. Results: $OUT/results.txt ("test result").
# Usage: tools/cts-run.sh [OUT]   (resumes from $OUT/pos)
set -u
TOP=$(cd "$(dirname "$0")/.." && pwd)
SSH=(ssh -F "$TOP/tools/ssh_config" -o ConnectTimeout=5 -o ServerAliveInterval=5 -o ServerAliveCountMax=4 b0s)
OUT=${1:-$HOME/s22u-android/cts}; mkdir -p "$OUT"; cd "$OUT"
TOTAL=$("${SSH[@]}" 'wc -l < /root/cts/caselist.txt')
pos=$(cat pos 2>/dev/null || echo 1)
up() { timeout 8 "${SSH[@]}" true 2>/dev/null; }
wait_up() { sleep 15; until u=$(timeout 8 "${SSH[@]}" 'cut -d. -f1 /proc/uptime' 2>/dev/null) && [ "$u" -lt 900 ]; do sleep 5; done; sleep 20; }
fresh() { up || { wait_up; return; }; timeout 8 "${SSH[@]}" 'dmesg | grep -q "ring gfx.*timeout"' && { "$TOP/tools/gpu-down.sh" --reboot >/dev/null 2>&1; wait_up; }; }
fresh
while [ "$pos" -le "$TOTAL" ]; do
	seg=$pos
	"${SSH[@]}" "cd /root/cts && tail -n +$pos caselist.txt > /tmp/cl && exec stdbuf -oL ./deqp-vk --deqp-caselist-file=/tmp/cl \
		--deqp-log-filename=/dev/null --deqp-log-images=disable --deqp-log-shader-sources=disable --deqp-watchdog=enable" \
		> raw.$seg.txt 2>&1 &
	sp=$!; state=done
	while kill -0 $sp 2>/dev/null; do
		sleep 10
		h=$(timeout 8 "${SSH[@]}" 'dmesg | grep -c "ring gfx.*timeout"' 2>/dev/null) || h=lost
		if [ "$h" = lost ]; then
			sleep 20; up || { state=lost; break; }
		elif [ "$h" != 0 ]; then state=hang; break; fi
	done
	kill $sp 2>/dev/null; wait $sp 2>/dev/null
	python3 - "$seg" raw.$seg.txt "$state" >> results.txt <<'P'
import sys
seg, f, state = int(sys.argv[1]), sys.argv[2], sys.argv[3]
cur = None
for l in open(f, errors='replace'):
    if l.startswith("Test case '"):
        if cur: print(cur, 'Crash')
        cur = l.split("'")[1]
    elif cur and l.startswith('  ') and '(' in l:
        print(cur, l.split()[0]); cur = None
if cur: print(cur, {'hang': 'Hang', 'lost': 'Freeze'}.get(state, 'Crash'))
P
	last=$(tail -1 results.txt | cut -d' ' -f1)
	n=$(grep -nxF "$last" "$OUT/caselist.txt" | head -1 | cut -d: -f1)
	pos=$(( ${n:-$pos} + 1 )); echo $pos > pos
	echo "$(date +%T) segment $seg -> $state, next $pos/$TOTAL ($(tail -1 results.txt))"
	fresh
done
echo finished; cut -d' ' -f2 results.txt | sort | uniq -c
