{ inputs, ... }:

{
  imports = [ inputs.nixcord.homeModules.nixcord ];

  programs.nixcord = {
    enable = true;
    discord.enable = false;   # set true if you still want the official client installed alongside
    vesktop.enable = true;
  };
}
