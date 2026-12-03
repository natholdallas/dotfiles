# Repository Guidelines

Personal Arch Linux dotfiles for user `natholdallas`. The repo *is* the configuration: there is no build step, package manifest, or application code. `install.sh` copies files into place; every change must be made under `src/`, never in the installed copies under `~/.config`.

## Project Overview

- Purpose: back up and restore desktop, shell, editor, terminal, and system configuration.
- Install model: plain `cp -rf`, not symlinks or stow. Editing `~/.config/nvim` does not affect this repo.
- Targets: `~/.config`, `~/.local`, `~/.ssh` (automated); `/etc` and `/boot` (manual, root-only).
- License: MIT (root `LICENSE`), except vendored assets noted below.

## Architecture & Data Flow

The tree mirrors the destination filesystem:

```
src/config/<app>   -> $XDG_CONFIG_HOME/<app>   (default ~/.config/<app>)
src/config/<file>  -> $XDG_CONFIG_HOME/<file>  (starship.toml, wgetrc)
src/local/<sub>    -> ~/.local/<sub>           (bin, share/applications, share/fonts)
src/ssh/*          -> $SSH_HOME/*              (default ~/.ssh)
src/etc/*          -> /etc/*                   (manual, root)
src/boot/*         -> /boot/*                  (manual, root)
```

`install.sh` resolves its own directory, so it runs from any cwd. Commands:

- `install` / `all`: copy `src/{ssh,config,local}`; then delete Yazi migration leftovers (`*.toml-*`) via `fix_yazi`.
- `server`: subset only — config dirs `atuin fastfetch fish npm yazi`, files `starship.toml wgetrc`, `local/bin`, and all of `src/ssh`.
- `backup`: copy current user config to `${DOTFILES_BACKUP:-~/.local/share/dotfiles-backup}` (single snapshot, overwritten on rerun).
- `coverage`: **destructive uninstall** — `rm -rf` the listed `~/.config` dirs/files and `~/.local/{bin,share/applications,share/fonts}`.
- No argument prints help and exits 0; it does not install.

Nested subsystem flows:

- Neovim: `init.lua` bootstraps lazy.nvim and clones it if missing → `require "initialize"` calls `lazy.setup` with AstroNvim v6 (`import = "astronvim.plugins"`), then `community`, then `plugins`. Later imports win, so `lua/plugins/*.lua` overrides AstroCommunity packs.
- Fish: auto-loaded `conf.d/*.fish` in alphabetical order (`alias` → `env` → `func`), then `config.fish` initializes starship, zoxide, and atuin. There are no manual `source` calls and no `fish/functions/` directory.
- App configs are self-contained files (WezTerm Lua table, kitty key/value, Yazi TOML/Lua, mpv key/value). No templating or environment substitution.

## Key Directories

| Path | Purpose |
|---|---|
| `install.sh` | Only installer; also defines which dirs `backup`, `server`, and `coverage` handle. |
| `scripts/` | Interactive Arch package installers and one-off setup helpers. |
| `src/config/nvim/` | AstroNvim v6 + lazy.nvim configuration; Lua lint/format configs live here. |
| `src/config/fish/` | Fish shell: aliases, environment, functions, tool init. |
| `src/local/bin/` | Custom executables on `PATH` (`fakehome`, `steam`, `code`, `yazi-sync`, `webtplmst`, `toggle-boost`). |
| `src/config/{wezterm,kitty,yazi,mpv,fastfetch,atuin,starship.toml}` | Terminal/CLI UX. |
| `src/config/{Code,JetBrains,Fleet,Kvantum,MangoHud}/` | GUI editor/desktop theming. |
| `src/etc/` | Root-managed system config: sysctl, zram, sshd, dae, pacman hooks. Not installed by `install.sh`. |
| `src/boot/refind_linux.conf` | rEFInd boot entries with per-disk `<uuid>` placeholders. |
| `src/local/share/fonts/`, `src/config/mpv/fonts/` | Vendored TTF assets. |

## Development Commands

There is no build, test, or lint pipeline. Useful commands:

```bash
./install.sh help                  # list installer commands
./install.sh backup                # snapshot current user config
./install.sh install               # copy dotfiles into ~/.config, ~/.local, ~/.ssh
./install.sh server                # minimal server subset
./install.sh coverage              # DESTRUCTIVE: remove installed config dirs

bash scripts/pacman.sh             # interactive official-repo package install
bash scripts/aur.sh                # interactive AUR package install (paru)
bash scripts/spicetify.sh          # apply Spotify theme/apps
bash scripts/sudo-rs.sh            # symlink sudo/su to sudo-rs (fails if links exist)
```

