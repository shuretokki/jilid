{
  stdenvNoCC,
  fetchurl,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "tytanic";
  version = "0.4.1";
  src = fetchurl {
    url = "https://github.com/typst-community/tytanic/releases/download/v${finalAttrs.version}/tytanic-x86_64-unknown-linux-musl.tar.xz";
    hash = "sha256-zyYiBrLIn010aQtcgl1f/OH2M+spAJSLUMwAbczr4yw=";
  };
  sourceRoot = "tytanic-x86_64-unknown-linux-musl";
  installPhase = "install -Dm755 tt $out/bin/tt";
  meta = {
    mainProgram = "tt";
    platforms = [ "x86_64-linux" ];
  };
})
