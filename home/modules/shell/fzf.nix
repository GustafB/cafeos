{
  programs.fzf = {
    enable = true;
    defaultOptions = [
      "--height 40%"
      "--reverse"
      "--border"
      "--inline-info"
    ];
    # atuin owns ctrl-r (see atuin.nix)
    historyWidget.command = "";
  };
}
