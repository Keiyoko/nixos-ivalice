{ inputs, ... }:

{
  imports = [ inputs.nixcord.homeModules.nixcord ];

  programs.nixcord = {
    enable = true;
    discord.electron.enable = true;
    discord.electron.clientMod = "equicord";
    vesktop.enable = false;

    config.plugins = {
      fakeNitro.enable = true;
      noNitroUpsell.enable = true;
      betterFolders.enable = true;
      volumeBooster.enable = true;
    };
  };
}

