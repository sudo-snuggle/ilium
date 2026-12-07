
{
  description = "NixOS Fleet Configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };


    mango = {
      url = "github:mangowm/mango";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      mango,
      ...
    }@inputs:
    {
      nixosConfigurations = {


        # =============== ACHILLES ===============
        
        achilles = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };

          modules = [
            ./hosts/achilles
            home-manager.nixosModules.home-manager
            mango.nixosModules.mango

            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "backup";
                extraSpecialArgs = { inherit inputs; };

                users.yasiru = import ./hosts/achilles/home.nix;

                sharedModules = [
                  mango.hmModules.mango
                ];
              };
            }
          ];
        };

        # =============== PATROCLUS ===============
        
        patroclus = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };

          modules = [
            ./hosts/patroclus
            home-manager.nixosModules.home-manager

            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "backup";
                extraSpecialArgs = { inherit inputs; };
                users.yasiru = import ./hosts/patroclus/home.nix;
              };
            }
          ];
        };

        # =============== DIOMEDES ===============
        
        diomedes = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };

          modules = [
            ./hosts/diomedes
            home-manager.nixosModules.home-manager

            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "backup";
                extraSpecialArgs = { inherit inputs; };
                users.yasiru = import ./hosts/diomedes/home.nix;
              };
            }
          ];
        };

      };
    };
}
