{ config, pkgs, lib, ... }:

let
  dotfiles = "${config.home.homeDirectory}/.dotfiles";
  nvimConfig = "${config.home.homeDirectory}/Documents/My_Code/nvim-config";
in

{
  home.username = "yimingpeng";
  home.homeDirectory = "/Users/yimingpeng";
  home.stateVersion = "24.11";
  home.packages = with pkgs; [
    ripgrep   # fast search
    fd        # fast find
    fzf       # fuzzy finder
    jq        # json on the command line
    lazygit
    neovim
    nil        # Nix language server, used by nvim's nil_ls (Mason can't build it: no cargo)
    nixfmt     # Nix formatter, invoked by nil_ls
    statix     # Nix linter, invoked by nil_ls for diagnostics
    basedpyright          # Python language server (nvim lua/lsp.lua)
    ruff                  # Python linter/formatter, also an LSP (`ruff server`)
    bash-language-server  # shell LSP (nvim lua/lsp.lua)
    tree-sitter           # CLI that nvim-treesitter (main branch) needs to compile parsers
    # the font everything renders in
    nerd-fonts.hack
    nodejs_22
    codex       # OpenAI Codex CLI (the `codex` command; the Codex app is separate)
    uv          # python package manager; `uv tool install` puts tools in ~/.local/bin
    rclone      # CLI sync/upload to cloud storage (used for pCloud instead of the memory-hungry pCloud app)
    timg        # terminal image/video viewer
    rustup      # Rust toolchain manager; run `rustup default stable` once (adds rustc, cargo, clippy, rustfmt, rust-analyzer)
  ];
  fonts.fontconfig.enable = true;
  home.sessionVariables.EDITOR = "nvim";
  # Obsidian vault for nvim-config's obsidian.lua and task scripts.
  home.sessionVariables.VAULT = "${config.home.homeDirectory}/My Drive (yimingpengjojo@gmail.com)/My_Notes";
  # Claude Code's shell snapshot keeps zoxide's `cd` function but drops the
  # chpwd_functions hook array, so zoxide's doctor false-positives on every
  # `cd` there and the warning makes the Bash tool report exit code 1.
  home.sessionVariables._ZO_DOCTOR = "0";
  home.sessionVariables.NPM_CONFIG_PREFIX = "${config.home.homeDirectory}/.npm-global";
  home.sessionPath = [
    "${config.home.homeDirectory}/.npm-global/bin"
    "${config.home.homeDirectory}/.cargo/bin" # `cargo install` binaries
    # OrbStack CLI shims (docker, docker-buildx, docker-compose, kubectl).
    # Created by the orbstack Homebrew cask on first launch; symlinks live
    # here so the OrbStack-built tools shadow Docker Desktop's /usr/local/bin/docker.
    "${config.home.homeDirectory}/.orbstack/bin"
  ];

  # DIDA CLI (TickTick/Dida365's own documented CLI, binary `dida`) has no
  # nixpkgs/Homebrew package, only `npm install -g @suibiji/dida-cli`. Ships
  # frequent point releases, so an activation hook keeps it current instead
  # of hand-pinning an npmDepsHash. `--no-fund` and `--no-update-notifier`
  # silence the "N packages are looking for funding" and "new npm major
  # available" notices that npm otherwise prints on every rebuild.
  home.activation.installDidaCli = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    $DRY_RUN_CMD ${pkgs.nodejs_22}/bin/npm install -g --no-fund --no-update-notifier --prefix "$HOME/.npm-global" @suibiji/dida-cli \
      || echo "dida-cli install failed, continuing"
  '';

  # config the zsh
  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;      # ghost text from history
    syntaxHighlighting.enable = true;  # commands turn green when valid
    initContent = lib.mkMerge [
      ''
        bindkey '^f' autosuggest-accept
        # Also export here: hm-session-vars.sh is skipped when a stale parent
        # env already has __HM_SESS_VARS_SOURCED=1, so sessionVariables alone
        # can miss newly added vars until a full re-login.
        export _ZO_DOCTOR=0
        export VAULT=${lib.escapeShellArg config.home.sessionVariables.VAULT}
      ''
      # zoxide's enableZshIntegration doesn't control where its init line
      # lands in .zshrc - home-manager splices it in at a fixed position
      # regardless of declaration order below. It must run after starship
      # (or anything else hooking precmd/chpwd) or it warns on every `cd`,
      # so the eval is placed here under mkAfter instead.
      (lib.mkAfter ''
        eval "$(${pkgs.zoxide}/bin/zoxide init zsh --cmd cd)"
      '')
    ];
    shellAliases = {
      ".." = "cd ..";
      add = "git add .";
      push = "git push";
      pull = "git pull";
      m = "git switch main";
      cc = "claude --dangerously-skip-permissions";
      co = "codex --full-auto";
    };
  };
  
  # config the starship
  programs.starship = {
    enable = true;
  };

  programs.git = {
    enable = true;
    settings.user = {
      name = "Yiming Peng";
      email = "yimingpengjojo@gmail.com";
    };
  };

  programs.zoxide = {
    enable = true;
    # Replaces the default 'cd' command completely with zoxide
    options = [ "--cmd cd" ];

    # integration to different shells
    enableBashIntegration = true;
    # zsh integration is wired manually in programs.zsh.initContent above
    # (via mkAfter) so it inits after starship instead of wherever
    # home-manager would otherwise splice it in.
    enableZshIntegration = false;
    enableFishIntegration = true;
  };

  # configs for various tools
  home.file.".config/wezterm".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/wezterm";

  home.file.".config/starship.toml".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/starship.toml";

  # Neovim config lives in its own private repo, cloned next to dotfiles so it
  # stays editable (and :Lazy can write lazy-lock.json). Update it with `git pull`.
  home.file.".config/nvim".source =
    config.lib.file.mkOutOfStoreSymlink nvimConfig;
  home.activation.cloneNvimConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -d "${nvimConfig}" ]; then
      run ${pkgs.git}/bin/git clone https://github.com/yimingpeng/nvim-config.git "${nvimConfig}" \
        || echo "warning: could not clone nvim-config; clone it to ${nvimConfig} manually" >&2
    fi
  '';

  home.file.".config/herdr".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/herdr";

  # Karabiner-Elements config (Filco 68 remaps: CapsLock -> LeftCtrl, etc.).
  # Lives in ~/Library/Application Support/Karabiner/karabiner.json, not ~/.config.
  home.file."Library/Application Support/Karabiner/karabiner.json".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/karabiner/karabiner.json";

  home.file.".claude/settings.json".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/.claude/settings.json";

  # AGENTS.md wiring to all agents 
  home.file.".claude/CLAUDE.md".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/agents/AGENTS.md";
  home.file.".codex/AGENTS.md".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/agents/AGENTS.md";
  home.file.".config/opencode/AGENTS.md".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/agents/AGENTS.md";

  # RTK (Rust Token Killer) reference, shared across agents. Tracked file
  # in this repo; written by `rtk init -g --no-patch` after Homebrew installs
  # the formula. Claude Code auto-loads it via the @RTK.md reference that
  # `rtk init` adds; pi/Codex/opencode can read it on demand from the same
  # AGENTS.md directory.
  home.file.".claude/RTK.md".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/agents/RTK.md";
  home.file.".codex/RTK.md".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/agents/RTK.md";
  home.file.".config/opencode/RTK.md".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/agents/RTK.md";

  # Agent skills, shared across agents.
  # agents/skills holds symlinks to the skills that are switched ON; the full
  # upstream sets live in agents/vendor/ as git subtrees. Enable another skill
  # by adding a symlink in agents/skills - no rebuild needed for that.
  #
  home.file.".claude/skills".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/agents/skills";

  # Codex gets a nested subdirectory, NOT ~/.codex/skills itself: that directory
  # is owned and written by Codex (its .system built-ins plus installed skills),
  # so replacing it with a symlink would destroy them.
  home.file.".codex/skills/dotfiles".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/agents/skills";

  # pi agent
  home.file.".pi/agent/AGENTS.md".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/agents/AGENTS.md";
  home.file.".pi/agent/RTK.md".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/agents/RTK.md";
  home.file.".pi/agent/skills".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/agents/skills";

  # Vendor-neutral global skills location. Pi auto-discovers this on every
  # startup (hardcoded in its package-manager), so it MUST be wired to the
  # same target as the other agents - otherwise skills installed here are
  # orphaned and cause name-collision warnings on every session.
  home.file.".agents/skills".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/agents/skills";
  home.file.".pi/agent/themes".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/agents/.pi/agent/themes";
  home.file.".pi/agent/extensions".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/agents/.pi/agent/extensions";
  home.file.".pi/agent/models.json".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/agents/.pi/agent/models.json";
  home.file.".pi/agent/settings.json".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/agents/.pi/agent/settings.json";

  # create-project: scaffolds a matching project folder pair (Finder +
  # Obsidian/Google Drive) with a linked README.
  home.file.".local/bin/create-project".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/scripts/create_project.py";

}
