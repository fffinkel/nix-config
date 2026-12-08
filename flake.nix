{
  description = "Personal macOS configuration (nix-darwin + home-manager)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    home-manager.url = "github:nix-community/home-manager/master";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    nix-homebrew.url = "github:zhaofengli/nix-homebrew";

    mac-app-util.url = "github:hraban/mac-app-util";
  };

  outputs =
    {
      nix-darwin,
      home-manager,
      nix-homebrew,
      mac-app-util,
      ...
    }:
    let
      username = "mattf";
    in
    {
      darwinConfigurations.mac = nix-darwin.lib.darwinSystem {
        specialArgs = { inherit username; };
        modules = [
          ./modules/system.nix
          ./modules/packages.nix
          ./modules/homebrew.nix

          nix-homebrew.darwinModules.nix-homebrew
          mac-app-util.darwinModules.default
          home-manager.darwinModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              sharedModules = [ mac-app-util.homeManagerModules.default ];
              users.${username} = import ./modules/home.nix;
            };
          }
        ];
      };
    };
}
