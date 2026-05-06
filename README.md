# OptiScaler NvLowLatencyVk Proxy

This builds a small Windows x86_64 proxy DLL for Enshrouded. It is intended
for users who already have a working OptiScaler install and want the game to
load it through the NVIDIA Reflex Vulkan DLL name.

The proxy is named `NvLowLatencyVk.dll`. When Enshrouded loads it, `DllMain`
loads `OptiScaler.dll` from the same directory. The original NVIDIA Reflex
Vulkan exports are PE-forwarded to `NvLowLatencyVk_original.dll`.

The loader call happens during process attach because this DLL's only job is
to be loaded by the game before normal Vulkan Reflex calls are resolved. Keep
`OptiScaler.dll` and its dependencies in the game directory so Windows does
not need to discover them through unrelated search paths.

## Build

```sh
nix build
```

The DLL is produced at:

```text
result/NvLowLatencyVk.dll
```

The build checks that the produced DLL forwards the expected Reflex Vulkan
exports to `NvLowLatencyVk_original.dll`.

Pull requests and pushes to `main` run the same build in GitHub Actions. Tags
matching `v*`, such as `v0.1.0`, publish a GitHub Release with the DLL, a zip
archive, and SHA-256 checksums.

To inspect the export table manually:

```sh
OBJDUMP=x86_64-w64-mingw32-objdump sh scripts/check-exports.sh result/NvLowLatencyVk.dll
```

## Manual Install For Enshrouded

From the Enshrouded game directory, first keep a copy of the original NVIDIA
Reflex Vulkan DLL:

```sh
mv NvLowLatencyVk.dll NvLowLatencyVk_original.dll
```

Then copy the proxy DLL built from this repository into the game directory as
`NvLowLatencyVk.dll`.

Keep `OptiScaler.dll` and the rest of the OptiScaler files in the same
directory as `enshrouded.exe`.

Expected game directory layout after install:

```text
enshrouded.exe
NvLowLatencyVk.dll
NvLowLatencyVk_original.dll
OptiScaler.dll
```

## Rollback

From the Enshrouded game directory:

```sh
rm NvLowLatencyVk.dll
mv NvLowLatencyVk_original.dll NvLowLatencyVk.dll
```

## Troubleshooting

If the game fails to start, roll back first and confirm it starts with the
original `NvLowLatencyVk.dll`. Then check that `OptiScaler.dll` is next to
`enshrouded.exe` and that the proxy DLL is the x86_64 Windows DLL produced by
`nix build`.

## License

MIT. See [LICENSE](LICENSE).
