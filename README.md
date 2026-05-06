# OptiScaler NvLowLatencyVk Proxy

This builds a small Windows x86_64 proxy DLL for Enshrouded.

The proxy is named `NvLowLatencyVk.dll`. When Enshrouded loads it, `DllMain`
loads `OptiScaler.dll` from the same directory. The original NVIDIA Reflex
Vulkan exports are PE-forwarded to `NvLowLatencyVk_original.dll`.

## Build

```sh
nix build
```

The DLL is produced at:

```text
result/NvLowLatencyVk.dll
```

## Manual Install For Enshrouded

From the Enshrouded game directory:

```sh
mv NvLowLatencyVk.dll NvLowLatencyVk_original.dll
cp result/NvLowLatencyVk.dll NvLowLatencyVk.dll
```

Keep `OptiScaler.dll` and the rest of the OptiScaler files in the same
directory as `enshrouded.exe`.

## Rollback

From the Enshrouded game directory:

```sh
rm NvLowLatencyVk.dll
mv NvLowLatencyVk_original.dll NvLowLatencyVk.dll
```
