{
  username,
  ...
}:

{
  imports = [
    ../../modules/darwin
  ];

  # networking.hostName is left unset on purpose: it would rename the Mac.
  # Rebuild with an explicit `--flake .#macbook` instead.

  # User-scoped options (homebrew, system.defaults) apply to this user.
  system.primaryUser = username;

  # home-manager reads the home directory from here on darwin.
  users.users.${username}.home = "/Users/${username}";

  # Makes /etc/zshrc load the nix environment.
  programs.zsh.enable = true;

  nixpkgs.config.allowUnfree = true;

  system.stateVersion = 6;
}
