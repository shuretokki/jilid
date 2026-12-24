{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
  };

  outputs = inputs @ { flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      perSystem = { pkgs, lib, system, ... }:
        let
          specscoreAssets = {
            x86_64-linux = { platform = "linux_amd64"; hash = "dd5d1c90d33dd6f43bd5e0f113b35b2732df73ae65f8fe01ef9cf2a4ecfa4e51"; };
            aarch64-linux = { platform = "linux_arm64"; hash = "aa53e24083edaf37ad5c44f9fb020cb2634172a60082992a692887c0ed03f165"; };
            x86_64-darwin = { platform = "darwin_amd64"; hash = "f614e678ac1ffe3598d4c5c8b0092d61f8773919863031e9953a75c587204aad"; };
            aarch64-darwin = { platform = "darwin_arm64"; hash = "5a84125d088523ea26abd14c13244306354e46804e760c4f2b7874e7f0644d9d"; };
          };
          specscoreAsset = specscoreAssets.${system};
          specscore = pkgs.stdenvNoCC.mkDerivation (finalAttrs: {
            pname = "specscore";
            version = "0.59.5";
            src = pkgs.fetchurl {
              url = "https://github.com/specscore/specscore-cli/releases/download/v${finalAttrs.version}/specscore_${finalAttrs.version}_${specscoreAsset.platform}.tar.gz";
              sha256 = specscoreAsset.hash;
            };
            sourceRoot = ".";
            installPhase = ''
              runHook preInstall
              install -Dm755 specscore "$out/bin/specscore"
              runHook postInstall
            '';
          });
          tytanic = pkgs.stdenvNoCC.mkDerivation rec {
            pname = "tytanic";
            version = "0.4.1";
            src = pkgs.fetchurl {
              url = "https://github.com/typst-community/tytanic/releases/download/v${version}/tytanic-x86_64-unknown-linux-musl.tar.xz";
              hash = "sha256-zyYiBrLIn010aQtcgl1f/OH2M+spAJSLUMwAbczr4yw=";
            };
            sourceRoot = "tytanic-x86_64-unknown-linux-musl";
            installPhase = "install -Dm755 tt $out/bin/tt";
          };
        in
        {
          devShells.default = pkgs.mkShell {
            packages = with pkgs; [
              bash
              just
              typst
              typstyle
              tinymist
              shellcheck
              typos
              lychee
              git-cliff
              gh
              specscore
            ] ++ lib.optional (system == "x86_64-linux") tytanic;
          };
        };
    };
}
