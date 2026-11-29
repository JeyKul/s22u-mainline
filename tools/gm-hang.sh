#!/bin/bash
# GravityMark (Vulkan, Xwayland :1 on the ztOS session) until the GPU hangs: ibdump_comm capture,
# CP registers, live waves, RADV shader dump to ~/s22u-android/$1.{ibd,txt,shaders}.
# GM_ENV: extra env for GravityMark (e.g. RADV_DEBUG=...). --noreboot: GPU must be fresh.
set -u
TOP=$(cd "$(dirname "$0")/.." && pwd); SSH=(ssh -F "$TOP/tools/ssh_config" ${B0S_HOST:-b0s}); O=$HOME/s22u-android/${1:-gm}
if [ "${2:-}" != --noreboot ]; then "$TOP/tools/gpu-down.sh" --reboot >/dev/null 2>&1; sleep 10; fi
until u=$("${SSH[@]}" -o ConnectTimeout=4 'cut -d. -f1 /proc/uptime' 2>/dev/null) && [ "$u" -lt 600 ]; do sleep 5; done
scp -q -F "$TOP/tools/ssh_config" "$TOP/tools/waves.py" ${B0S_HOST:-b0s}:/root/
"${SSH[@]}" "U=\$(id -u zerone); until [ -S /run/user/\$U/wayland-0 ]; do sleep 2; done; sleep 5
D=\$(dirname \$(grep -l amdgpu /sys/kernel/debug/dri/[0-9]*/name | head -1)); sed -i \"s#dri/[0-9]*/#\${D#/sys/kernel/debug/}/#\" /root/waves.py
[ -n "${G3D_FIX:-}" ] && { echo 0 > /sys/module/exynos2200_g3d/parameters/gov_enable; }; echo -n GravityMark.arm > /sys/module/amdgpu/parameters/ibdump_comm; [ -n "${XCDUMPVA:-}" ] && echo -n ${XCDUMPVA:-} > /sys/module/amdgpu/parameters/xcdumpva; [ -n "${XCPATCH:-}" ] && echo -n ${XCPATCH:-} > /sys/module/amdgpu/parameters/xcpatch; [ -n "${XCSHCUT:-}" ] && echo -n ${XCSHCUT:-} > /sys/module/amdgpu/parameters/xcshcut
rm -rf /tmp/gmsh; mkdir -m777 /tmp/gmsh
sudo -u zerone env XDG_RUNTIME_DIR=/run/user/\$U WAYLAND_DISPLAY=wayland-0 setsid Xwayland :1 > /tmp/xw.log 2>&1 &
sleep 3
sudo -u zerone env DISPLAY=:1 XDG_RUNTIME_DIR=/run/user/\$U WAYLAND_DISPLAY=wayland-0 LD_LIBRARY_PATH=/home/zerone/GravityMark_1.89_linux_arm64/bin ${GM_ENV:-} \
  setsid sh -c 'cd /home/zerone/GravityMark_1.89_linux_arm64/bin && exec ./GravityMark.arm64 -temporal 1 -fullscreen 1 -screen 0 -fps 1 -info 1 -sensors 1 -benchmark 1 -vk -asteroids 2' > /tmp/gm.log 2>&1 &
for i in \$(seq 1 ${GM_WAIT:-30}); do dmesg | grep -q 'ring gfx.*timeout' && break; sleep 3; done
dmesg | grep -m1 'ring gfx.*timeout' || { echo NO HANG; tail -5 /tmp/gm.log; exit; }
cat \$D/xclipse_ibdump > /root/hang.ibd
for r in GRBM_STATUS:32784 GRBM_STATUS2:32776 CP_IB1_BASE_LO:197424 CP_IB1_BASE_HI:197428 CP_IB1_BUFSZ:197432 CP_IB1_CMD_BUFSZ:197496; do
  printf '%s %s\n' \${r%:*} \$(dd if=\$D/amdgpu_regs bs=4 skip=\$((\${r#*:}/4)) count=1 2>/dev/null | od -An -tx4); done
timeout 30 python3 /root/waves.py | head -20; tail -3 /tmp/gm.log" > "$O.txt" 2>&1
scp -q -F "$TOP/tools/ssh_config" ${B0S_HOST:-b0s}:/root/hang.ibd "$O.ibd" 2>/dev/null
cat "$O.txt"
