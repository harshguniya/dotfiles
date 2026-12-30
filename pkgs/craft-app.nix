{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  addDriverRunpath,
  alsa-lib,
  dbus,
  fontconfig,
  freetype,
  libGL,
  libdrm,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxkbcommon,
  libxrandr,
  libxrender,
  libxfixes,
  libxext,
  libxdamage,
  libxcomposite,
  libxtst,
  openssl,
  vulkan-loader,
  wayland,
  zlib,
}:
let
  # Craft apps are native Rust/wgpu apps: they dlopen their windowing and GPU
  # libraries at runtime, so keep these in LD_LIBRARY_PATH as well as patching
  # the directly linked libraries with autoPatchelfHook.
  runtimeLibs = [
    stdenv.cc.cc.lib
    alsa-lib
    dbus
    fontconfig
    freetype
    libGL
    libdrm
    libx11
    libxcb
    libxcursor
    libxi
    libxkbcommon
    libxrandr
    libxrender
    libxfixes
    libxext
    libxdamage
    libxcomposite
    libxtst
    openssl
    vulkan-loader
    wayland
    zlib
  ];
in
{
  id,
  name,
  version,
  url,
  hash,
  description,
  homepage ? "https://getartcraft.com/apps/${id}",
  mainProgram ? id,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = id;
  inherit version description homepage;

  src = fetchurl {
    inherit url hash;
  };

  sourceRoot = "${id}-${version}-linux-x86_64";

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = runtimeLibs;
  runtimeDependencies = runtimeLibs;

  dontConfigure = true;
  dontBuild = true;
  dontCheck = true;

  installPhase = ''
    runHook preInstall

    install -d "$out/bin" "$out/share"
    cp -a bin/. "$out/bin/"
    if [ -d share ]; then
      cp -a share/. "$out/share/"
    fi

    if [ -d "$out/share/applications" ]; then
      while IFS= read -r -d "" desktop; do
        if grep -q "^Exec=${id}" "$desktop"; then
          substituteInPlace "$desktop" \
            --replace-fail "Exec=${id}" "Exec=$out/bin/${id}"
        fi
        if grep -q "^TryExec=${id}" "$desktop"; then
          substituteInPlace "$desktop" \
            --replace-fail "TryExec=${id}" "TryExec=$out/bin/${id}"
        fi
      done < <(find "$out/share/applications" -name '*.desktop' -print0)
    fi

    runHook postInstall
  '';

  postFixup = ''
    for program in "$out"/bin/*; do
      if [ -f "$program" ] && [ -x "$program" ]; then
        wrapProgram "$program" \
          --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibs}:${addDriverRunpath.driverLink}/lib" \
          --prefix XDG_DATA_DIRS : "$out/share"
      fi
    done
  '';

  meta = {
    inherit description homepage mainProgram;
    license = with lib.licenses; [
      mit
      asl20
    ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
  };
})
