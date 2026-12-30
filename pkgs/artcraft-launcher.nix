{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  alsa-lib,
  fontconfig,
  freetype,
  libGL,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxkbcommon,
  libxrandr,
  openssl,
  vulkan-loader,
  wayland,
  zlib,
}:
let
  # The launcher dlopens its windowing and GPU libraries, so they need to be
  # present in LD_LIBRARY_PATH as well as in buildInputs.
  runtimeLibs = [
    alsa-lib
    fontconfig
    freetype
    libGL
    libx11
    libxcb
    libxcursor
    libxi
    libxkbcommon
    libxrandr
    openssl
    vulkan-loader
    wayland
    zlib
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "artcraft-launcher";
  version = "0.21.3";

  # Official prebuilt release; avoids building the Rust workspace locally.
  src = fetchurl {
    url = "https://github.com/storytold/craft-launcher/releases/download/v${finalAttrs.version}/artcraft-launcher-${finalAttrs.version}-linux-x86_64.tar.gz";
    hash = "sha256-26LcQ5uVQQUBgy2sEneiLxaUwzPYCpdSieV1C+Il3sk=";
  };

  sourceRoot = "artcraft-launcher-${finalAttrs.version}-linux-x86_64";

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [ stdenv.cc.cc.lib ] ++ runtimeLibs;

  runtimeDependencies = runtimeLibs;

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 bin/artcraft-launcher "$out/bin/artcraft-launcher"
    install -Dm755 bin/craft-ai-mcp "$out/bin/craft-ai-mcp"
    cp -r share "$out/share"
    substituteInPlace "$out/share/applications/ai.storyteller.artcraft-launcher.desktop" \
      --replace-fail 'Exec=artcraft-launcher' "Exec=$out/bin/artcraft-launcher"

    runHook postInstall
  '';

  postFixup = ''
    wrapProgram "$out/bin/artcraft-launcher" \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibs}" \
      --prefix XDG_DATA_DIRS : "$out/share"
  '';

  meta = {
    description = "ArtCraft Launcher: install, update and open the Craft App Suite";
    homepage = "https://getartcraft.com/apps";
    license = with lib.licenses; [
      mit
      asl20
    ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "artcraft-launcher";
  };
})
