{
  pkgs,
  host,
  ...
}:
let
  # `rb`: build as the normal user, show what would change, then switch.
  # Failing before sudo keeps a broken config from half-activating.
  rb = pkgs.writeShellApplication {
    name = "rb";
    runtimeInputs = with pkgs; [
      git
      nvd
    ];
    text = ''
      flake="$HOME/cafeos"
      host="${host}"

      if [ "$(uname)" = Darwin ]; then
        attr="darwinConfigurations.$host.system"
        rebuild=darwin-rebuild
      else
        attr="nixosConfigurations.$host.config.system.build.toplevel"
        rebuild=nixos-rebuild
      fi

      # flakes only see files git knows about
      untracked="$(git -C "$flake" ls-files --others --exclude-standard)"
      if [ -n "$untracked" ]; then
        echo "untracked files, which the flake would ignore:" >&2
        echo "$untracked" >&2
        echo "git add them first" >&2
        exit 1
      fi

      tmp="$(mktemp -d)"
      trap 'rm -rf "$tmp"' EXIT

      nix build "$flake#$attr" -o "$tmp/result"
      if [ -e /run/current-system ]; then
        nvd diff /run/current-system "$tmp/result" || true
      fi

      sudo "$rebuild" switch --flake "$flake#$host" "$@"
    '';
  };
in
{
  home.packages = [ rb ];
}
