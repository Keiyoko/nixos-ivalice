{ inputs, ... }:

{
  imports = [ inputs.nixcord.homeModules.nixcord ];

  programs.nixcord = {
    enable = true;
    discord.enable = true;
    discord.equicord.enable = true;
    vesktop.enable = false;

    config.plugins = {
      fakeNitro.enable = true;
    };
  };
}
