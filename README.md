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
- `lsd` — `lsd` colors and layout

Note: `vscode/` is kept for reference and is not linked by `bootstrap.sh`.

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

Per-project tool versions and virtualenvs belong in a local `mise.toml` inside each
repo (paranoid mode requires `mise trust` once per new config). Starter templates live
in `mise/.config/mise/templates/`:

```bash
mise-init --list       # list available project templates
mise-init python       # copy python.toml -> ./mise.toml
```

Optional external LSPs outside `mise`:
- Nim: `nimble install nimlangserver` (uses `mise`-managed `nim`/`nimble`)
- Kotlin: JetBrains `kotlin-lsp` release binary placed on `$PATH`

### Neovim (`vim.pack` & Native LSP)

- `:PackUpdate` — review and apply plugin updates (tracked in `nvim-pack-lock.json`)
- `:PackClean` — delete inactive plugins from disk
- `:LspCheck` — verify which auto-discovered `lsp/*.lua` binaries are on `$PATH`
