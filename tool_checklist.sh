#!/bin/bash
TOOLS=(
  "arm-none-eabi-gcc --version"
  "arm-none-eabi-ld --version"
  "arm-none-eabi-as --version"
  "arm-none-eabi-objdump --version"
  "arm-none-eabi-readelf --version"
  "arm-none-eabi-nm --version"
  "arm-none-eabi-objcopy --version"
  "aarch64-linux-gnu-gcc --version"
  "aarch64-linux-gnu-objdump --version"
  "gdb-multiarch --version"
  "make --version"
  "qemu-system-arm --version"
  "qemu-system-aarch64 --version"
)
for CMD in "${TOOLS[@]}"; do
  TOOL=$(echo $CMD | awk '{print $1}')
  if command -v $TOOL &>/dev/null; then
    echo "[OK]   $TOOL"
  else
    echo "[MISS] $TOOL  <-- INSTALL THIS"
  fi
done