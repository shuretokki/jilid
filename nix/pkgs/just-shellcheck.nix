{
  lib,
  stdenvNoCC,
  fetchurl,
  makeWrapper,
  shellcheck,
}:

let
  version = "0.1.0";
  sources = {
    x86_64-linux = {
      target = "x86_64-unknown-linux-musl";
      sha256 = "f1290a168b3a7e021f0f4d6189bd50830f25de4a355c4285ad26af8d36e26e40";
    };
    aarch64-linux = {
      target = "aarch64-unknown-linux-musl";
      sha256 = "b3c2fc37c2ccae6d81d0e499c4717d53c8f56969e050a7d8f92928a6ff80f54d";
    };
    x86_64-darwin = {
      target = "x86_64-apple-darwin";
      sha256 = "6a2f3c7cbf5eae54a1f529bd2b355e04feda4b9afdb64481aed18ce811654257";
    };
    aarch64-darwin = {
      target = "aarch64-apple-darwin";
      sha256 = "e587067f662c111128944e7eff44bf3c6303cb8c86b72277672bcf72c671f4c4";
    };
  };
  source = sources.${stdenvNoCC.hostPlatform.system};
in
stdenvNoCC.mkDerivation {
  pname = "just-shellcheck";
  inherit version;

  src = fetchurl {
    url = "https://github.com/gregoryraymond/just-shellcheck/releases/download/v${version}/just-shellcheck-${source.target}.tar.gz";
    inherit (source) sha256;
  };
  sourceRoot = ".";

  nativeBuildInputs = [ makeWrapper ];
  installPhase = ''
    runHook preInstall
    install -Dm755 just-shellcheck -t $out/bin
    wrapProgram $out/bin/just-shellcheck \
      --prefix PATH : ${lib.makeBinPath [ shellcheck ]}
    runHook postInstall
  '';

  meta = {
    license = with lib.licenses; [
      asl20
      mit
    ];
    mainProgram = "just-shellcheck";
    platforms = lib.attrNames sources;
  };
}
