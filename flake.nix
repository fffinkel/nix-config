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
    mac-app-util.inputs.nixpkgs.follows = "nixpkgs";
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
      # The user to configure is whoever runs the build. Reading the
      # environment needs --impure. Under sudo, USER is root and SUDO_USER is
      # the user who ran sudo.
      envUser =
        let
          sudoUser = builtins.getEnv "SUDO_USER";
        in
        if sudoUser != "" then sudoUser else builtins.getEnv "USER";

      username =
        if envUser == "" || envUser == "root" then
          throw "Cannot tell which user to configure. Add --impure, and run as yourself or through sudo, not in a root shell."
        else
          envUser;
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
