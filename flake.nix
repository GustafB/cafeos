{
  description = "cafebabe os";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager.url = "github:nix-community/home-manager/master";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    hyprland.url = "github:hyprwm/Hyprland";
    nixos-wsl.url = "github:nix-community/NixOS-WSL/main";
    nixos-wsl.inputs.nixpkgs.follows = "nixpkgs";
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    stylix.url = "github:danth/stylix";
    stylix.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      nix-darwin,
      ...
    }@inputs:

    let
      username = "cafebabe";

      # home-manager wiring shared by NixOS and nix-darwin hosts.
      mkHome =
        { host, vars }:
        {
          home-manager.extraSpecialArgs = {
            inherit
              inputs
              username
              host
              vars
              ;
          };
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.backupFileExtension = "backup";
          home-manager.users.${username} = import ./hosts/${host}/home.nix;
        };

      # Build a NixOS system for a host directory under ./hosts.
      # Each host carries its own variables.nix (see `vars`), which drives
      # feature toggles such as `vars.gui` so the same module tree can target
      # a full desktop or a headless WSL install.
      mkHost =
        {
          host,
          system ? "x86_64-linux",
        }:
        let
          vars = import ./hosts/${host}/variables.nix;
        in
        nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit
              inputs
              system
              username
              host
              vars
              ;
          };
          modules = [
            # Set the platform centrally so headless hosts (e.g. WSL) that have
            # no generated hardware.nix still know their system. A plain
            # definition here overrides the `lib.mkDefault` that a generated
            # hardware.nix uses, so bare-metal hosts keep working too.
            { nixpkgs.hostPlatform = system; }
            ./hosts/${host}/configuration.nix
            inputs.stylix.nixosModules.stylix
            home-manager.nixosModules.home-manager
            (mkHome { inherit host vars; })
          ];
        };

      # Build a nix-darwin system. Shares home/modules with the NixOS hosts;
      # the system layer comes from modules/darwin instead of modules/nixos.
      mkDarwin =
        {
          host,
          system ? "aarch64-darwin",
        }:
        let
          vars = import ./hosts/${host}/variables.nix;
        in
        nix-darwin.lib.darwinSystem {
          specialArgs = {
            inherit
              inputs
              system
              username
              host
              vars
              ;
          };
          modules = [
            { nixpkgs.hostPlatform = system; }
            ./hosts/${host}/configuration.nix
            home-manager.darwinModules.home-manager
            (mkHome { inherit host vars; })
          ];
        };
    in

    {
      devShells."x86_64-linux".default =
        nixpkgs.legacyPackages."x86_64-linux".mkShell {
          packages = with nixpkgs.legacyPackages."x86_64-linux"; [
          ];
        };

      nixosConfigurations = {
        desktop = mkHost { host = "desktop"; };
        laptop = mkHost { host = "laptop"; };
        wsl = mkHost { host = "wsl"; };
      };

      darwinConfigurations = {
        macbook = mkDarwin { host = "macbook"; };
      };
    };
}
