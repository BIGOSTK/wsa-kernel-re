#!/bin/bash
# Download the Android common kernel files that port-ack.py copies into the
# WSL kernel tree. android.googlesource.com serves base64 under ?format=TEXT.
#
# Usage: fetch_ack_files.sh <output-dir> <ack-branch>
set -euo pipefail

out_dir=${1:?output dir}
ack_branch=${2:?ACK branch, e.g. android15-6.6}
base="https://android.googlesource.com/kernel/common/+/refs/heads/${ack_branch}"

mkdir -p "$out_dir"

# local flattened name = repository path (flattening matches port-ack.py COPIES)
files=(
    "drivers_staging_android_ashmem.c=drivers/staging/android/ashmem.c"
    "drivers_staging_android_ashmem.h=drivers/staging/android/ashmem.h"
    "drivers_staging_android_uapi_ashmem.h=drivers/staging/android/uapi/ashmem.h"
    "drivers_staging_android_Kconfig=drivers/staging/android/Kconfig"
    "drivers_staging_android_Makefile=drivers/staging/android/Makefile"
    "net_netfilter_xt_quota2.c=net/netfilter/xt_quota2.c"
    "include_linux_netfilter_xt_quota2.h=include/linux/netfilter/xt_quota2.h"
    "drivers_misc_uid_sys_stats.c=drivers/misc/uid_sys_stats.c"
    "net_netfilter_xt_IDLETIMER.c=net/netfilter/xt_IDLETIMER.c"
)

for entry in "${files[@]}"; do
    local_name=${entry%%=*}
    remote_path=${entry#*=}
    target="$out_dir/$local_name"
    curl -fsSL --retry 3 "$base/$remote_path?format=TEXT" | base64 -d > "$target"
    size=$(wc -c < "$target")
    # small files are normal here (the staging Makefile is ~121 bytes); reject
    # empty downloads and HTML error pages instead of using a size floor
    first=$(head -c 1 "$target" || true)
    if [ "$size" -lt 20 ] || [ "$first" = "<" ]; then
        echo "bad download ($size bytes, first='$first'): $remote_path" >&2
        exit 1
    fi
    echo "$local_name <- $remote_path ($size bytes)"
done
