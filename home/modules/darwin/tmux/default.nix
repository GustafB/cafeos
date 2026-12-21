{ pkgs, ... }:
{
  # tmux itself comes from homebrew (ghostty's tmux tabs look for it there).
  # Only the file is linked: ~/.config/tmux/plugins is tpm's, cloned at runtime.
  xdg.configFile."tmux/tmux.conf".source = ./tmux.conf;

  home.packages = [
    (pkgs.writeScriptBin "tmux-sessionizer" (builtins.readFile ./tmux-sessionizer))
    (pkgs.writeScriptBin "tmux-windowizer" (builtins.readFile ./tmux-windowizer))
  ];
}
