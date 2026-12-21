{
  # Shared nix-darwin module tree, the macOS counterpart to ../nixos.
  imports = [
    ./nix.nix
    ./homebrew.nix
    ./defaults.nix
  ];
}
