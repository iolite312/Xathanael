{
  description = "NixOS from Scratch";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    waterfox = {
      url = "github:iolite312/nix-waterfox";
    };

    spicetify-nix.url = "github:Gerg-L/spicetify-nix";

    dms = {
      url = "github:duxlabs-dev/dux-shell/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dms-plugin-registry = {
      url = "github:duxlabs-dev/dux-plugin-registry";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dux-greeter = {
      url = "github:duxlabs-dev/dux-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    grub2-themes = {
      url = "github:vinceliuice/grub2-themes";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    impurity.url = "github:outfoxxed/impurity.nix";
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      impurity,
      grub2-themes,
      ...
    }@inputs:
    let
      inherit (self) outputs;
    in
    {
      nixosConfigurations = {
        maniac = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs outputs; };
          system = "x86_64-linux";
          modules = [
            impurity.nixosModules.impurity
            grub2-themes.nixosModules.default
            { impurity.configRoot = self; }

            ./configuration.nix
            home-manager.nixosModules.home-manager
            (
              { impurity, ... }:
              {
                home-manager = {
                  extraSpecialArgs = { inherit inputs impurity; };
                  useGlobalPkgs = true;
                  useUserPackages = true;
                  users.iolite = import ./home.nix;
                  backupFileExtension = "backup";
                };
              }
            )
          ];
        };

        # Switch to this output to create real (impure) symlinks
        maniac-impure = self.nixosConfigurations.maniac.extendModules {
          modules = [ { impurity.enable = true; } ];
        };
      };
    };
}