Syntax checks (recommended after editing scripts):

```bash
bash -n install.sh scripts/*.sh src/local/bin/*
for f in src/config/fish/config.fish src/config/fish/conf.d/*.fish; do fish -n "$f"; done
shellcheck install.sh src/local/bin/*   # scripts/*.sh lack shebangs -> SC2148 is expected
```

Lua checks, if the tools are installed (run from `src/config/nvim`):

```bash
stylua --check lua/ init.lua
selene --config selene.toml lua/
```

Apply Neovim changes by launching `nvim`, then `:Lazy sync`; force-reload Fish with `exec fish`. System files require explicit root copies, e.g. `sudo install -Dm644 src/etc/sysctl.d/20-tcp.conf /etc/sysctl.d/20-tcp.conf && sudo sysctl --system`. `src/etc/ssh/sshd_config` opens ports 22 and 10022 — do not apply it blindly.

## Code Conventions & Common Patterns

**Location and installer registration**

- Add new config under the mirrored path (`src/config/<app>` → `~/.config/<app>`).
- Full `install` copies whole trees, but `backup`, `server`, and `coverage` use hardcoded arrays at the top of `install.sh` (`config_dirs`, `config_files`, `local_dirs`, plus `server_*`). Update those arrays when adding a top-level entry if it must participate.
- Never edit generated/installed copies; patch `src/` and reinstall.

**Bash**

- Shebang `#!/usr/bin/bash` (an extra space after `#!` appears in several files; either style exists).
- 4-space indent, lowercase snake_case functions, `local` for locals, `[[ ]]`, quoted expansions.
- Comments document helper signatures, e.g. `copy_tree <src-dir> <dest-dir>`.
- `install.sh` intentionally avoids `set -e`; it checks existence, reports with `step`/`item`/`skip`/`done_msg`, and guards `rm -rf` with `${cfg:?}` / `${loc:?}`. Do not add blanket `set -e` without reviewing partial-copy behavior.
- `scripts/*.sh` have no shebang, no error flags, and use the `read -rp "Install X (y/N):"` + `[[ "$confirm" =~ ^[yY](es)?$ ]]` pattern. Run them explicitly with `bash`.

**Fish**

- One concern per `conf.d` fragment; define functions inline there (`www`, `y`), not in `functions/`.
- Guard external tool initialization with `type -q` before `starship/zoxide/atuin init | source`.
- PATH helpers are `has_path` / `append_path` / `prepend_path` in `env.fish`; prefer them over raw `set PATH`.
- Existing debt to avoid copying: `set -Ux PATH` / `set -Ux LD_LIBRARY_PATH` for CUDA, a relative `PI_CONFIG_DIR`, and unconditional XDG overrides.

**Lua / Neovim**

- Stylua: 2 spaces, 120 columns, double quotes, no call parentheses, Unix endings (`.stylua.toml`).
- One topic per file in `lua/plugins/`; return a `LazySpec` list and annotate with `---@type LazySpec` (some older files omit it).
- Extend AstroNvim modules by reusing the plugin name plus `opts` (see `astrocore.lua`, `astrolsp.lua`, `astroui.lua`) or `optional = true` + `opts = function(_, opts)`. Inject into other specs with `specs = { { "AstroNvim/astrocore", opts = ... } }`.
- Conditional packs: `local function has(cmd) return vim.fn.executable(cmd) == 1 end`, then `has "go" and { import = "..." } or nil`.
- Leader is `Space`; localleader is `,`. They are set in `initialize.lua` before lazy setup.
- Add plugins in `lua/plugins/individual.lua` (or a topic file), not in `init.lua`.
- `lua/deprecated/` is inactive; `supermaven.lua` is not imported. Do not treat it as live config.
- LSP is configured through AstroLSP `config` per server; `servers` is empty. Formatting is disabled globally and autoformat is off. Shell files use `shfmt -i 2` via conform.

**Data formats**

- JSON/JSONC: 2-space indent. VS Code, fastfetch, and opencode files allow comments/trailing commas; Fleet files are strict JSON.
- Yazi Lua uses `safe_require` so missing plugins degrade to no-ops — keep that guard when adding plugin calls.
- `src/config/mpv/scripts/modernz.lua` is vendored (LGPL-2.1, ~3.8k lines). Do not edit it; change `script-opts/modernz.conf` instead.

