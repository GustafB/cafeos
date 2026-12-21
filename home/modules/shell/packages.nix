{ pkgs, ... }:
{
  home.packages = with pkgs; [
    coreutils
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
    gnused
    nmap
    ffmpeg

    # certificates
    certigo
    mkcert
    nssTools # mkcert needs certutil for the browser trust stores
  ];
}
