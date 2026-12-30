{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  zstd,
  xz,
  sqlite,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "ncro";
  version = "2.5.0";

  # Official prebuilt binary, avoiding a local Rust build of the workspace.
  src = fetchurl {
    url = "https://github.com/manic-systems/ncro/releases/download/v${finalAttrs.version}/ncro-linux-amd64";
    hash = "sha256-ro3E7xhQuYzRf16ehWla6c4/v2BumAcbgRNM4p9MHHo=";
  };

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;

  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [
    zstd
    xz
    sqlite
    stdenv.cc.cc.lib
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 "$src" "$out/bin/ncro"
    runHook postInstall
  '';

  meta = {
    description = "Nix Cache Route Optimizer: local binary cache routing proxy";
    homepage = "https://github.com/manic-systems/ncro";
    license = lib.licenses.eupl12;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "ncro";
  };
})
