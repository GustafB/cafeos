{ pkgs, lib, ... }:
{
  home.packages = with pkgs; [
    vim
    wget
    ripgrep
    curl
    killall
    jq
    zip
    unzip
    unrar
    tree
    gnumake
    nmap
    ffmpeg

    # certificates
    certigo
    mkcert
    nssTools # mkcert needs certutil for the browser trust stores
  ]
  # On macOS these would shadow the BSD tools in /usr/bin (`sed -i ''` and
  # friends); the darwin module installs coreutils with a g prefix instead.
  ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    coreutils
    gnused
  ];
}
