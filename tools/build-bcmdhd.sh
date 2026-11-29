#!/bin/bash
# Build Samsung's bcmdhd (BCM4389, PCIe) from src/bcmdhd as an out-of-tree module of src/linux
# (build dir of mkboot-direct.sh). Usage: tools/build-bcmdhd.sh [make args]
set -euo pipefail
cd "$(dirname "$0")/.."
make -s -C src/linux ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- O="$PWD/src/build-direct" M="$PWD/src/bcmdhd" \
	CONFIG_BCM4389=m CONFIG_BCMDHD_PCIE=y CONFIG_BCMDHD=m CONFIG_SOC_S5E9925=y CONFIG_B0S=y \
	CONFIG_BCMDHD_FW_PATH='"/lib/firmware/brcm/bcmdhd_sta.bin"' \
	CONFIG_BCMDHD_NVRAM_PATH='"/lib/firmware/brcm/nvram.txt"' -j"$(nproc)" "$@" modules
