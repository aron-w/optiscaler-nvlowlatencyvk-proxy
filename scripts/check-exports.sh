#!/usr/bin/env sh
set -eu

if [ "$#" -ne 1 ]; then
    echo "usage: $0 path/to/NvLowLatencyVk.dll" >&2
    exit 2
fi

dll=$1
objdump=${OBJDUMP:-objdump}

actual=$("$objdump" -p "$dll" \
    | sed -n 's/.*Forwarder RVA -- //p' \
    | sort)

expected=$(cat <<'EOF' | sort
NvLowLatencyVk_original.NvLL_VK_DestroyLowLatencyDevice
NvLowLatencyVk_original.NvLL_VK_GetLatency
NvLowLatencyVk_original.NvLL_VK_GetSleepStatus
NvLowLatencyVk_original.NvLL_VK_InitLowLatencyDevice
NvLowLatencyVk_original.NvLL_VK_Initialize
NvLowLatencyVk_original.NvLL_VK_NotifyOutOfBandQueue
NvLowLatencyVk_original.NvLL_VK_SetLatencyMarker
NvLowLatencyVk_original.NvLL_VK_SetSleepMode
NvLowLatencyVk_original.NvLL_VK_Sleep
NvLowLatencyVk_original.NvLL_VK_Unload
EOF
)

if [ "$actual" != "$expected" ]; then
    echo "unexpected NvLowLatencyVk.dll forwarder exports" >&2
    echo >&2
    echo "expected:" >&2
    echo "$expected" >&2
    echo >&2
    echo "actual:" >&2
    echo "$actual" >&2
    exit 1
fi
