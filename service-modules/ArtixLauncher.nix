{ config, pkgs, lib, ... }:

# Packages the local Artix Games Launcher AppImage (The BattleOn Engine, v5.6.1) the same
# way Bonxie.nix does - as a proper wrapped NixOS package instead of running it ad hoc
# through `appimage-run`/`steam-run`.
#
# NOT YET REBUILT/TESTED - this is a first-pass draft modeled on Bonxie.nix's proven
# structure. Two things are confirmed from manually running it via `appimage-run` first:
#   1. It needs libwebkit2gtk-4.1 (it's a WebKitGTK/Tauri-style app, not Electron) - the
#      bare "Could not start dynamically linked executable" / later
#      "cannot open shared object file: libwebkit2gtk-4.1.so.0" errors confirmed this.
#   2. GDK_BACKEND=x11 is required - without it the process runs fine (no crash, "Running"
#      in its own log) but the window never actually appears in niri. This was the real
#      fix, not a launch failure.
# The rest of extraPkgs below is a best-effort WebKitGTK/Tauri dependency set based on
# common nixpkgs packaging patterns - expect to need to add more `extraPkgs` entries if
# `nixos-rebuild switch` produces a working build but the app then complains about a
# missing .so at runtime. Iterate the same way Bonxie.nix's own comments show it was built.

let
  pname = "artix-launcher";
  version = "5.6.1";

  # Local file, not fetched from a URL - this AppImage isn't hosted anywhere stable that
  # we know of, so there's no fetchurl + sha256 to pin like Bonxie.nix does. This makes
  # the module machine-specific (assumes the file stays at this exact path on this
  # machine) rather than portable/reproducible - acceptable for a personal single-machine
  # config, but worth knowing if this ever needs to move to another machine.
  src = /home/keio/Games/AQW/ArtixGamesLauncher.AppImage;

  appimageContents = pkgs.appimageTools.extractType2 { inherit pname version src; };

  artix-launcher-unwrapped = pkgs.appimageTools.wrapType2 {
    inherit pname version src;
    extraPkgs = pkgs: with pkgs; [
      # WebKitGTK (Tauri-style webview) - confirmed required, see note above.
      webkitgtk_4_1
      libsoup_3
      glib-networking

      # Standard GTK3 app stack
      gtk3
      cairo
      pango
      gdk-pixbuf
      atk
      glib
      dbus
      at-spi2-core
      libsecret

      # X11 (GDK_BACKEND=x11 is set below, routed through xwayland-satellite on niri)
      libx11
      libice
      libsm
      libxext
      libxrender
      libxtst
      libxi
      libxcursor
      libxrandr
      libxcb
      libGL

      # Misc runtime bits Tauri/WebKitGTK apps commonly need
      openssl
      curl
      zlib
      stdenv.cc.cc.lib # libstdc++
    ];
  };
in
{
  config = {
    environment.systemPackages = [
      (pkgs.symlinkJoin {
        name = pname;
        paths = [ artix-launcher-unwrapped ];
        buildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          # The confirmed fix: native Wayland rendering silently fails to present the
          # window on niri (process runs, no crash, window just never shows). Forcing
          # X11 via xwayland-satellite is what actually makes the window appear.
          wrapProgram $out/bin/${pname} \
            --set GDK_BACKEND x11

          desktopFile=$(find ${appimageContents} -maxdepth 1 -name "*.desktop" | head -n1)
          if [ -n "$desktopFile" ]; then
            install -m 444 -D "$desktopFile" $out/share/applications/${pname}.desktop
            substituteInPlace $out/share/applications/${pname}.desktop \
              --replace-warn "Exec=artix-games-launcher" "Exec=$out/bin/${pname}"
          fi

          iconFile=$(find ${appimageContents} -maxdepth 1 \( -name "*.png" -o -name "*.svg" \) | head -n1)
          if [ -n "$iconFile" ]; then
            install -m 444 -D "$iconFile" $out/share/icons/hicolor/256x256/apps/"$(basename "$iconFile")"
          fi
        '';
      })
    ];
  };
}
