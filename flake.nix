{
  description = "NvLowLatencyVk proxy DLL that loads OptiScaler and forwards Reflex Vulkan calls";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };
        mingw = pkgs.pkgsCross.mingwW64;
      in
      {
        packages.default = mingw.stdenv.mkDerivation {
          pname = "optiscaler-nvlowlatencyvk-proxy";
          version = "1.0.0";

          src = ./.;

          dontConfigure = true;

          buildPhase = ''
            runHook preBuild
            $CC -shared -O2 -Wall -Wextra \
              -o NvLowLatencyVk.dll \
              src/proxy.c src/NvLowLatencyVk.def \
              -Wl,--out-implib,libNvLowLatencyVk.a
            sh scripts/check-exports.sh NvLowLatencyVk.dll
            runHook postBuild
          '';

          installPhase = ''
            runHook preInstall
            install -Dm0644 NvLowLatencyVk.dll "$out/NvLowLatencyVk.dll"
            install -Dm0644 libNvLowLatencyVk.a "$out/lib/libNvLowLatencyVk.a"
            runHook postInstall
          '';

          meta = {
            description = "Proxy NvLowLatencyVk DLL that loads OptiScaler and forwards NVIDIA Reflex Vulkan calls";
            license = pkgs.lib.licenses.mit;
            platforms = pkgs.lib.platforms.windows;
          };
        };

        devShells.default = pkgs.mkShell {
          packages = [
            mingw.stdenv.cc
            pkgs.gnumake
            pkgs.wineWow64Packages.staging
          ];
        };
      }
    );
}
