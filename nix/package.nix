# Munin for Linux, from its published AppImage. Munin's source isn't
# public, so nothing of it is built here: the AppImage that runs on every
# other distribution is unpacked into the store and started in a sandbox
# laid out like an ordinary distribution (nixpkgs' appimageTools). In that
# sandbox the PC's own graphics drivers (/run/opengl-driver), D-Bus,
# Wayland and PipeWire are there.
#
# The release it is made from is in release.json, which each release of
# Munin for Linux writes.
{
  lib,
  appimageTools,
  fetchurl,
  stdenvNoCC,
  runtimeShell,
}:

let
  release = lib.importJSON ./release.json;
  pname = "munin-clips";
  inherit (release) version;

  src = fetchurl {
    url = "https://github.com/sverre200/Munin-linux/releases/download/linux-v${version}/${release.file}";
    inherit (release) hash;
  };

  # The AppImage unpacked: Munin's programs, its own libraries, its desktop
  # file and icons.
  contents = appimageTools.extract { inherit pname version src; };

  # The sandbox Munin runs in. libva is the PC's on every distribution
  # (Munin's FFmpeg uses it for VA-API); nixpkgs' libva finds the drivers in
  # /run/opengl-driver/lib/dri. Munin keeps running when whatever started it
  # ends, a terminal or a launcher: by default the sandbox ends with it.
  sandbox = appimageTools.wrapAppImage {
    pname = "${pname}-sandbox";
    inherit version;
    src = contents;
    extraPkgs = pkgs: [ pkgs.libva ];
    dieWithParent = false;
  };
in
stdenvNoCC.mkDerivation {
  inherit pname version;
  dontUnpack = true;

  # `munin` tells Munin it is an AppImage started as the path it was itself
  # started by ($APPIMAGE, which nixpkgs' wrapper leaves unset):
  # /run/current-system/sw/bin/munin or the like, a link that stays where it
  # is through an upgrade, never a path in the store. Munin then names that
  # path in the autostart file and in the save key's line in Settings, and
  # its own updater stays off, because that path isn't an AppImage file.
  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/share/applications $out/share/doc
    cat > $out/bin/munin <<'EOF'
    #!${runtimeShell}
    case "$0" in
      /*) self="$0" ;;
      *) self="$PWD/$0" ;;
    esac
    export APPIMAGE="$self"
    exec ${sandbox}/bin/${pname}-sandbox "$@"
    EOF
    chmod +x $out/bin/munin

    # The menu entry, which also keeps Munin from writing one of its own,
    # and Munin's icons (only Munin's: the AppImage's other icons are the
    # AppImage's own).
    cp ${contents}/usr/share/applications/io.github.sverre200.JondisClip.desktop $out/share/applications/
    for icon in ${contents}/usr/share/icons/hicolor/*/apps/io.github.sverre200.JondisClip.*; do
      size=$(basename "$(dirname "$(dirname "$icon")")")
      mkdir -p $out/share/icons/hicolor/$size/apps
      cp "$icon" $out/share/icons/hicolor/$size/apps/
    done
    ln -s ${contents}/usr/share/doc/munin-clips $out/share/doc/munin-clips

    runHook postInstall
  '';

  passthru = { inherit contents sandbox; };

  meta = {
    description = "Lightweight, always-on game clipping: save the last minutes with a key";
    homepage = "https://github.com/sverre200/Munin-linux";
    # Munin's own programs aren't free software; the libraries it carries
    # (FFmpeg, GStreamer, GTK, WebKitGTK) are under the LGPL and other free
    # licences, listed in share/doc/munin-clips.
    license = [
      lib.licenses.unfree
      lib.licenses.lgpl21Plus
    ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "munin";
  };
}
