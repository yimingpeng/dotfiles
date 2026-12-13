# dotfiles

The repo contains all my dotfiles

## What it contains

- `wezterm`: This folder contains the configs for my `wezterm`
- `iterm2`: This folder contains my default `iterm2` profile
- `nvim`: no longer here - the Neovim config lives in its own private repo
  `yimingpeng/nvim-config`, cloned to `~/Documents/My_Code/nvim-config` (next
  to this repo) and linked to `~/.config/nvim` by `home.nix`. `home.nix` sets
  `VAULT` (the notes folder) for it
- `karabiner`: This folder contains all the configs for my `karabiner`, this is
  suitable for my filco 68 keyboard. Installed as the `karabiner-elements`
  Homebrew cask via `nix/configuration.nix`, and the config is symlinked to
  `~/Library/Application Support/Karabiner/karabiner.json` via `nix/home.nix`
- `starship.toml`: This is for configuring the look-and-feel for the prompt
- `vscode`: This folder includes all the configs for my `vscode`
- `herdr`: Config for `herdr`, a terminal session manager with tmux-style pane
  keybindings and an agents panel for managing multiple AI coding agent sessions
- `AGENTS.md`: Project-level agent rules for this repo (e.g. always update
  the README at the end of any change); global rules live in
  `agents/AGENTS.md`
- `.claude`: My Claude Code settings (`settings.json`), symlinked into
  `~/.claude`, plus `CLAUDE.md` (symlink to the project `AGENTS.md`) so
  Claude Code picks up the project rules. The directory is gitignored
  (see `.gitignore`) - `settings.json` is local-only and no longer tracked
