# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

Personal dotfiles repository for macOS (primary), with Linux and WSL support. Manages shell, editor, terminal multiplexer, and development tool configurations with a focus on modern CLI tools and fzf-based workflows. Follows XDG Base Directory specification where possible.

## Setup Commands

```bash
# New Mac bootstrap - checks Xcode CLT, clones to ~/repos/github.com/ishihama/dotfiles, runs init.sh
curl -fsSL https://raw.githubusercontent.com/ishihama/dotfiles/main/bootstrap.sh | bash

# Initial installation - modular setup with interactive Git configuration
./init.sh

# Dry run (preview changes without applying)
./init.sh --dry-run

# Validate setup
./scripts/validate.sh

# Reload shell
source ~/.zshrc

# Start Neovim (plugins auto-install on first launch)
nvim
```

**Git Configuration**: The setup script will interactively configure Git accounts if `.gitconfig.local` doesn't exist. It automatically generates:
- `~/.gitconfig.local` - includeIf directives for directory-based account switching
- `~/.gitconfig.personal` - Personal account settings (name, email, SSH key)
- `~/.gitconfig.work` - Work account settings (optional)

Repository clones via `gh repo clone` will automatically use the correct Git identity based on directory path.

## Architecture

**Setup Scripts** (Modular Architecture)
- `init.sh` - Main orchestrator (thin wrapper that coordinates setup modules, supports `--dry-run`)
- `scripts/lib/core.sh` - Core utilities (logging, error handling, symlink management, DRY_RUN support)
- `scripts/lib/platform.sh` - Platform detection (macOS/Linux/WSL)
- `scripts/setup/symlinks.sh` - Dotfile symlink management (explicit file lists, XDG-compliant, old symlink cleanup)
- `scripts/setup/homebrew.sh` - Homebrew and package installation
- `scripts/setup/shell.sh` - oh-my-zsh and plugins
- `scripts/setup/git.sh` - **Interactive Git configuration with auto-generation**
- `scripts/setup/claude.sh` - Per-owner Claude Code config dirs (`~/.claude-<owner>/`) for each `~/repos/github.com/<owner>/`
- `scripts/setup/tools.sh` - Additional tools (delta, TPM, mise)
- `scripts/setup/windows_terminal.sh` - WSL only: merges `.config/windows-terminal/settings.json` into Windows Terminal's own `settings.json` with `jq` (backup first, no-op when unchanged), and offers the JetBrainsMono Nerd Font install via winget (the MSI registers the family as `JetBrainsMono NF`, which is what the profile's `font.face` must name)
- `scripts/validate.sh` - Post-setup validation (XDG paths, shell modules, old symlink detection)

