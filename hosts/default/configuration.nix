{
  pkgs,
  host,
  username,
  ...
}:

{
  imports = [
    ./hardware.nix
    ./users.nix

    ../../modules/nixos/config/il8.nix
    ../../modules/nixos/config/xdg.nix
    ../../modules/nixos/config/security.nix
    ../../modules/nixos/config/fonts.nix
    ../../modules/nixos/config/garbage-collection.nix
    ../../modules/nixos/config/virtualization.nix

    ../../modules/nixos/hardware/graphics.nix
    ../../modules/nixos/hardware/nvidia.nix
    ../../modules/nixos/hardware/bluetooth.nix

    ../../modules/nixos/programs

    ../../modules/nixos/services
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = host;

  networking.networkmanager.enable = true;

  time.timeZone = "Europe/Stockholm";

  # enable nvidia drivers
  drivers.nvidia.enable = true;

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    vim
    kitty
    git
    fastfetch
    brave
    lshw
    pkg-config
    libnotify
    lxqt.lxqt-policykit
  ];

  services = {
    libinput.enable = true;
  };

  system.stateVersion = "24.11";
}
