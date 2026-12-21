{
  host,
  vars,
  lib,
  ...
}:
{
  # uv tools and GOBIN (dev/go.nix)
  home.sessionPath = [ "$HOME/.local/bin" ];

  home.sessionVariables.LESS = "-CQaix4";

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    autocd = true;

    history = {
      size = 1000000;
      save = 1000000;
      extended = true;
      expireDuplicatesFirst = true;
      ignoreDups = true;
      ignoreAllDups = true;
      findNoDups = true;
      saveNoDups = true;
      ignoreSpace = true;
      share = true;
    };

    shellAliases = {
      # editors
      v = "nvim";
      vi = "nvim";
      vim = "nvim";
      sv = "sudo nvim";

      # listing (eza)
      ls = "eza --icons --group-directories-first";
      ll = "eza --icons --group-directories-first -l --git";
      la = "eza --icons --group-directories-first -la";
      lal = "eza --icons --group-directories-first -la";
      cat = "bat --plain";

      # safer file ops
      rm = "rm -iv";
      cp = "cp -iv";
      mv = "mv -iv";

      # screen / dirs
      c = "clear";
      cl = "clear; ll";
      cla = "clear; la";
      d = "dirs -v";

      # navigation
      ".." = "cd ..";
      "..2" = "cd ../..";
      "..3" = "cd ../../..";
      "..4" = "cd ../../../..";
      "..5" = "cd ../../../../..";
      "..6" = "cd ../../../../../..";
      "..7" = "cd ../../../../../../..";

      # grep -> ripgrep (interactive only; aliases don't affect scripts)
      grep = "rg --color=auto";
      egrep = "rg -E --color=auto";
      fgrep = "rg -F --color=auto";

      # git
      g = "git";
      ga = "git add";
      gall = "git add --all";
      gu = "git add -u";
      gb = "git branch";
      gc = "git commit -m";
      gco = "git checkout";
      gsw = "git switch";
      gd = "git diff";
      gdw = "git diff --word-diff=color";
      gds = "git diff --word-diff=color --staged";
      gs = "git status";
      gp = "git push origin $(git rev-parse --abbrev-ref HEAD)";
      glog = "git log --oneline";
      grv = "git remote -v";
      gog = "git log --abbrev-commit --name-status --color --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset'";
      gml = "git log --stat --color --decorate --all --oneline";
      ggr = ''git log --graph --full-history --all --pretty=format:"%h%x09%d%x20%s"'';

      # misc
      untar = "tar -xvf";
      act = "source ./.venv/bin/activate";
      cdir = ''find . \( -name "*.o" -or -name "*.so" \) -exec rm {} \;'';
      win = "explorer.exe ."; # open current dir in Windows Explorer

      # nix
      rb = ''sudo nixos-rebuild switch --flake "$HOME/cafeos#${host}"'';
      nx = "nix-shell --run zsh";
    }
    // lib.optionalAttrs (vars.wsl or false) {
      # WSL: route interactive ssh (and ssh-add) through Windows OpenSSH so
      # they use the 1Password agent, exactly like git's core.sshCommand.
      # Aliases only affect interactive shells, so scripts keep native Linux
      # ssh. Note: ssh.exe reads Windows-side ~/.ssh/{config,known_hosts}.
      ssh = "ssh.exe";
      "ssh-add" = "ssh-add.exe";
    };

    initContent = ''
      bindkey -e

      setopt BANG_HIST HIST_REDUCE_BLANKS HIST_VERIFY HIST_BEEP
      setopt PUSHD_IGNORE_DUPS PUSHD_MINUS EXTENDED_GLOB

      KEYTIMEOUT=1
      WORDCHARS='*?_-[]~=./&;!#$%^(){}<>'

      # completion quality & UI
      zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}' 'r:|[._-]=* r:|=*'
      zstyle ':completion:*' menu select
      zstyle ':completion:*' list-colors ''${(s.:.)LS_COLORS}
      # git: prefer branches, then remotes, then tags
      zstyle ':completion:*:*:git-(checkout|switch|merge|rebase|cherry-pick|reset):*' tag-order 'heads' 'remote-heads' 'tags'

      # skip commands that aren't found in PATH (keeps history clean)
      zshaddhistory() { whence ''${''${(z)1}[1]} >| /dev/null || return 1 }

      # machine-local / private extras (not managed by nix)
      [[ -f "$HOME/priv/saporo_env" ]] && source "$HOME/priv/saporo_env"
      [[ -f "$HOME/.zsh_local" ]] && source "$HOME/.zsh_local"

      # --- functions ---
      timezsh() {
        local shell=''${1-$SHELL}
        for i in $(seq 1 10); do /usr/bin/time -f "%e" "$shell" -i -c exit; done
      }

      # grep processes (avoid matching grep itself)
      pps() {
        ps aux | grep --color=auto -i "[''${1[1]}]''${1[2,-1]}"
      }

      # git diff fuzzy picker
      gfd() {
        local preview='git diff --color=always -- {-1}'
        git diff --name-only -z "$@" | tr -d '\n' | tr '\0' '\n' | fzf -m --ansi --preview "$preview"
      }

      # saporo docker helpers
      dsql() { docker exec "$(docker ps -q -f name=psql)" psql -U postgres main -c "$1"; }
      isql() { docker exec -it "$(docker ps -q -f name=psql)" psql -U postgres main; }
      mg() {
        local id=$(docker ps -q -f name=mg)
        if (( $# )); then
          # mgconsole silently ignores a statement without a trailing ; (extra ones are harmless)
          print -r -- "$*;" | docker exec -i "$id" mgconsole ''${MG_FORMAT:+--output-format=$MG_FORMAT}
        elif [[ ! -t 0 ]]; then
          docker exec -i "$id" mgconsole ''${MG_FORMAT:+--output-format=$MG_FORMAT}
        else
          docker exec -it "$id" mgconsole --term-colors=true
        fi
      }
    '';
  };
}