- `agents`: Everything shared across AI coding agents.
  - `agents/AGENTS.md`: Global agent rules, symlinked into `~/.claude/CLAUDE.md`,
    `~/.codex/AGENTS.md`, `~/.config/opencode/AGENTS.md`, and
    `~/.pi/agent/AGENTS.md`. Includes the vendored Ponytail ruleset in a marked
    block
  - `agents/skills`: The skills that are switched **on** (currently just the
    ones actually used - see `agents/skills-disabled/`). First-party skills
    (e.g. `writing-mentor`, `talk-workflow`) live directly here as folders;
    every other entry is a symlink into `agents/vendor/`. Symlinked into
    `~/.claude/skills`, `~/.pi/agent/skills`, and `~/.codex/skills/dotfiles`
  - `agents/skills-disabled`: Skills parked here instead of deleted - `git mv`
    back into `agents/skills/` to re-enable, no rebuild needed
  - `agents/RTK.md`: RTK (Rust Token Killer) command reference, symlinked into
    `~/.claude/RTK.md`, `~/.codex/RTK.md`, `~/.config/opencode/RTK.md`, and
    `~/.pi/agent/RTK.md`. Generated (and regenerated on upgrade) by
    `rtk init -g --no-patch`. Transparent command rewriting is wired for two
    agents: Claude Code via the `rtk hook claude` `PreToolUse` hook in
    `.claude/settings.json`, and pi via `agents/.pi/agent/extensions/rtk.ts`
    (delegates to `rtk rewrite` on every `bash` tool call)
  - `agents/vendor`: Full upstream skill sets, tracked as `git subtree` (see
    [Updating vendored skills](#updating-vendored-skills))
  - `agents/.pi`: pi settings, models, themes, and extensions
- `archives`: Deprecated/legacy configs kept for reference (e.g. the old
  `.zshrc`, now that zsh is configured declaratively via `nix/home.nix`)
- `scripts`: Standalone personal scripts, symlinked onto `PATH` via
  `nix/home.nix`. Currently just `create_project.py` (the `create-project`
  command)

## Agent skills

Skills follow the [Agent Skills standard](https://agentskills.io): a folder with
a `SKILL.md`. Claude Code, pi, and Codex all read that format, so one directory
serves all three.

Two layers, deliberately:

- **`agents/vendor/`** holds the complete upstream sets, so everything is on
  disk to browse and update.
- **`agents/skills/`** holds only the skills that are enabled. First-party
  skills (like `writing-mentor` and `talk-workflow`) live here as folders;
  vendored skills are enabled as symlinks into `agents/vendor/`. This is what
  the agents actually see.

Enable a skill:

```sh
ln -sfn ../vendor/mattpocock-skills/skills/engineering/wizard \
        ~/.dotfiles/agents/skills/wizard
```

Disable one: move it to `agents/skills-disabled/` instead of deleting it
(`git mv agents/skills/<name> agents/skills-disabled/<name>`) - the relative
symlink targets still resolve since it's a sibling of `agents/skills/`, and
re-enabling later is just the same `git mv` in reverse. Neither direction
needs a rebuild - only adding a brand new *path* to `home.nix` does.

Claude Code only looks **one level deep** for `SKILL.md`, which is why
`agents/skills/` is flat and the categorised upstream tree stays in
`agents/vendor/`.

`~/.codex/skills` is **not** symlinked wholesale, because Codex owns and writes
that directory (its `.system` built-ins plus installed skills). Codex gets
`~/.codex/skills/dotfiles` instead.

### Updating vendored skills

```sh
# Matt Pocock's skills
git subtree pull --prefix=agents/vendor/mattpocock-skills \
  https://github.com/mattpocock/skills.git main --squash

# Ponytail
git subtree pull --prefix=agents/vendor/ponytail \
  https://github.com/DietrichGebert/ponytail.git main --squash
```

Existing symlinks keep working, since they point at paths inside the subtree.
Two things to check after a pull: newly added skills are **not** enabled
automatically (add a symlink if wanted), and if `agents/vendor/ponytail/AGENTS.md`
changed, re-copy it into the marked `VENDORED: ponytail` block in
`agents/AGENTS.md`.

## System setup (nix-darwin + home-manager)

- `nix/`: Declarative macOS system config — `flake.nix` (inputs: nixpkgs,
  nix-darwin, nix-homebrew, home-manager), `configuration.nix` (system defaults,
  homebrew brews/casks), and `home.nix` (packages, zsh/starship/git/zoxide
  setup, and symlinks for `wezterm`, `starship.toml`, `nvim` (to the `nvim-config` clone), `herdr`, and
  `.claude/settings.json` into place)
- `rebuild_nix.sh`: Symlinks this repo to `~/.dotfiles` and runs
  `darwin-rebuild switch` to apply the config
- Homebrew itself is now managed through nix-darwin (see
  `nix/configuration.nix`). See [Installed applications](#installed-applications)
  for the full list of what gets installed

## Installed applications

Everything below is installed declaratively - nixpkgs packages come from
`nix/home.nix`, homebrew packages from `nix/configuration.nix`, and enabled
programs from home-manager's `programs.*` modules in `nix/home.nix`.

### Homebrew casks (GUI apps)

| App | Purpose | Config |
| --- | --- | --- |
| `wezterm` | Terminal emulator | `wezterm/` |
| `karabiner-elements` | Keyboard remapper (Filco 68 -> CapsLock/Ctrl/etc.) | `karabiner/` |
| `claude-code@latest` | Claude Code CLI (tracks Homebrew's "latest" channel, not "stable", so it stays current) | `agents/`, `home.nix` aliases |
| `telegram` | Telegram messenger (official native macOS client, not the cross-platform `telegram-desktop` Qt build) | n/a - app-managed |
| `orbstack` | Container runtime (Docker Desktop replacement; bundles `docker`, `docker compose`, `buildx`). Free for personal use, paid license required for commercial/work use | `~/.orbstack/bin/` on PATH via `nix/home.nix` |
| `ardia` | Ardia browser (Arc's sidebar + Dia's polish on Chromium, open source) | n/a - app-managed |
| `tailscale-app` | Tailscale mesh VPN (GUI app with bundled `tailscale` CLI) | n/a - app-managed |

### Homebrew brews (CLI)

| Tool | Purpose |
| --- | --- |
| `zoxide` | Smarter `cd` |
| `herdr` | Terminal session manager with agents panel |
| `gh` | GitHub CLI |
| `pi-coding-agent` | AI coding agent (pi) |
| `rtk` | Rust Token Killer - compacts verbose shell output for agents |
| `openssl@3` | TLS/SSL library |
| `ca-certificates` | Root CA certificates |

### home-manager packages (nixpkgs)

| Tool | Purpose |
| --- | --- |
| `neovim` | Editor (minimal config: catppuccin-mocha (+ tokyonight), flash, which-key, neo-tree, obsidian, telescope; in the `nvim-config` repo) |
| `lazygit` | Terminal git UI |
| `ripgrep` | Fast search |
| `fd` | Fast find |
| `fzf` | Fuzzy finder |
| `jq` | JSON on the command line |
| `nodejs_22` | Node.js 22 runtime |
| `codex` | OpenAI Codex CLI (the `codex` command; the Codex app is separate) |
| `uv` | Python package manager (`uv tool install` -> `~/.local/bin`) |
| `rclone` | CLI sync/upload to cloud storage (used for pCloud) |
| `timg` | Terminal image/video viewer |
| `nil` | Nix language server (used by nvim's `nil_ls`) |
| `nixfmt` | Nix formatter (invoked by `nil_ls`) |
| `statix` | Nix linter (invoked by `nil_ls` for diagnostics) |
| `nerd-fonts.hack` | Hack Nerd Font, the font everything renders in |

### npm-global tools (via activation hook)

| Tool | Purpose |
| --- | --- |
| `@suibiji/dida-cli` | DIDA CLI (TickTick/Dida365's own documented task-management CLI, binary `dida`); no nixpkgs/Homebrew package exists, so a `home.activation` hook runs `npm install -g` on every rebuild instead |

### Enabled via home-manager `programs.*` modules

- `zsh` with autosuggestions, syntax highlighting, and aliases
- `starship` prompt (config in `starship.toml`)
- `git` (identity set in `home.nix`)
- `zoxide` (replaces `cd` entirely)

## References

- The nix-darwin + home-manager setup was inspired by
  [Kun Chen's dotfiles](https://github.com/kunchenguid/dotfiles) and
  [his YouTube walkthrough](https://www.youtube.com/watch?v=5N-okeDdIuI)

## Change Logs

- By 31/08/2025, I decided to switch back to `iterm2`, enjoying its out-of-box
  experience.
- By 09/08/2026, migrated system setup to `nix-darwin` + `home-manager` (see
  `nix/`), replacing manual dotfile symlinking and one-off `brew install` steps.
  Added `herdr` for agent session management, started tracking Claude Code
  settings, archived the old `.zshrc`, and brought `wezterm` back into active
  use alongside `iterm2`.
- By 11/08/2026, added a References section crediting Kun Chen's dotfiles and
  YouTube walkthrough as the inspiration for the nix-darwin + home-manager
  setup.
- By 18/08/2026, fixed a missing `;` in `nix/configuration.nix`'s `homebrew`
  block that was breaking `nil_ls`'s nixfmt formatting, and added `nixfmt`
  and `statix` to `home.packages` so `nil_ls`'s formatting and lint
  diagnostics actually have binaries to call.
- By 14/08/2026, documented the `nvim` setup (LazyVim config, plugins, LSP
  details) in this README, and added a project-level `AGENTS.md` at the repo
  root (with `.claude/CLAUDE.md` symlinked to it) requiring that the README
  be updated after every change to this repo.
- By 14/08/2026, added an Installed applications section listing everything
  installed via `nix/home.nix` (packages + enabled programs) and
  `nix/configuration.nix` (homebrew brews/casks).
- By 14/08/2026, stopped tracking `.claude/settings.json` (it was already in
  `.gitignore`, but was still tracked from before the ignore rule was added).
  It is now untracked and gitignored like the rest of `.claude`.
- By 18/08/2026, removed `NSGlobalDomain._HIHideMenuBar` from
  `nix/configuration.nix`, which had been auto-hiding the top menu bar
  alongside the Dock. `dock.autohide` alone now controls Dock-only hiding.
- By 18/08/2026, fixed zoxide's "initialize me at the end of your shell
  config" warning firing on every `cd`. `programs.zoxide.enableZshIntegration`
  doesn't control where home-manager splices the init line into `.zshrc`, so
  it always landed before `starship`. Turned that integration off and eval
  `zoxide init zsh` manually in `programs.zsh.initContent` under `lib.mkAfter`
  instead, forcing it to the very end of `.zshrc`.
- By 18/08/2026, added `rclone` to `home.packages` to replace the pCloud
  desktop app for bulk uploads, which was consuming excessive memory. The
  `rclone` remote config (`~/.config/rclone/rclone.conf`) holds OAuth tokens
  and is intentionally not tracked in this repo; set it up locally with
  `rclone config`.
- By 19/08/2026, added `create-project` to PATH via a
  `home.file.".local/bin/create-project"` symlink in `nix/home.nix`, pointing
  at `create_project.sh` in the (separate, pCloud-synced) `automation/workflow`
  repo. `~/.local/bin` is already on PATH via nix. Also fixed that wrapper
  script to `cd` to its own resolved location instead of a hardcoded
  `~/Documents/workflow`, since it's now invoked through a symlink and its
  actual location is the pCloud-synced repo.
- By 20/08/2026, moved off pCloud: this repo now lives at
  `~/Documents/My_Code/dotfiles` (the old pCloud copy had sync-conflict
  damage to its `.git`). `~/.dotfiles` is repointed there; `rebuild_nix.sh`
  handles this automatically on any machine it's run from.
- By 20/08/2026, folded the separate `automation/workflow` repo's
  `create-project` script into this repo as `scripts/create_project.py`.
  Dropped `click` in favor of plain `sys.argv` (single positional arg didn't
  need a CLI framework), and dropped the `.venv`/`uv.lock`/`pyproject.toml`
  scaffolding and the `create_project.sh` wrapper along with it - the script
  is pure stdlib, so it's just an executable file symlinked directly onto
  `PATH` like everything else in `nix/home.nix`. `config.toml` in the old repo
  was unused dead weight (the script hardcoded its paths regardless) and
  wasn't carried over.
- By 24/08/2026, added `freebuff` (an AI coding agent CLI). It has no
  nixpkgs package or Homebrew formula, only `npm install -g freebuff`, and
  ships releases frequently enough that hand-pinning an `npmDepsHash` for a
  `buildNpmPackage` derivation wasn't worth the upkeep. Instead added a
  `home.activation` hook in `nix/home.nix` that runs `npm install -g`
  against `~/.npm-global` (already on `PATH` via the existing
  `NPM_CONFIG_PREFIX`/`sessionPath` setup) on every `darwin-rebuild switch`,
  so it self-updates like the Homebrew brews/casks do. The hook is
  non-fatal on failure so a network blip doesn't break the rest of the
  system activation.
- By 24/08/2026, enabled the `teach` skill (from `mattpocock-skills`,
  `productivity/teach`) by symlinking it into `agents/skills/teach`. No
  rebuild needed - it's live in `~/.claude/skills` immediately. It's
  invoked as `/teach`, not `/learn` (`disable-model-invocation: true` means
  it only runs on explicit invocation).
- By 24/08/2026, added the DIDA CLI (`@suibiji/dida-cli`, binary `dida`) -
  this is the CLI actually documented on TickTick/Dida365's own help site
  (help.dida365.com), not `@ticktick/ticktick-cli` as first assumed. Like
  `freebuff`, it has no nixpkgs/Homebrew package and ships frequent point
  releases, so it's installed via a second `home.activation` hook in
  `nix/home.nix` instead of a pinned `buildNpmPackage` derivation. After
  rebuilding, run `dida auth login` once to authenticate (browser OAuth) -
  that step is interactive and intentionally not scripted here.
  Also confirmed the vendored `ponytail` and `mattpocock-skills` skill sets
  (`agents/vendor/`) are frozen `git subtree` snapshots, not auto-updating -
  see "Updating vendored skills" above for the manual refresh commands.
- By 06/09/2026, added `timg` (terminal image/video viewer) to `home.packages`
  in `nix/home.nix`. It ships in nixpkgs, so no Homebrew formula is needed.
  Also backfilled the missing `rclone` row in the README's home-manager
  packages table.
- By 28/08/2026, added the `talk-workflow` skill, a first-party talk coach
  distilled from the `agent-talk-workflow` repo into a single `SKILL.md` plus
  one lazily-loaded `references/sources.md` (provenance honesty, the
  load-bearing rulings, and the citation table). It lives directly in
  `agents/skills/talk-workflow/` like `writing-mentor` - no vendor subtree, no
  template pipeline, no checker script. Also corrected the README's
  `agents/skills` description, which said every entry is a symlink into
  `agents/vendor/`.
- By 31/08/2026, set `command_timeout = 2000` in `starship.toml`. The
  `custom.smart_directory` module spawns a bash process on every prompt, and
  inside pCloud/iCloud FUSE directories that spawn sometimes overran
  starship's default 500ms budget, dumping a `[WARN] ... timed out` block into
  the terminal and dropping the path segment from the prompt.
- By 03/09/2026, added `rtk` (Rust Token Killer) as a Homebrew formula in
  `nix/configuration.nix`, a shared `agents/RTK.md` reference symlinked into all
  four agent config dirs, and a rule in `agents/AGENTS.md` telling agents to
  prefer `rtk <cmd>` for verbose commands (`git status/log/diff`, test runners).
  Cherry-picked from the `imac-version` branch; the Intel-only GitHub-release
  install workaround from that branch was left out since this machine is arm64
  and can use the Homebrew bottle. `rtk init -g --no-patch` has been run: it
  populated `agents/RTK.md` and appended an `@RTK.md` line to `agents/AGENTS.md`.
  The transparent-rewrite `PreToolUse` Bash hook (`rtk hook claude`) lives in
  the local-only `.claude/settings.json` (gitignored), so it must be re-added
  with that command on a fresh machine.
- By 04/09/2026, enabled RTK transparent rewriting for the pi coding agent too.
  `rtk init --agent pi` generated `agents/.pi/agent/extensions/rtk.ts`, a
  self-contained pi extension that intercepts every `bash` tool call and runs
  it through `rtk rewrite`. The extensions dir is symlinked to
  `~/.pi/agent/extensions`, so pi auto-loads it on next start (run the
  home-manager rebuild first if `~/.pi/agent/extensions` is still a store
  copy). Before this, pi only had the `agents/RTK.md` reference and the
  `AGENTS.md` rule - advisory, not enforced.
- By 04/09/2026, wired the existing `karabiner/` config into nix. Added the
  `karabiner-elements` Homebrew cask to `nix/configuration.nix`, and a
  `home.file."Library/Application Support/Karabiner/karabiner.json"` symlink
  in `nix/home.nix` pointing at `karabiner/karabiner.json` in this repo. The
  config previously lived on disk but wasn't tracked by darwin-rebuild, so a
  fresh machine (or a nix rebuild) would have left it untouched.
- By 12/09/2026, replaced Docker Desktop with OrbStack. Added the `orbstack`
  Homebrew cask to `nix/configuration.nix` (Docker Desktop was never tracked
  here), and put `~/.orbstack/bin` on `home.sessionPath` in `nix/home.nix` so
  the OrbStack-built `docker` / `docker compose` / `docker-buildx` / `kubectl`
  shims take precedence over Docker Desktop's leftover symlinks in
  `/usr/local/bin`. Removed Docker.app, `~/Library/.../Docker*`,
  `~/.docker`, the `com.docker.vmnetd` / `com.docker.socket` privileged
  helpers + launch daemons, and the orphaned `/usr/local/bin/docker*`
  symlinks. After removal, recreated the `orbstack` Docker context
  (`docker context create orbstack --docker
  "host=unix:///Users/yimingpeng/.orbstack/run/docker.sock"`), since deleting
  `~/.docker` also wiped the auto-registered context.
- By 16/09/2026, ran `/skill-doctor` and found 25 of the 37 skills wired into
  `agents/skills` had 0 uses since day one in this project, adding pure
  system-prompt overhead every session. `/skill-doctor`'s usage counts are
  per-project though - `no-mistakes` showed 0 uses here but turned out to be
  actively used in the `firstmate` repo (visible via its worktree dirs and
  session history under `~/.claude/projects/`), so it stayed put. Moved the
  other 24 (all vendored symlinks, cross-checked against every other
  project's history first) into a new `agents/skills-disabled/` archive
  directory instead of deleting them - `git mv` back into `agents/skills/` to
  re-enable, no `home.nix` change or rebuild needed either way. The 13 skills
  with confirmed uses (12 from this project plus `no-mistakes`) stay enabled.
- By 22/09/2026, added the `telegram` Homebrew cask to `nix/configuration.nix`.
  Picked `telegram` (Telegram for macOS, the native Swift client) over
  `telegram-desktop`, which is the cross-platform Qt build - the native one
  matches the rest of the Mac-first setup. No config tracked here; Telegram
  keeps its settings and session in its own container.
- By 23/09/2026, switched the `claude-code` Homebrew cask to
  `claude-code@latest` in `nix/configuration.nix`. The plain `claude-code`
  cask tracks Homebrew's "stable" livecheck channel, which lags behind the
  "latest" channel that `claude-code@latest` tracks - `onActivation.upgrade`
  was working as intended, just against a slower-moving version. The two
  casks `conflicts_with` each other, so the old cask needs a manual
  `brew uninstall --cask claude-code` before the next rebuild.
- By 01/10/2026, bumped `pi-web-access` from `^0.14.0` to `^0.35.0` in
  `agents/.pi/agent/settings.json` and `~/.pi/agent/npm/package.json`.
  pi-coding-agent 0.99.x started warning when an extension lists a
  host-provided package (`typebox`) in `dependencies` instead of
  `peerDependencies: "*"` - the local copy can shadow the host's and create
  duplicate runtime modules. v0.35.0 of `pi-web-access` fixed this
  upstream; 0.14.0 still had it as a regular dep (intentional at the time,
  see its `CHANGELOG.md`). Reinstalled to pull the new version.
- By 27/09/2026, removed `freebuff` (the AI coding agent CLI) and its
  `home.activation.installFreebuff` hook from `nix/home.nix`. Stopped using
  it. Also silenced the npm install noise that the remaining
  `installDidaCli` hook was printing on every rebuild: `--no-fund` drops
  the "13 packages are looking for funding" notice, and
  `--no-update-notifier` drops the "New major version of npm available"
  notice. The "Activating installFreebuff" line in `home-manager`'s output
  went away with the hook itself.
- By 30/10/2026, added the Ardia browser (`mantrakp04/tap/ardia`) to
  `nix/configuration.nix` alongside `arc`, so both are installed during the
  migration - `arc` stays until the move is known-good, then it can be
  dropped from the `casks` list. Ardia isn't in `homebrew/cask`
  (`brew install mantrakp04/tap/ardia` taps a third-party repo), so a
  `taps` entry with `trusted = true` was added too: Homebrew 6+ refuses to
  load casks from untrusted non-official taps during activation, and
  `onActivation.cleanup = "zap"` would otherwise untap it on the next
  rebuild. Migration itself is manual: Ardia > Import from Another
  Browser > Arc brings spaces, pinned tabs, favorites, bookmarks, history,
  passwords and cookies over.
- By 02/11/2026, removed `arc` from the `casks` list in
  `nix/configuration.nix`, now that the move to Ardia is done. Because of
  `onActivation.cleanup = "zap"`, the next rebuild uninstalls Arc and deletes
  its leftover data.
- By 03/11/2026, added `herdr/session-snapshots/` to `.gitignore`. Those
  snapshot files are local session state, not config, so they are no longer
  meant for git, so they were also removed from the index
  (`git rm -r --cached herdr/session-snapshots`). The local files are kept.
- By 14/11/2026, added `rustup` to `home.packages` in `nix/home.nix` and
  `~/.cargo/bin` to `home.sessionPath`, for Rust development. The toolchain
  itself is managed by rustup (not Nix), so per-project `rust-toolchain.toml`
  files work. After a rebuild, run `rustup default stable` once.
- By 16/11/2026, set `_ZO_DOCTOR=0` via `home.sessionVariables` in
  `nix/home.nix`. Claude Code's shell snapshot keeps zoxide's `cd` function
  but drops the `chpwd_functions` hook, so zoxide's doctor warned on every
  `cd` and made the Bash tool report exit code 1. Zsh init order was already
  correct (zoxide is last in `.zshrc`). Takes effect after a rebuild and a
  new Claude Code session.
- By 16/11/2026, switched Ardia from `mantrakp04/tap/ardia` to the plain
  `ardia` cask in `nix/configuration.nix` and removed the `taps` entry. Ardia
  is now in `homebrew/cask` (the old tap moved to `ardia-browser/homebrew-tap`),
  so no third-party tap is needed.
- By 18/11/2026, also `export _ZO_DOCTOR=0` in `programs.zsh.initContent`
  (`nix/home.nix`). The `sessionVariables` entry never reached Claude Code
  because `hm-session-vars.sh` is skipped when a stale parent env already has
  `__HM_SESS_VARS_SOURCED=1`. Run `darwin-rebuild switch` (`rebuild_nix.sh`),
  then start a new Claude Code session.
- By 25/11/2026, disabled markdownlint in the `nvim` config
  (`nvim/lua/plugins/markdown.lua`): removed `markdownlint-cli2` from the
  nvim-lint and conform markdown lists. The Obsidian vault produced ~200k
  style warnings. `marksman`, `prettier` and `markdown-toc` are unchanged.
- By 25/11/2026, fixed `E464: Ambiguous use of user-defined command` on
  `<leader>o*` in `nvim`: the installed plugin was still `epwalsh/obsidian.nvim`
  v3.9.0 (legacy `ObsidianXxx` commands) while the config targets the
  `obsidian-nvim` fork's `:Obsidian <sub>`. Removed the old checkout and ran
  `:Lazy sync` (now v3.16.10). In `nvim/lua/plugins/obsidian.lua`, replaced
  `preferred_link_style` with `link.style` and dropped `completion.nvim_cmp`
  (completion is now the built-in LSP server) to silence deprecation warnings.
- By 25/11/2026, removed LazyVim's `<A-j>`/`<A-k>` line-move mappings in
  `nvim/lua/config/keymaps.lua`. Typing `<Esc>` then `j`/`k` fast arrives as
  Alt+j/k in the terminal and moved lines unintentionally. Needs a
  home-manager switch to reach `~/.config/nvim`.
- By 26/11/2026, moved the `nvim` config out to its own private repo
  `nvim-config` (history kept), so every machine shares one Neovim config
  while dotfiles branches keep their per-machine differences. `home.nix` links
  `~/.config/nvim` to `~/Documents/My_Code/nvim-config`, clones it there on
  rebuild if it's missing, and sets `VAULT` to the Google Drive notes folder
  (`obsidian.lua` reads it, falling back to `~/My_Notes`). `lazy-lock.json` is
  now committed in that repo instead of ignored here.
- By 26/11/2026, also export `VAULT` from `.zshrc` (like `_ZO_DOCTOR`): panes
  from a long-running `herdr` server inherit `__HM_SESS_VARS_SOURCED=1`, so
  `hm-session-vars.sh` was skipped and nvim fell back to `~/My_Notes`.
- By 13/12/2026, replaced the LazyVim-based `nvim` setup (in the
  `nvim-config` repo) with a minimal from-scratch one: `init.lua` plus
  `lua/plugins/{core,obsidian}.lua` with only catppuccin, flash.nvim,
  telescope (obsidian.nvim's picker) and obsidian.nvim, to cut lag. The old
  config is backed up at `~/Documents/My_Code/nvim-config-lazyvim-backup`.
- By 13/12/2026, added tokyonight (now the active theme, the LazyVim default)
  and which-key.nvim (the popup listing keys after `<space>`) to the minimal
  `nvim` config; catppuccin stays installed as an alternative.
- By 13/12/2026, mapped `<space><space>` to Telescope find files in the
  minimal `nvim` config.
- By 13/12/2026, added `<space>e` in the minimal `nvim` config to toggle the
  built-in netrw as a left sidebar tree (no plugin).
- By 13/12/2026, switched the minimal `nvim` config back to catppuccin as the
  active theme (tokyonight kept, lazy-loaded), and replaced the netrw sidebar
  with neo-tree (icons, catppuccin integration) on `<space>e`. Needs a Nerd
  Font in the terminal for the icons.
- By 13/12/2026, added render-markdown.nvim to the minimal `nvim` config
  (markdown files only); obsidian.nvim's own UI stays off so this is the one
  renderer.
- By 13/12/2026, added LazyVim-style window keys to the minimal `nvim`
  config: `<C-h/j/k/l>` to move between windows (including neo-tree),
  `<C-arrows>` to resize, `<space>-` / `<space>|` to split below / right,
  `<space>wd` to close.
- By 13/12/2026, in the minimal `nvim` config's neo-tree, `h` collapses a
  folder and `l` expands it (opens a file), like LazyVim.
- By 13/12/2026, added a status bar (lualine: mode, git branch/diff, file
  path), gitsigns, and lazygit.nvim (`<space>gg`) to the minimal `nvim`
  config. The `lazygit` binary already comes from Nix.
- By 13/12/2026, added LazyVim-style buffer and window keys to the minimal
  `nvim` config (no bufferline): `<space>bb` other buffer, `<S-h>/<S-l>`
  prev/next, `bd` delete, `bD` force delete, `bo` delete others, `bP` delete
  all, `ww` other window, plus which-key groups for `b` and `w`.
- By 13/12/2026, set which-key to the `helix` preset in the minimal `nvim`
  config so the key popup floats at the bottom right like LazyVim.
- By 13/12/2026, unmapped `<space>` inside neo-tree in the minimal `nvim`
  config (it toggled folders instead of acting as the leader key).
- By 13/12/2026, labelled the `f` and `g` which-key groups and gave all
  groups and the split keys icons in the minimal `nvim` config, so the popup
  no longer shows "+1 keymap" and mixed icons.
- By 13/12/2026, switched the minimal `nvim` config to tokyonight-moon as the
  active theme (catppuccin kept, lazy-loaded) and added a few LazyVim
  quality-of-life keys: `<C-s>` save, `<esc>` clear search, `<`/`>` keep
  selection, `j`/`k` on wrapped lines, `<space>qq` quit, `<space>fr` recent
  files, `<space>,` buffers.
- By 13/12/2026, added `lua/lsp.lua` to the minimal `nvim` config:
  treesitter highlighting (nvim-treesitter; nvim only bundles a few parsers) for rust/python/shell/lua/nix/toml/json/yaml and the
  built-in LSP client (no plugins) for rust-analyzer, basedpyright, ruff,
  bash-language-server and nil, each enabled only if its binary is on PATH.
  Keys: `gd`, `<space>cf` format, `<space>cd` line diagnostics.
- By 13/12/2026, switched the minimal `nvim` config back to catppuccin-mocha
  (tokyonight kept, lazy-loaded) and turned off render-markdown's heading
  background bars and sign icons so markdown looks like VS Code's Catppuccin.
  Cleared the stale `~/.local/share/nvim/site/{parser,queries}` from the old
  LazyVim setup, which shadowed the new treesitter parsers and broke python.
  rust-analyzer needs `rustup component add rust-analyzer` (the PATH one is a
  rustup shim).
- By 13/12/2026, nvim-treesitter `master` crashed render-markdown on nvim 0.12
  (`get_node_text ... range` in query_predicates), so the minimal `nvim`
  config now uses its `main` branch, which needs the `tree-sitter` CLI. Added
  `tree-sitter`, `basedpyright`, `ruff` and `bash-language-server` to
  `nix/home.nix` (run `./rebuild_nix.sh`; parsers install on the next nvim
  start after that).
- By 13/12/2026, added `<space>n` to the minimal `nvim` config: shows
  `:messages` in a floating window (no plugin), and made the treesitter parser
  install skip silently until the `tree-sitter` CLI exists.
- By 13/12/2026, added mini.animate to the minimal `nvim` config (cursor
  jump trail, smooth scroll, window open/close/resize animations).
- By 13/12/2026, added mini.pairs (auto-close brackets/quotes) to the minimal
  `nvim` config, and fixed `[[` note completion: nvim's built-in LSP
  completion only fires on the server's trigger characters, so `lua/lsp.lua`
  now also requests completion while typing word characters, and sets
  `completeopt` to `menu,menuone,noselect,popup`.
- By 13/12/2026, replaced the keystroke-triggered built-in LSP completion in
  the minimal `nvim` config with blink.cmp (Rust fuzzy matcher; sources: lsp,
  path, buffer, and only lsp + path for markdown). It fetches obsidian's `[[`
  items once and filters locally, which removes the typing lag. Keys:
  `<C-y>` accept, `<C-n>`/`<C-p>` select, `<C-space>` open, `<C-e>` close.
  `lua/lsp.lua` is now required after lazy.nvim so it can pass blink's
  capabilities to the language servers.
- By 13/12/2026, removed mini.animate from the minimal `nvim` config (felt
  laggy).
- By 13/12/2026, `nvim <folder>` in the minimal `nvim` config now opens
  neo-tree instead of netrw's raw listing: neo-tree is lazy-loaded, so netrw
  got there first; an `init` hook now loads neo-tree at startup when the
  argument is a directory.
- By 13/12/2026, added bufferline.nvim (buffer tabs with catppuccin colours
  and a neo-tree offset) to the minimal `nvim` config, and turned
  `hide_dotfiles` on in neo-tree so dotfolders like `.claude` and `.obsidian`
  are hidden (press `H` in the tree to show them).
- By 13/12/2026, bufferline in the minimal `nvim` config no longer shows a tab
  for the empty `[No Name]` buffer (nvim always keeps one) unless it has
  unsaved text.
- By 13/12/2026, replaced the CLI-only `tailscale` brew with the
  `tailscale-app` cask, so the Tailscale GUI app is managed by Homebrew
  instead of a standalone tailscale.com install that rebuilds never upgraded.
