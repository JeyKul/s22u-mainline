#!/bin/bash
# Run CTS tests on the phone with extra env; reboot first if the GPU is hung. Prints results; Hang on a ring timeout.
# Usage: CTS_ENV='RADV_DEBUG=nofmask' tools/cts-one.sh test [test...]
TOP=$(cd "$(dirname "$0")/.." && pwd); SSH=(ssh -F "$TOP/tools/ssh_config" -o ConnectTimeout=5 b0s)
if ! timeout 8 "${SSH[@]}" true 2>/dev/null || timeout 8 "${SSH[@]}" 'dmesg | grep -q "ring gfx.*timeout"'; then
	timeout 10 "$TOP/tools/gpu-down.sh" --reboot >/dev/null 2>&1; sleep 15
	until u=$(timeout 8 "${SSH[@]}" 'cut -d. -f1 /proc/uptime' 2>/dev/null) && [ "$u" -lt 900 ]; do sleep 5; done; sleep 15
fi
printf '%s\n' "$@" | "${SSH[@]}" "cat > /tmp/one.txt; cd /root/cts; env ${CTS_ENV:-} timeout 60 ./deqp-vk --deqp-caselist-file=/tmp/one.txt --deqp-log-filename=/dev/null \
	--deqp-log-images=disable --deqp-log-shader-sources=disable 2>&1 | grep -A1 '^Test case' | grep -v '^--'; dmesg | grep -q 'ring gfx.*timeout' && echo GPU HANG"
