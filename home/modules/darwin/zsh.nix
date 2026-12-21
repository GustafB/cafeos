{
  lib,
  host,
  ...
}:
{
  programs.zsh = {
    shellAliases = {
      rb = lib.mkForce ''sudo darwin-rebuild switch --flake "$HOME/cafeos#${host}"'';

      # Claude Code on the work account (separate login, shared memory/skills/settings)
      claude-work = ''CLAUDE_CONFIG_DIR="$HOME/.claude-work" claude'';
    };

    # mkAfter: the ctrl-g binding has to land after the shared `bindkey -e`
    initContent = lib.mkAfter ''
      # Appended rather than `brew shellenv` (which prepends) so nix packages win.
      if [[ -d /opt/homebrew ]]; then
        export HOMEBREW_PREFIX=/opt/homebrew
        path+=(/opt/homebrew/bin /opt/homebrew/sbin)
      fi
      # leftover scripts in the dotfiles clone, also behind nix
      [[ -d $HOME/bin ]] && path+=($HOME/bin)

      # A new tmux pane can still report its pre-tiling width at the first prompt, so
      # PROMPT_SP's line wraps and leaves a stray %; a fresh shell has no output to mark
      unsetopt PROMPT_SP
      _first_prompt_sp() { setopt PROMPT_SP; precmd_functions=(''${precmd_functions:#_first_prompt_sp}) }
      precmd_functions+=(_first_prompt_sp)

      # tmux sessionizer on ctrl-g (preserves the prompt buffer)
      tmux_sessionizer() {
        local selected
        selected=$(find ~/saporo ~/dotfiles ~/cafeos ~/code ~/tmp ~/notes -mindepth 1 -maxdepth 1 -type d 2>/dev/null | fzf)
        [[ -n $selected ]] && tmux-sessionizer "$selected"
      }
      tmux_sessionizer_widget() {
        local saved_buffer="$BUFFER" saved_cursor="$CURSOR"
        zle clear-screen
        tmux_sessionizer
        zle reset-prompt
        BUFFER="$saved_buffer"
        CURSOR="$saved_cursor"
      }
      zle -N tmux_sessionizer_widget

      bindkey '^G' tmux_sessionizer_widget
    '';
  };
}
