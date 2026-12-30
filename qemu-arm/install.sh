#!/bin/sh
# In 32-bit ARM images, installs register-qemu-arm and what it needs. Some of
# Github's arm64 runners can't run 32-bit code, so jobs first run
# register-qemu-arm. What runs before it has to be arm64: busybox, as that
# step's shell and as the `tail` that Github Actions starts the container with.
set -eu

# We can't check with `uname -m`, because we're usually on an arm64 host.
if [ "$(readelf -h /proc/self/exe | grep -o 'Machine:.* ARM')" ]; then
    . /qemu-arm/qemu-version.sh
    curl -fsSL -o /usr/local/bin/qemu-arm "https://github.com/reaperhulk/qemu/releases/download/${QEMU_ARM_VERSION}/qemu-arm-aarch64"
    echo "${QEMU_ARM_SHA256}  /usr/local/bin/qemu-arm" | sha256sum -c
    chmod +x /usr/local/bin/qemu-arm
    cp /busybox/bin/busybox /usr/local/bin/busybox-static
    ln -s busybox-static /usr/local/bin/tail
    cp /qemu-arm/register-qemu-arm /usr/local/bin/
fi
