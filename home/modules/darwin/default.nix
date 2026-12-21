{ pkgs, ... }:
{
  # macOS-only home-manager modules, layered over the shared ones.
  home.packages = with pkgs; [
    coreutils-prefixed # gls, gdate, ...; see shell/packages.nix
    duti
  ];

  imports = [
    ./zsh.nix
    ./git.nix
    ./tmux
    ./desktop
  ];
}
