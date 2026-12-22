#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C

csv() { printf '"%s"' "${1//\"/\"\"}"; }

os=$(. /etc/os-release && echo "$PRETTY_NAME")
cpu=$(lscpu | awk -F': *' '/^Model name/ {print $2; exit}')
cpus=$(nproc)
ram_gb=$(awk '/^MemTotal/ {printf "%.1f", $2 / 1048576}' /proc/meminfo)
disk_gb=$(lsblk -bdno SIZE,TYPE | awk '$2 == "disk" {sum += $1} END {printf "%.1f", sum / 1073741824}')
now=$(date '+%Y-%m-%d %H:%M')

printf '%s,%s,%s,%s,%s,%s,%s\n' \
    "$(csv "$(hostname)")" "$(csv "$os")" "$(csv "$cpu")" "$(csv "$cpus")" \
    "$(csv "$ram_gb")" "$(csv "$disk_gb")" "$(csv "$now")"
