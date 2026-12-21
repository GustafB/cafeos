{
  # macOS-only home-manager modules, layered over the shared ones.
  imports = [
    ./zsh.nix
    ./git.nix
    ./tmux
    ./desktop
  ];
}
