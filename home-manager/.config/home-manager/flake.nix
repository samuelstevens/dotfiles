{
  description = "Cross-platform CLI environment (macOS + Linux)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Custom Helix fork (keeps its own nixpkgs/rust-overlay pin so builds stay reliable)
    helix.url = "github:samuelstevens/helix";
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      helix,
      ...
    }@inputs:
    let
      mkHome =
        {
          system,
          username,
          homeDirectory,
        }:
        home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };
          extraSpecialArgs = { inherit inputs; };
          modules = [
            ./home.nix
            {
              home.username = username;
              home.homeDirectory = homeDirectory;
            }
          ];
        };
      mkMac =
        username:
        mkHome {
          system = "aarch64-darwin";
          inherit username;
          homeDirectory = "/Users/${username}";
        };

      amdcluster = mkHome {
        system = "x86_64-linux";
        username = "samuel.stevens@liquid.ai";
        homeDirectory = "/home/samuel.stevens@liquid.ai";
      };
    in
    {
      homeConfigurations = {
        "samuelstevens" = mkMac "samuelstevens";
        "samstevens" = mkMac "samstevens";
        "sam" = mkMac "sam";
        "samuel.stevens@liquid.ai" = amdcluster;
        mac = mkMac "samuelstevens";
        inherit amdcluster;
      };
    };
}
