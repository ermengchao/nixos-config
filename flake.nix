{
  description = "ermengChao's Nix configuration, for both NixOS and Darwin";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    catppuccin.url = "github:catppuccin/nix/release-26.05";

    opnix.url = "github:ermengchao/opnix";

    skillshare = {
      url = "github:runkids/skillshare";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, ... }@inputs:
    let
      lib = import ./lib;

      mkSystem = lib.mkSystem {
        inherit nixpkgs inputs;
        configRoot = ./.;
        overlays = [ inputs.skillshare.overlays.default ];
      };
    in
    {
      nixosConfigurations = nixpkgs.lib.mapAttrs mkSystem {
        minisforum = {
          system = "x86_64-linux";
          users = [ "chao" ];
        };

        ec2 = {
          system = "aarch64-linux";
          users = [ "chao" ];
        };

        r2s = {
          system = "aarch64-linux";
          users = [ "chao" ];
        };

        orb = {
          system = "aarch64-linux";
          users = [ "chao" ];
        };
      };
    };
}
