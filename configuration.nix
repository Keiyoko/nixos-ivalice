{ config, pkgs, inputs, username, ... }:
{
  # System Version
  system.stateVersion = "26.05";

  ################ Imports #################
  imports = [

    # System Modules
    ./system-modules/hardware-configuration.nix
    ./system-modules/desktop.nix
    ./system-modules/dms-greeter.nix
    ./system-modules/steam.nix
    ./system-modules/hardware.nix
    ./system-modules/lact.nix

    # Core Modules
    ./system-modules/core/boot.nix
    ./system-modules/core/locale.nix
    ./system-modules/core/users.nix
    ./system-modules/core/nix-settings.nix
    ./system-modules/core/aliases.nix
    ./system-modules/core/root-nvim.nix

    ./system-modules/packages.nix
    ./system-modules/networking.nix

    # Service Modules
    ./service-modules/syncthing.nix
    ./service-modules/orca-slicer.nix
    ./service-modules/freecad.nix
    ./service-modules/caligula.nix
    ./service-modules/qbittorrent.nix
    ./service-modules/claude-code.nix
    ./service-modules/monochrome.nix
    ./service-modules/easyeffects.nix
    ./service-modules/Bonxie.nix
  ];

  ############### Modules ################
  modules.desktop.enable = true;
  modules.dms-greeter.enable = true;
  modules.steam.enable = true;
  modules.hardware.enable = true;

  ############### Extra Settings #############
  environment.sessionVariables.AMD_DEBUG = "nodcc";
}