**Shell Configuration (Zsh)**
- `.zshrc` - Thin loader (~26 lines) that sources oh-my-zsh and shell modules from `.config/shell/`
- `.config/shell/env.sh` - Environment variables, PATH (Homebrew/Go/Flutter/Android/Rust/Rancher), tool initialization (mise, direnv, zoxide, atuin, starship)
- `.config/shell/aliases.sh` - Modern CLI tool aliases (cat->bat, ls->eza, grep->rg, find->fd, etc.) + lazygit
- `.config/shell/ghq-tmux.sh` - ghq+fzf+tmux integration (Ctrl+G or tmux prefix+g). Inside Rex (`$REX_BLOCK` set, no `$TMUX`) the exec step just `cd`s instead of nesting tmux
- `.config/shell/gwq-tmux.sh` - gwq+fzf+tmux integration (Ctrl+X w or tmux prefix+w) + tmux-session-fzf. Same Rex rule as ghq-tmux.sh
- `.config/shell/gwq-wrapper.sh` - gwq wrapper function (add -i interactive, auto-cd after add)
- `.config/shell/gh-wrapper.sh` - gh CLI auto-switch account based on repos directory (uses `~/.config/gh/account-map`)
- `.config/shell/claude-wrapper.sh` - Claude Code auto-switch account (`CLAUDE_CONFIG_DIR`) based on repos directory (`~/repos/github.com/<owner>/` → `~/.claude-<owner>`)
- `.config/shell/fzf-widgets.sh` - fzf widgets under the `Ctrl+X` prefix: git-branch(Ctrl+X b), file-search(Ctrl+X f), process-kill(Ctrl+X k). History search (Ctrl+R) belongs to atuin (initialized in `env.sh`) and is deliberately not bound here. The widgets live under `Ctrl+X` so the standard zsh emacs keymap keeps `^W`/`^B`/`^F`/`^K`
- `.config/shell/memo.sh` - memo/memo-search functions
- `.config/shell/completions.sh` - setup-completions function for CLI completion generation
- `.config/shell/platform.sh` - OS detection, platform-specific config loading, SDKMAN initialization
- `.config/shell/cheat.sh` - Cheatsheet function (fzf-based keybinding reference)
- `.zshrc.osx` - macOS-specific settings (currently minimal)
- `.zshrc.linux` - Linux-specific (Linuxbrew, xdg-open aliases)
- `.zshrc.wsl` - WSL-specific (drops the xsel `pbcopy` alias so `~/.local/bin/pbcopy` → `.config/shell/bin/wsl/pbcopy` wins; leaves WSLg's `DISPLAY=:0` alone)

**Neovim Configuration**
- `.config/nvim/init.lua` - Entry point, loads config modules
- `.config/nvim/lua/config/options.lua` - Basic settings (encoding, undofile, display, tabs, search)
- `.config/nvim/lua/config/keymaps.lua` - Key bindings (Space as leader, telescope, LSP, window navigation)
- `.config/nvim/lua/config/autocmds.lua` - Auto commands (memo auto-save, yank highlight, etc.)
- `.config/nvim/lua/plugins/init.lua` - lazy.nvim setup
- `.config/nvim/lua/plugins/ui.lua` - catppuccin, lualine, bufferline, gitsigns
- `.config/nvim/lua/plugins/editor.lua` - nvim-tree, telescope, treesitter, which-key
- `.config/nvim/lua/plugins/lsp.lua` - mason, lspconfig, nvim-cmp (TypeScript, Go, Python, Rust, Java, Bash)
- `.config/nvim/lua/plugins/coding.lua` - autopairs, comment, surround

**Other Configs (XDG-compliant)**
- `.config/tmux/tmux.conf` - Prefix is `C-t` (not default `C-b`), vim-style pane navigation (h/j/k/l), vim-style pane resize (H/J/K/L), `|` for vertical split, `-` for horizontal split, mouse enabled, clipboard integration via pbcopy, popup bindings: prefix+g (ghq-tmux), prefix+w (gwq-tmux), prefix+a (Claude status sidebar toggle), status bar shows Claude Code session states (🔔/⚙/✓), CPU (C:) and RAM (M:) usage
- `.config/git/config` - Common settings, default user (INVALID/invalid@example.com for accident prevention), includes `.gitconfig.local`, commit template, delta pager, ghq root (`~/repos`)
- `.config/git/message` - Commit message template with emoji conventions
- `.config/git/ignore` - Global gitignore (.DS_Store, .idea/, .vscode/, etc.)
- `.gitconfig.local` - includeIf directives for multi-account support (NOT git-managed, created per environment)
- `.gitconfig.personal.example` / `.gitconfig.work.example` - Templates for account-specific configs (git-managed templates, actual files are NOT git-managed)
- `.config/mise/config.toml` - mise version manager config (replacement for asdf)
- `.config/starship.toml` - Starship prompt configuration
- `.config/gitmux/config.yml` - gitmux configuration (git status in tmux status bar)
- `.config/atuin/` - Atuin shell history sync config
- `.config/rex/init.lua` - Rex (macOS terminal + multiplexer, used instead of tmux on macOS; macOS-only symlink). Rex-native keybindings mirroring the tmux keys used on Linux/WSL: Cmd+N=new tab, Cmd+W=close pane, Cmd+1-9=tab switch, Cmd+H/J/K/L=pane focus, Cmd+\\/¥=vsplit, Cmd+-=hsplit, and `Cmd+T`/`Ctrl+T` as a key-sequence prefix mirroring tmux prefix bindings (g=ghq_open, w=gwq_open, s/t=session.switch, h/j/k/l, H/J/K/L=resize then `resize` mode, c/x/z/n/p/1-9/|/-/[, a=Activity). Custom actions `ghq_open`/`gwq_open` pick via `rex.ui.pick`, find or `session.create` a session labelled like the tmux session names, then `rex.client.queue("session.select")`. `rex.exec` runs in the Rex server's environment, so the file prepends Homebrew to PATH. Appearance (theme/font) cannot be set from init.lua — it lives in Rex's Settings (see README). Validate with `rex config check <file>`, apply with `rex config reload`, then `rex keymap --json` must report no diagnostics. The `rex __internal session-start` SessionStart hook in `.config/claude/settings.json` was added by `rex skill setup --agent claude`; Rex needs it to resume Claude Code conversations after a restart, and it is a silent no-op where `rex` is not on PATH (Linux/WSL). The skill half goes into `~/.claude-<owner>/skills/rex`, which is per owner, so run `CLAUDE_CONFIG_DIR=~/.claude-<owner> rex skill setup --agent claude` once for each owner dir
- `.config/gwq/config.toml` - gwq configuration (basedir: `~/repos`)
- `.config/lazygit/config.yml` - lazygit custom commands (gh PR integration: list, view, checkout, create, diff)
- `.config/windows-terminal/settings.json` - Partial Windows Terminal config (not symlinked; merged by `scripts/setup/windows_terminal.sh`): default profile "Ubuntu (tmux)" (fixed GUID, `wsl.exe -d <distro> --cd ~ -e <tmux> new-session -A -s main`), Catppuccin Mocha scheme, globals, and `tmuxKeys` (Alt+key → `sendInput` of Ctrl+T + key, the stand-in for the macOS Cmd+key bindings since Win+key is owned by the OS)

**Claude Code Permissions (`.config/claude/settings.json`)**
- `permissions.deny` only constrains the **Read tool**. It does not and cannot stop `cat`, `rg`, `bat`, `head` or `xxd` from reading the same file, and those are all on the allow list. Treat the deny entries as guard rails against accidental reads, not as a security boundary
- Entries that reach arbitrary command execution without a prompt were removed from the allow list: `find`, `env`, `command`, `time`, `make` (`env sh -c …`, `find -exec sh -c …`, `make -f /dev/stdin`). `find` is redundant anyway since `fd` is allowed
- `npm`/`pnpm`/`yarn`/`go`/`cargo`/`deno`/`gh`/`mise` remain allowed and offer equivalent escapes (lifecycle scripts, `go run`, `build.rs`). This is a deliberate trade for daily usability — do not add entries of this class without weighing that
- `defaultMode` is `"auto"`. Whatever the mode (plan included), Bash commands already on the allow list run without a prompt

**Package Management**
- `Brewfile` - Homebrew packages organized by category (Modern CLI tools, Shell & Terminal, Git & GitHub, Languages, Cloud, etc.), casks, Mac App Store apps

## Directory Structure

```
dotfiles/
├── .zshrc                       # Thin loader (~26 lines, sources .config/shell/)
├── .zshrc.{osx,linux,wsl}      # Platform-specific configs
├── .editorconfig                # Editor config ($HOME required, XDG non-compliant)
│
├── .config/
│   ├── shell/                   # Shell modules (sourced by .zshrc)
│   │   ├── env.sh              # Environment variables + PATH + tool init
│   │   ├── aliases.sh          # Modern CLI tool aliases
│   │   ├── ghq-tmux.sh         # ghq+fzf+tmux integration
│   │   ├── gwq-tmux.sh         # gwq+fzf+tmux integration + session-fzf
│   │   ├── gwq-wrapper.sh      # gwq wrapper function
│   │   ├── gh-wrapper.sh       # gh CLI auto account switch
│   │   ├── claude-wrapper.sh   # Claude Code auto account switch
│   │   ├── fzf-widgets.sh      # fzf widgets (history/branch/file/kill)
│   │   ├── memo.sh             # memo functions
│   │   ├── completions.sh      # CLI completion generation
│   │   ├── platform.sh         # OS detection + SDKMAN
│   │   ├── cheat.sh            # Cheatsheet function
│   │   └── bin/                # Standalone scripts for tmux popup
│   │       ├── ghq-tmux-popup  # ghq popup (no interactive shell)
│   │       ├── gwq-tmux-popup  # gwq popup (no interactive shell)
│   │       ├── tmux-session-fzf-popup  # session switcher popup
│   │       ├── claude-sidebar-toggle   # Claude status sidebar toggle (prefix+a)
│   │       └── wsl/pbcopy      # UTF-8→UTF-16LE→clip.exe (WSL only, linked to ~/.local/bin)
│   ├── git/                     # Git configuration (XDG native)
│   │   ├── config              # Main git config
│   │   ├── message             # Commit message template
│   │   └── ignore              # Global gitignore
│   ├── tmux/                    # tmux configuration (XDG native since 3.2+)
│   │   └── tmux.conf
│   ├── mise/                    # mise version manager (XDG native)
│   │   └── config.toml
│   ├── gitmux/                  # gitmux (git status in tmux)
│   │   └── config.yml
│   ├── starship.toml            # Starship prompt (XDG native)
│   ├── nvim/                    # Neovim (already modular)
│   ├── atuin/                   # Atuin shell history
│   ├── rex/                     # Rex terminal (init.lua, macOS only)
│   ├── gwq/                     # gwq worktree manager
│   ├── windows-terminal/        # Windows Terminal partial config (merged on WSL)
│   ├── lazygit/                 # lazygit configuration
│   │   └── config.yml
│   └── claude/                  # Claude Code settings (hooks: state tracking, bin: claude-status)
│
├── Brewfile                     # Homebrew packages (categorized)
├── init.sh                      # Setup orchestrator (--dry-run support)
├── .gitconfig.personal.example  # Git account template
├── .gitconfig.work.example      # Git account template
├── CLAUDE.md
├── README.md
├── .gitignore
│
└── scripts/
    ├── lib/
    │   ├── core.sh              # Logging, error handling, DRY_RUN support
    │   └── platform.sh          # Platform detection
    ├── setup/
    │   ├── symlinks.sh          # Explicit file list + XDG dirs + old symlink cleanup
    │   ├── homebrew.sh
    │   ├── shell.sh
    │   ├── git.sh
    │   ├── claude.sh
    │   ├── tools.sh
    │   └── windows_terminal.sh
    └── validate.sh              # XDG paths + shell modules + old symlink detection
```

**Note**: Files created during setup (NOT in git):
- `~/.gitconfig.local` - Generated by `scripts/setup/git.sh`
- `~/.gitconfig.personal` - Generated by `scripts/setup/git.sh`
- `~/.gitconfig.work` - Generated by `scripts/setup/git.sh` (optional)
- `~/.config/gh/account-map` - Generated by `scripts/setup/git.sh` (gh CLI account mapping)
- `~/.claude-<owner>/` - Created by `scripts/setup/claude.sh` or on first `claude` run (per-owner Claude Code config dirs)

## Key Workflows

**ghq + fzf + tmux (`Ctrl+G` or tmux prefix+g)**
- Selects repository from ghq list with fzf preview (README.md or git log)
- Creates/attaches tmux session named `{owner}-{repo}` (dots replaced with dashes)
- Behavior differs inside/outside tmux (switch-client vs attach-session)
- Defined in `.config/shell/ghq-tmux.sh`

**gwq + fzf + tmux (`Ctrl+X w` or tmux prefix+w)**
- Selects worktree from gwq list with fzf preview (git log)
- Creates/attaches tmux session named `{repo}-{branch}` (dots and slashes replaced with dashes)
- Enables parallel development across branches with separate Claude Code instances
- Defined in `.config/shell/gwq-tmux.sh`

**Claude Code Status Display (herdr-style, `prefix+a`)**
- Claude Code hooks (`.config/claude/hooks/update-state.sh`) record each session's state (working/waiting/idle) plus its tmux session/window/pane to `~/.local/state/claude/sessions/*.json`. Dialog approvals (plan/permission) have no hook event of their own, so a PostToolUse hook (`tool_use`) flips waiting back to working when the first tool runs after approval. That hook fires on *every* tool call, so it exits before taking the state lock when the session is already `working` — keep that early return if you touch it
- `.config/claude/bin/claude-status` renders the state: `bar` (status-right counts, refreshed instantly via `tmux refresh-client -S` from the hook), `watch` (sidebar pane loop), `sessions` (per-tmux-session glyphs for fzf), `jump` (switch to highest-priority session)
- `prefix+a` toggles a sidebar pane (`.config/shell/bin/claude-sidebar-toggle`) listing all Claude sessions with state glyph (🔔 waiting for input / ⚙ working / ✓ idle), age, `window.pane` location (distinguishes multiple Claude instances inside one tmux session), and last prompt (what the task is; waiting sessions also show the notification message, idle sessions show Claude's final reply extracted from the transcript); keys `1-9` jump to that session's pane (the sidebar closes itself after a jump), `i`+digit opens a detail popup (cwd, branch, first/last prompt, recent conversation from the transcript), `q` closes it. When the last prompt is short (e.g. "続けて", <16 chars) the session's first prompt is shown instead
- `prefix+u` jumps to the highest-priority Claude session (waiting > working > idle). Target client resolution: (1) a client already attached to the target session → switch the current client; (2) a client showing another session of the same worktree (`git rev-parse --show-toplevel` match) → switch that client to the target session (supports multiple tmux sessions per worktree); (3) otherwise switch the current client. It never raises OS windows; on macOS (no tmux), Rex's Activity (`P a`) shows Claude Code state instead
- `tmux-session-fzf` (prefix+s) shows the same glyphs next to session names
- The Notification hook also posts to macOS Notification Center (injection-safe via `osascript` argv; disable with `CLAUDE_NOTIFY_DISABLED=1`)
- Stale state files (>24h) and orphaned `*.json.tmp.*` are cleaned automatically, rate-limited to once per hour via `.last-cleanup`; state detection is hook-based (exact), unlike herdr's screen-scraping heuristics
- State writes are serialized with a directory lock and promoted only after `jq -e .` accepts the result, so concurrent hooks cannot lose an update or install a half-written document. A file that is nonetheless unparsable is moved aside as `*.json.broken` rather than blanking the display for every session
- `~/.local/state/claude/sessions/` is created 700 and its files 600: they hold `cwd` and prompt text
- Values read back from state files are treated as untrusted: `updated_at` is integer-checked before arithmetic

**Windows Terminal (WSL)**
- Windows Terminal owns its `settings.json` (rewritten from the GUI) and cannot read a symlink into `\\wsl$`, so it is merged, never linked. Only dotfiles-owned entries are replaced: the profile by GUID, the scheme by name, actions/keybindings whose `id` starts with `User.dotfiles.`, plus any user keybinding on the same `keys`. Everything else is kept
- `%LOCALAPPDATA%` is resolved via PowerShell with UTF-8 output: `cmd.exe` prints in CP932 and garbles a Japanese user name
- tmux is resolved with `command -v tmux` at setup time because `wsl.exe -e` skips the login shell (no Linuxbrew on PATH); tmux then starts login zsh for each pane
- Windows Terminal rewrites `settings.json` on every load: it reorders actions/keybindings, serializes keys its own way (`vk(220)` comes back as `alt+\\`) and migrates renamed keys (`confirmCloseAllTabs` → `warning.confirmCloseAllTabs`). Write the partial config in the form WT writes back, and compare actions/keybindings order-insensitively, or every re-run reports a change
- A settings.json with comments cannot be parsed by `jq`; the module warns and skips instead of rewriting it

**Modern CLI Tool Aliases**
- All defined in `.config/shell/aliases.sh` - traditional commands aliased to modern alternatives (cat->bat, ls->eza, grep->rg, find->fd, ps->procs, du->dust, df->duf, sed->sd, top->btop, http->xh, vi/vim->nvim)
- Guarded with `[[ -o interactive ]] || return 0` at the top — non-interactive shells (Claude Code's Bash tool, CI scripts) see the real commands, so `grep -P`, `find -name`, `ps aux` etc. behave as documented
- Important: SDKMAN init in `.config/shell/platform.sh` temporarily unaliases `find` to avoid conflicts, then restores it

## Git Commit Conventions

From `.config/git/message`, use emoji prefixes:
- `:tada:` - Initial commit
- `:bookmark:` - Version tag
- `:sparkles:` - New feature
- `:bug:` - Bug fix
- `:recycle:` - Refactoring
- `:books:` - Documentation (use `:memo:` for README changes)
- `:art:` - Design/UI/UX
- `:horse:` - Performance
- `:wrench:` - Tooling
- `:rotating_light:` - Tests
- `:hankey:` - Deprecation
- `:wastebasket:` - Removal
- `:construction:` - WIP

Note: The existing commit history uses `:memo:` for documentation, not `:books:`.

## Development Notes

**XDG Base Directory Compliance**
- Git, tmux (3.2+), mise, starship, gitmux all read from `$XDG_CONFIG_HOME` natively
- No symlinks needed to `$HOME` for these tools - they find config in `~/.config/` automatically
- `.editorconfig` remains in `$HOME` (XDG not supported)
- Shell modules are sourced via explicit paths in `.zshrc`

**Modular Setup Architecture**
- `init.sh` is a thin orchestrator that loads libraries and executes setup modules
- Each setup module (`scripts/setup/*.sh`) is idempotent and can be run independently
- Core utilities (`scripts/lib/core.sh`) provide logging, error handling, symlink management, and DRY_RUN support
- Platform detection (`scripts/lib/platform.sh`) handles macOS/Linux/WSL differences
- Validation script (`scripts/validate.sh`) checks setup completeness including XDG paths and shell modules
- `init.sh --dry-run` previews changes without modifying the filesystem. Every side effect must go through `run_cmd` or an `is_dry_run` guard in `scripts/lib/core.sh`; modules that cannot be meaningfully previewed (Homebrew, oh-my-zsh, the interactive Git setup, tool downloads) return early and print what they would have done. Regression test: run it against a throwaway `HOME` containing a real config directory and confirm the directory survives

**Symlink Management**
- `scripts/lib/core.sh` contains `safe_symlink()` function that backs up existing files with timestamp
- `scripts/setup/symlinks.sh` uses explicit file lists (not glob/find) for safety
- Symlinks root dotfiles to `$HOME` and `.config/` subdirectories to `$HOME/.config/`
- Automatically cleans up old pre-XDG symlinks (`~/.gitconfig`, `~/.tmux.conf`, etc.)

**Platform Detection**
- `scripts/lib/platform.sh` detects OS via `uname` and provides helper functions
- `.config/shell/platform.sh` sources platform-specific config based on OS type
- macOS is the primary platform; common functions are in shell modules (not `.zshrc.osx`)

**Shell Module Organization**
- All shell functionality extracted from `.zshrc` into `.config/shell/` modules
- `.zshrc` is a ~26-line loader that sources oh-my-zsh and all shell modules
- Each module is self-contained with its own functions and keybindings
- Module load order matters: `env.sh` first (PATH/tools), `platform.sh` last (SDKMAN needs aliases)
- ZLE widgets (`zle -N`, `bindkey`) and `aliases.sh` are guarded with `[[ -o interactive ]]` so modules can be sourced from non-interactive scripts (e.g. Claude Code's Bash tool) without side effects

**tmux Popup Optimization**
- tmux popup bindings (prefix+g/w/s) use standalone scripts in `.config/shell/bin/` instead of `zsh -ic`
- This avoids loading the full `.zshrc` by sourcing only the needed shell module (measured startup is ~0.25s; the popup path stays well under that)
- Each popup script sets minimal PATH and sources the relevant module directly
- Shell functions are defined outside the interactive guard so popup scripts can use them

**Git Multi-Account Configuration**
- **Auto-generation**: `scripts/setup/git.sh` interactively creates Git configs on first run
- Uses `includeIf` to automatically switch user info and SSH keys based on directory path
- `.config/git/config` - Common settings + default INVALID user (accident prevention) + includes `.gitconfig.local`
- `.gitconfig.local` - Contains `includeIf` directives (NOT git-managed, auto-generated by setup script)
- `.gitconfig.personal` / `.gitconfig.work` - Account-specific configs (NOT git-managed, auto-generated by setup script)
- `.gitconfig.personal.example` / `.gitconfig.work.example` - Templates provided in repo (git-managed, for reference only)
- Directory structure: `~/repos/github.com/{username}/` uses personal config, `~/repos/github.com/{org}/` uses work config
- All repository remote URLs should use `git@github.com:` (not `git@github-personal:` or `git@github-work:`)
- SSH key switching happens via `core.sshCommand` in the includeIf configs
- Setup script checks for SSH keys; if missing, it offers to generate them (ssh-keygen) and register them to GitHub (gh ssh-key add, with gh auth login / scope-refresh fallbacks). This also runs on re-runs when Git config already exists but keys are missing
- **gh CLI auto-switch**: `.config/shell/gh-wrapper.sh` wraps `gh` to auto-set `GH_TOKEN` based on `~/repos/github.com/{owner}/` directory
- `~/.config/gh/account-map` maps directory owners to gh usernames (auto-generated by `scripts/setup/git.sh`, NOT git-managed)
- When owner matches gh username (e.g. personal), no mapping entry needed (falls back to owner name)
- When owner differs from gh username (e.g. work org), the map provides the translation
- **Claude Code auto-switch**: `.config/shell/claude-wrapper.sh` wraps `claude` to set `CLAUDE_CONFIG_DIR=~/.claude-<owner>` inside `~/repos/github.com/<owner>/` — the config dir name always equals the owner directory name, with no mapping file. gwq worktrees (`~/repos/github.com/{owner}/{repo}@{branch}`) sit under the same owner directory, so they follow the canonical checkout automatically. Outside `~/repos/github.com/<owner>/`, Claude Code's own `~/.claude` is used. An explicitly set `CLAUDE_CONFIG_DIR` is left alone
- If `~/.claude-<owner>` does not exist yet, the wrapper creates it with the shared `settings.json`/`CLAUDE.md` links, so a new owner starts with a fresh config (run `/login` once). `scripts/setup/claude.sh` pre-creates the same dirs for every existing owner directory. Login, history, project memory, org-synced `skills/`, plugins and user-scope MCP (`.claude.json`) stay per owner
- Claude status tracking is unaffected: hooks use `$HOME/.config/claude/...` paths and state lives in `~/.local/state/claude/`, independent of `CLAUDE_CONFIG_DIR`
- **IMPORTANT**: Never commit personal information (names, emails, org names) to the dotfiles repo - only use templates with placeholders

**Neovim Key Bindings**
- `Space` - Leader key
- `Space+e` - Toggle file tree (nvim-tree)
- `Space+ff` - Find files (telescope)
- `Space+fg` - Grep search (telescope)
- `gd` - Go to definition
- `gr` - References
- `K` - Hover info
- `Space+ca` - Code action
- `Space+rn` - Rename
- `gcc` - Toggle line comment
- `Tab/Shift+Tab` - Window navigation