**Portability and safety**

- Hardcoded machine values exist by design: `/home/natholdallas/...` in VS Code/Fleet, MangoHud `pci_dev=0000:01:00.0`, dae interfaces (`enp5s0`, `wlo1`, `tailscale0`), fixed proxy IPs, and rEFInd `<uuid>` placeholders. Do not "genericize" them without asking.
- `src/etc/pacman.d/hooks/*.hook` deliberately `chmod -R o+w` VS Code and Spotify install trees.
- `.git/config` currently embeds a GitHub PAT in the `origin` URL; never print it, and rotate it rather than copying it into docs or scripts.

## Important Files

| File | Role |
|---|---|
| `install.sh` | Installer and canonical destination map. |
| `README.md` | Human setup notes; **stale** — trust the code. It claims automatic backup, lists a nonexistent `steamfix`, omits `code`/`webtplmst`/`toggle-boost`, advertises an unprovisioned `flexoki-dark` Yazi theme, and its package list drifts from `scripts/pacman.sh` (`exa` vs `eza`, missing `pnpm`/`go`/`rustup`). |
| `src/config/nvim/init.lua` | lazy.nvim bootstrap only. |
| `src/config/nvim/lua/initialize.lua` | Real Neovim entry point: AstroNvim v6, leaders, plugin imports. |
| `src/config/fish/conf.d/env.fish` | Environment, PATH, XDG, language/tool variables. |
| `src/config/fish/conf.d/alias.fish` | Aliases; note they define before XDG vars load, so use variables only at invocation time. |
| `src/local/bin/fakehome` | Sandboxed `$HOME` launcher used by `code` and `steam`. |
| `src/local/bin/yazi-sync` | Installs Yazi plugins/flavors via `ya pkg add`; required after first install. |
| `src/etc/ssh/sshd_config` | Full sshd replacement; ports 22 and 10022. |
| `src/etc/systemd/zram-generator.conf` | zram sized at half RAM, capped 16 GiB. |
| `src/etc/dae/config.dae` | Proxy/DNS routing; references missing `sub.d/nexitally.sub`. |

## Runtime/Tooling Preferences

- OS: Arch Linux. Shells: Bash for scripts, Fish for interactive use. No Node/Bun/Python project runtime.
- Package managers: `pacman` for official repos, `paru` for AUR. No lockfiles or dependency manifests.
- Neovim stack: AstroNvim v6 on lazy.nvim; Lua language server formats nothing (`format.enable = false`); stylua + selene are the intended tooling.
- CLI tools assumed present: `starship`, `zoxide`, `atuin`, `yazi` with `ya`, `fd`, `rg`, `fzf`, `eza`, `bat`, `tmux`, `trash-cli`, `wl-copy` (Yazi `y` keymap is Wayland-only).
- Wayland-oriented desktop: WezTerm enables Wayland, kitty and Yazi keymaps assume it, fontconfig expects `Monaco Nerd Font`, `Symbols Nerd Font`, and `Noto Color Emoji`.
- Environment overrides honored by the installer: `XDG_CONFIG_HOME`, `SSH_HOME`, `DOTFILES_BACKUP`, `FAKEHOME`, `LAZY`.

## Testing & QA

- No tests, CI, Makefile, pre-commit hook, `.editorconfig`, or `.gitignore`. Do not add a test framework unless requested; configs are validated by their applications.
- Minimum verification after edits:
  - Bash: `bash -n install.sh scripts/*.sh src/local/bin/*`; optionally `shellcheck` (only SC2148 for the shebang-less `scripts/`).
  - Fish: `fish -n <file>` for every changed fragment.
  - Lua: `stylua --check` and `selene` from `src/config/nvim`, then launch `nvim`.
  - Assets/binary churn: `git diff --stat`; fonts and `modernz.lua` are large and should not change incidentally.
- There is no dry-run mode. To test the installer safely, override destinations in a scratch environment, e.g. `XDG_CONFIG_HOME=/tmp/dotcfg SSH_HOME=/tmp/dotssh ./install.sh install` (note `~/.local` still resolves from `$HOME`).
- Never validate a config change by editing the installed copy; reinstall from `src/` and inspect the result.
