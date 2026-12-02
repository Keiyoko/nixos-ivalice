{ config, pkgs, lib, ... }:

let
  pname = "bonxie";
  version = "2.1.5-b8"; # retr0gr4d3/Bonxie release tag "b8"

  src = pkgs.fetchurl {
    url = "https://github.com/retr0gr4d3/Bonxie/releases/download/b8/Bonxie-linux-x64.AppImage";
    sha256 = "0fb623av988dhxpgjhqq23bm7814yyvsjmnzddmqr7325vww76qc";
  };

  appimageContents = pkgs.appimageTools.extractType2 { inherit pname version src; };

  bonxie-unwrapped = pkgs.appimageTools.wrapType2 {
    inherit pname version src;
    extraPkgs = pkgs: with pkgs; [
      # .NET/Avalonia needs these even though it's "self-contained"
      icu
      openssl
      krb5
      zlib
      curl
      stdenv.cc.cc.lib # libstdc++

      # Skia rendering (text/fonts)
      fontconfig
      freetype

      # X11 + GL (game window embed is X11-reparented, see Skua.WaylandHost notes upstream)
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

      # Native folder/file picker (Avalonia StorageProvider) + tray/menu export -
      # without these the portal call hangs instead of erroring, which is what
      # made the Manager's folder-icon button freeze instead of failing cleanly.
      gtk3
      dbus
      at-spi2-core
      libsecret
    ];
  };
in
{
  config = {
    environment.systemPackages = [
      (pkgs.symlinkJoin {
        name = pname;
        paths = [ bonxie-unwrapped ];
        buildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          # Matches the working ~/.local/bin/bonxie launcher's fix for the
          # "Couldn't find a valid ICU package" crash - bundling `icu` above
          # should make this unnecessary, but keep it as a safety net since
          # it's zero-cost and confirmed to work.
          wrapProgram $out/bin/${pname} \
            --set DOTNET_SYSTEM_GLOBALIZATION_INVARIANT 1

          desktopFile=$(find ${appimageContents} -maxdepth 1 -name "*.desktop" | head -n1)
          if [ -n "$desktopFile" ]; then
            install -m 444 -D "$desktopFile" $out/share/applications/${pname}.desktop
            substituteInPlace $out/share/applications/${pname}.desktop \
              --replace-warn "Exec=Bonxie.Manager" "Exec=$out/bin/${pname}"
          fi

          # Installed under its original name ("Bonxie.png") since the .desktop file's
          # Icon= line references it by that name and icon lookups are case-sensitive.
          iconFile=$(find ${appimageContents} -maxdepth 1 \( -name "*.png" -o -name "*.svg" \) | head -n1)
          if [ -n "$iconFile" ]; then
            install -m 444 -D "$iconFile" $out/share/icons/hicolor/256x256/apps/"$(basename "$iconFile")"
          fi
        '';
      })
    ];

    # Fixes the Manager's folder-icon freeze: Avalonia's native folder picker goes
    # through the XDG desktop portal over DBus. Launching the AppImage through plain
    # `appimage-run` never had a portal backend registered, so that DBus call just
    # hung forever instead of erroring (same root cause as the DBusMenu
    # "ServiceUnknown" warnings seen in the Manager logs). A real NixOS install can
    # register one properly.
    xdg.portal = {
      enable = true;
      extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    };
  };
}
