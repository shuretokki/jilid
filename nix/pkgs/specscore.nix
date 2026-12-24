{
  lib,
  stdenvNoCC,
  fetchurl,
}:

let
  version = "0.59.5";
  sources = {
    x86_64-linux = {
      target = "linux_amd64";
      sha256 = "dd5d1c90d33dd6f43bd5e0f113b35b2732df73ae65f8fe01ef9cf2a4ecfa4e51";
    };
    aarch64-linux = {
      target = "linux_arm64";
      sha256 = "aa53e24083edaf37ad5c44f9fb020cb2634172a60082992a692887c0ed03f165";
    };
    x86_64-darwin = {
      target = "darwin_amd64";
      sha256 = "f614e678ac1ffe3598d4c5c8b0092d61f8773919863031e9953a75c587204aad";
    };
    aarch64-darwin = {
      target = "darwin_arm64";
      sha256 = "5a84125d088523ea26abd14c13244306354e46804e760c4f2b7874e7f0644d9d";
    };
  };
  source = sources.${stdenvNoCC.hostPlatform.system};
in
stdenvNoCC.mkDerivation {
  pname = "specscore";
  inherit version;

  src = fetchurl {
    url = "https://github.com/specscore/specscore-cli/releases/download/v${version}/specscore_${version}_${source.target}.tar.gz";
    inherit (source) sha256;
  };
  sourceRoot = ".";

  installPhase = ''
    runHook preInstall
    install -Dm755 specscore -t $out/bin
    runHook postInstall
  '';

  meta = {
    mainProgram = "specscore";
    platforms = lib.attrNames sources;
  };
}
