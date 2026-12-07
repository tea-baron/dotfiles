# Dotfiles

macOS and Ubuntu dotfiles with zero Homebrew or GNU Stow dependencies. CLI tools,
runtimes, formatters, and LSP servers are managed declaratively via `mise`.

## Structure

Each top-level folder mirrors its target location under `$HOME`:

- `zsh` — shell config and antidote plugin list
- `nvim` — Neovim 0.12 config (native `vim.pack`, native LSP, `dusk` theme)
- `mise` — global CLI tools, runtimes, formatters, LSP servers, and lockfiles
- `wezterm` — WezTerm terminal config
- `starship` — Starship prompt config
- `eza` — `eza` ANSI theme (Snacks Explorer style)
- `agents` — shared global agent instructions and style guides (Gemini/Antigravity, Codex, Claude, omp)

## Requirements

### macOS

- Xcode Command Line Tools (`xcode-select --install`, provides `git`, `clangd`)
- Full Xcode (optional, provides `sourcekit-lsp` for Swift)

### Ubuntu

- `sudo apt install git` (the bootstrap script installs remaining prerequisites)

## Usage

```bash
git clone git@github.com:agrin96/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./bootstrap.sh
```

`bootstrap.sh` installs `./stow.sh` to `~/.local/bin/stow`, stows all packages into
`$HOME`, clones `antidote`, installs `mise` and every tool in
`mise/.config/mise/config.toml`, downloads Maple Mono NF, and installs WezTerm nightly.

## Day-to-Day Management

### Dotfiles (`stow.sh`)

```bash
stow <package>         # link a package into $HOME
stow -n <package>      # dry-run preview
stow -D <package>      # unlink a package
```

### Tools & Runtimes (`mise`)

```bash
mise install           # install tools from global or project mise.toml
mise upgrade           # upgrade tools interactively
mise lock --global     # refresh mise.lock & locks/ checksums after changes
```

Per-project tool versions, env vars, and tasks belong in a local `mise.toml` inside each
repo (configs under `~` are auto-trusted; `paranoid` still enforces plugin & supply-chain
provenance checks on installs). Starter templates live in `mise/.config/mise/templates/`:

```bash
misei                  # interactive fuzzy picker (Tab = multi-select, live preview)
misei --list           # print colored template table
misei mobile rust      # chain multiple templates into one ./mise.toml
misei --add media      # merge template(s) into an existing ./mise.toml
misei --remove media   # strip template(s) from an existing ./mise.toml
```

Optional external LSPs outside `mise`:
- Nim: `nimble install nimlangserver` (uses `mise`-managed `nim`/`nimble`)
- Kotlin: JetBrains `kotlin-lsp` release binary placed on `$PATH`

### Neovim (`vim.pack` & Native LSP)

- `:PackUpdate` — review and apply plugin updates (tracked in `nvim-pack-lock.json`)
- `:PackClean` — delete inactive plugins from disk
- `:LspCheck` — verify which auto-discovered `lsp/*.lua` binaries are on `$PATH`
