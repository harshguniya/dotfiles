{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  autoAddDriverRunpath,
  makeWrapper,
  symlinkJoin,
  vulkan-loader,
  openblas,
  alsa-lib,
  alsa-plugins,
  pipewire,
  libva,
  libxkbcommon,
  wayland,
  fontconfig,
  libx11,
  libxcb,
  libxcursor,
  libxrandr,
  libxi,
  openssl,
  curl,
  wl-clipboard,
  wtype,
  ffmpeg-headless,
  hexSrc,
}:
let
  runtimeLibs = [
    stdenv.cc.cc.lib
    vulkan-loader
    openblas
    alsa-lib
    wayland
    libxkbcommon
    fontconfig
    libxcb
    libx11
    libxcursor
    libxi
    pipewire
    libva
  ];
  alsaPluginDir = symlinkJoin {
    name = "hex-alsa-plugins";
    paths = [
      "${pipewire}/lib/alsa-lib"
      "${alsa-plugins}/lib/alsa-lib"
    ];
  };
  runtimePackages = [
    curl
    wl-clipboard
    wtype
    ffmpeg-headless
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "hex";
  version = "3.9.1";

  # Official Linux x86_64 release, avoiding a long local Rust build.
  src = fetchurl {
    url = "https://github.com/anomalyco/hex/releases/download/v${finalAttrs.version}/hex-${finalAttrs.version}-linux-x64";
    hash = "sha256-yVSv36nMWW/lbEuM1PfEinJUT/YsRTwauFZpotiliJ4=";
  };

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  nativeBuildInputs = [
    autoPatchelfHook
    autoAddDriverRunpath
    makeWrapper
  ];

  buildInputs = [
    openssl
    libxkbcommon
    vulkan-loader
    alsa-lib
  ]
  ++ runtimeLibs;

  installPhase = ''
    runHook preInstall

    install -Dm755 "$src" "$out/bin/hex"

    install -Dm644 ${hexSrc}/packaging/anomaly.hex.desktop "$out/share/applications/anomaly.hex.desktop"
    substituteInPlace "$out/share/applications/anomaly.hex.desktop" \
      --replace-fail '@HEX_BIN@' "$out/bin/hex"

    mkdir -p "$out/share/icons"
    cp -R ${hexSrc}/packaging/linux/icons/hicolor "$out/share/icons/hicolor"

    install -Dm644 ${hexSrc}/THIRD_PARTY_NOTICES.md "$out/share/licenses/hex/THIRD_PARTY_NOTICES.md"

    runHook postInstall
  '';

  postFixup = ''
    wrapProgram "$out/bin/hex" \
      --prefix PATH : ${lib.makeBinPath runtimePackages} \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath runtimeLibs} \
      --set ALSA_PLUGIN_DIR ${alsaPluginDir}
  '';

  meta = {
    description = "Local-first voice dictation (Linux beta)";
    homepage = "https://anoma.ly/hex/";
    license = lib.licenses.mit;
    mainProgram = "hex";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
  };
})
