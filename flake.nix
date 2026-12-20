{
  description = "NixOS Flake Configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dms = {
      url = "github:AvengeMedia/DankMaterialShell/stable";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    let
      mkHost =
        hostName: extraModules:
        nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };

          modules = [
            ./myrmidons/${hostName}
            home-manager.nixosModules.home-manager

            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "backup";
                extraSpecialArgs = { inherit inputs; };
                users.yasiru = import ./myrmidons/${hostName}/home.nix;
              };
            }
          ]
          ++ extraModules;
        };
    in
    {
      nixosConfigurations = {
        # =============== ACHILLES ===============
        achilles = mkHost "achilles" [ ];

        # =============== PATROCLUS ===============
        patroclus = mkHost "patroclus" [ ];

        # =============== PHOENIX ===============
        phoenix = mkHost "phoenix" [ ];
      };
    };
}