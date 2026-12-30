{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  wrapGAppsHook3,
  alsa-lib,
  atk,
  cairo,
  dbus,
  gdk-pixbuf,
  glib,
  glib-networking,
  gst_all_1,
  gtk3,
  harfbuzz,
  libGL,
  libsoup_3,
  pango,
  webkitgtk_4_1,
}:
let
  gstPlugins = [
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-ugly
    gst_all_1.gst-libav
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "artcraft";
  version = "0.41.1";

  # Official prebuilt release. ArtCraft Studio is a Tauri (WebKitGTK) app, so
  # package the release binary instead of rebuilding the Rust workspace.
  src = fetchurl {
    url = "https://github.com/storytold/artcraft/releases/download/artcraft-v${finalAttrs.version}/artcraft-${finalAttrs.version}-linux-x86_64.tar.gz";
    hash = "sha256-FJ+XSOozVTF3wCHhreR6GV+tJbiBEp1BeP5b2SKpTrQ=";
  };

  sourceRoot = "artcraft-${finalAttrs.version}-linux-x86_64";

  nativeBuildInputs = [
    autoPatchelfHook
    wrapGAppsHook3
  ];

  buildInputs = [
    alsa-lib
    atk
    cairo
    dbus
    gdk-pixbuf
    glib
    glib-networking
    gtk3
    harfbuzz
    libGL
    libsoup_3
    pango
    stdenv.cc.cc.lib
    webkitgtk_4_1
  ]
  ++ gstPlugins;

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 bin/artcraft "$out/bin/artcraft"
    cp -r share "$out/share"
    substituteInPlace "$out/share/applications/ai.artcraft.app.desktop" \
      --replace-fail 'Exec=artcraft' "Exec=$out/bin/artcraft"

    runHook postInstall
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --set-default WEBKIT_DISABLE_DMABUF_RENDERER 0
      --set-default WEBKIT_DISABLE_COMPOSITING_MODE 0
      --prefix GST_PLUGIN_SYSTEM_PATH_1_0 : "${
        lib.makeSearchPathOutput "lib" "lib/gstreamer-1.0" gstPlugins
      }"
    )
  '';

  meta = {
    description = "ArtCraft Studio: AI image and video creation workspace";
    homepage = "https://getartcraft.com/";
    license = with lib.licenses; [
      mit
      asl20
    ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "artcraft";
  };
})
