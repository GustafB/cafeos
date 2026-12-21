{
  pkgs,
  lib,
  ...
}:
# The macOS desktop, counterpart to ../../desktop on Linux:
#   Hyprland -> AeroSpace, eww -> SketchyBar, hyprland borders -> JankyBorders,
#   kitty -> Ghostty, rofi -> Spotlight. The apps themselves come from homebrew
#   (modules/darwin/homebrew.nix); this module owns their config.
let
  brew = "/opt/homebrew/bin";
  state = "$HOME/.local/state/cafeos";
in
{
  xdg.configFile = {
    "aerospace" = {
      source = ./aerospace;
      onChange = "${brew}/aerospace reload-config || true";
    };
    "sketchybar" = {
      source = ./sketchybar;
      onChange = "${brew}/sketchybar --reload || true";
    };
    "borders" = {
      source = ./borders;
      onChange = "${brew}/brew services restart borders >/dev/null 2>&1 || true";
    };
    # Ghostty reloads with cmd-shift-comma
    "ghostty".source = ./ghostty;
  };

  # DockDoor's own window switcher takes over cmd-tab. Unlike the native
  # switcher it honours the filters, which is what keeps Finder out of the list.
  targets.darwin.defaults."com.ethanbills.DockDoor" = {
    # tab (48) + command
    UserKeybind = builtins.toJSON {
      keyCode = 48;
      modifierFlags = 1048840;
    };
    instantWindowSwitcher = true;
    appNameFilters = [ "com.apple.finder" ];
    windowTitleFilters = [ "Finder" ];
    enableCmdTabEnhancements = true;
    enableDockLocking = true;
  };

  # Both helpers are built with Apple's toolchain (Xcode command line tools)
  # outside the store, and only rebuilt when their sources change.
  home.activation = {
    # keyboard layout switcher for the bar's US/SE item
    kbswitch = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      src=${./kbswitch.swift}
      if [[ ! -x "$HOME/.local/bin/kbswitch" || "$(cat "${state}/kbswitch" 2>/dev/null)" != "$src" ]]; then
        run mkdir -p "$HOME/.local/bin" "${state}"
        if run /usr/bin/swiftc -O -o "$HOME/.local/bin/kbswitch" "$src"; then
          run sh -c "echo $src > '${state}/kbswitch'"
        else
          warnEcho "kbswitch failed to build; are the Xcode command line tools installed?"
        fi
      fi
    '';

    # cmd-click on a file link in Ghostty opens it in nvim
    openInNvim = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      src="${./set-nvim-handler.sh} ${./OpenInNvim.applescript}"
      if [[ ! -d "$HOME/Applications/OpenInNvim.app" || "$(cat "${state}/open-in-nvim" 2>/dev/null)" != "$src" ]]; then
        run mkdir -p "${state}"
        if PATH="${pkgs.duti}/bin:/usr/bin:/bin:$PATH" run $src >/dev/null; then
          run sh -c "echo '$src' > '${state}/open-in-nvim'"
        else
          warnEcho "OpenInNvim handler failed to register"
        fi
      fi
    '';
  };
}
