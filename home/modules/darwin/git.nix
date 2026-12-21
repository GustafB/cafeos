{ lib, ... }:
{
  # 1Password has to live in /Applications (installed outside nix) and ships
  # op-ssh-sign in its bundle.
  programs.git.settings."gpg \"ssh\"".program =
    lib.mkForce "/Applications/1Password.app/Contents/MacOS/op-ssh-sign";
}
