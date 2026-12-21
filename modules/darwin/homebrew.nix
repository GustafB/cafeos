{
  # Homebrew covers what nix can't do well on macOS: GUI apps (which need a
  # stable path in /Applications for Accessibility grants) and a few formulae
  # that aren't in nixpkgs. Everything else comes from home/modules.
  homebrew = {
    enable = true;

    # This list is the whole truth: anything else in brew is removed on rebuild.
    onActivation.cleanup = "uninstall";

    taps = [
      {
        name = "felixkratz/formulae";
        trusted = true;
      }
      {
        name = "nikitabobko/tap";
        trusted = true;
      }
      {
        name = "depot/tap";
        trusted = true;
      }
    ];

    brews = [
      "bcrypt"
      # tmux plugins need bash 4+, and tmux started from ghostty has no nix on PATH
      "bash"
      # the hf cli's venv (~/.hf-cli) is built on it
      "python@3.14"
      # ghostty's tmux tabs look for it under /opt/homebrew
      "tmux"
      {
        name = "felixkratz/formulae/borders";
        trusted = true;
        start_service = true;
      }
      {
        name = "felixkratz/formulae/sketchybar";
        trusted = true;
        start_service = true;
      }
      {
        name = "depot/tap/depot";
        trusted = true;
      }
    ];

    # Raycast and Karabiner-Elements are also required by the desktop but
    # were installed by hand at older versions; brew can only take them over
    # by reinstalling (`brew install --cask --force`), so they stay manual.
    casks = [
      "1password-cli"
      "dockdoor"
      "font-jetbrains-mono-nerd-font"
      "font-sketchybar-app-font"
      "ghostty"
      "libreoffice"
      "localsend"
      {
        name = "nikitabobko/tap/aerospace";
        trusted = true;
      }
    ];
  };
}
