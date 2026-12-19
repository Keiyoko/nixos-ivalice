{ config, pkgs, lib, ... }:

let
  pname = "artix-launcher";
  version = "5.6.1";

  src = pkgs.fetchurl {
    url = "file:///home/keio/Games/AQW/ArtixGamesLauncher.AppImage";
    hash = "sha256-0jsXYx2YMufHjtdpTBhl5RgbxI1GhkiDcqSBN26kmEY=";
  };

  appimageContents = pkgs.appimageTools.extractType2 { inherit pname version src; };

  artix-launcher-unwrapped = pkgs.appimageTools.wrapType2 {
    inherit pname version src;
    extraPkgs = pkgs: with pkgs; [
      webkitgtk_4_1
      libsoup_3
      glib-networking

      gtk3
      cairo
      pango
      gdk-pixbuf
      atk
      glib
      dbus
      at-spi2-core
      libsecret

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

      openssl
      curl
      zlib
      stdenv.cc.cc.lib
    ];
  };
in
{
  config = {
    users.users.keio.homeMode = "0701";
    nix.settings.extra-sandbox-paths = [ "/home/keio/Games/AQW" ];

    environment.systemPackages = [
      (pkgs.symlinkJoin {
        name = pname;
        paths = [ artix-launcher-unwrapped ];
        buildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/${pname} \
            --set GDK_BACKEND x11 \
            --set WEBKIT_DISABLE_DMABUF_RENDERER 1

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
