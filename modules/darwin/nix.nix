{
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Same policy as nixos/config/garbage-collection.nix; launchd takes a
  # calendar interval where systemd takes `dates`.
  nix.gc = {
    automatic = true;
    interval = {
      Weekday = 0;
      Hour = 3;
      Minute = 0;
    };
    options = "--delete-older-than 7d";
  };
}
