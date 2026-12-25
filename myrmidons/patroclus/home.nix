{ config, pkgs, ... }:

{

   imports = [

    ../../home/tv/pegasus.nix
    ../../home/tv/sway.nix

  ];


  home.username = "yasiru";
  home.homeDirectory = "/home/yasiru";
  home.stateVersion = "26.05";

  programs.home-manager.enable = true;
}
