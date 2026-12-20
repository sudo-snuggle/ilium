{ config, pkgs, inputs, ... }:

{
  imports = [

    ../../home/desktop/niri.nix
  ];

  home.username = "yasiru";
  home.homeDirectory = "/home/yasiru";
  home.stateVersion = "26.05";


}
