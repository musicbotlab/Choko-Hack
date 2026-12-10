#!/bin/sh
# Run as root on the CHA after booting the patched SD test image.
set -eu

case "${1:-}" in
    ''|--reboot) ;;
    *) echo 'Usage: sh test-sd-fel.sh [--reboot]' >&2; exit 2;;
esac
script_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
. "$script_dir/boot-media.sh"

if ! tr '\000' '\n' </proc/device-tree/compatible | grep -qx allwinner,sun8i-h3; then
    echo 'Expected an Allwinner H3 CHA.' >&2
    exit 1
fi
if ! cha_boot_matches_root || [ "$cha_media" != SD ]; then
    echo 'Linux and /boot must both be mounted from the test SD card.' >&2
    exit 1
fi
boot_hash=$(dd if="$cha_disk_device" bs=512 skip=16 count=2032 2>/dev/null | sha256sum)
if [ "${boot_hash%% *}" != bdb443ed594c3ea3d8ded4612704c0cbd860b65304d1173cf77aee687d64a296 ]; then
    echo 'The SD card does not contain the expected patched bootloader.' >&2
    exit 1
fi
printf 'Verified patched SD image on %s.\n' "$cha_disk_device"
[ "${1:-}" = --reboot ] || exit 0

busybox=/.choko/busybox
address=0x01f00104
magic=0xb0010fe1
reboot_command=$(command -v reboot)
[ -x "$busybox" ] && [ -n "$reboot_command" ] || exit 1
value=$("$busybox" devmem "$address" 32)
if [ "$value" != 0x00000000 ]; then
    echo 'The FEL reboot flag is already in use.' >&2
    exit 1
fi
if "$busybox" devmem "$address" 32 "$magic"; then
    value=$("$busybox" devmem "$address" 32) || value=
    case "$value" in
        0xB0010FE1|"$magic")
            echo 'Rebooting into FEL Mode.'
            if sync && "$reboot_command"; then exit 0; fi
            ;;
    esac
fi
"$busybox" devmem "$address" 32 0 || exit 1
echo 'The FEL restart could not be requested.' >&2
exit 1
