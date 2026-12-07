#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.dotfiles}"
PACKAGES=(zsh mise nvim wezterm starship eza agents)
OS="$(uname -s)"

log() {
    printf '\n==> %s\n' "$1"
}

have() {
    command -v "$1" >/dev/null 2>&1
}

install_stow_script() {
    log "Installing stow.sh to $HOME/.local/bin/stow"
    mkdir -p "$HOME/.local/bin"
    ln -sfn "$DOTFILES_DIR/stow.sh" "$HOME/.local/bin/stow"
}

link_dotfiles() {
    log "Stowing dotfiles packages: ${PACKAGES[*]}"
    "$DOTFILES_DIR/stow.sh" "${PACKAGES[@]}"
}

install_linux_prerequisites() {
    log "Installing apt prerequisites"
    sudo apt-get update
    sudo apt-get install -y \
        build-essential curl file fontconfig git gnupg unzip zsh

    if [[ "$SHELL" != */zsh ]]; then
        log "Setting zsh as the default shell"
        sudo chsh -s /usr/bin/zsh "$USER"
    fi
}

install_antidote() {
    local antidote_dir="$HOME/.antidote"
    if [[ -d "$antidote_dir" ]]; then
        log "antidote already installed at $antidote_dir"
        return 0
    fi

    log "Cloning antidote into $antidote_dir"
    git clone --depth=1 https://github.com/mattmc3/antidote.git "$antidote_dir"
}

install_mise_and_tools() {
    export PATH="$HOME/.local/bin:$PATH"

    if ! have mise; then
        log "Installing mise into $HOME/.local/bin"
        curl -fsSL https://mise.run | sh
    fi

    log "Trusting and installing global mise tools"
    mise trust "$HOME/.config/mise/config.toml"
    if [[ -f "$HOME/.config/mise/mise.lock" ]]; then
        mise install --locked
    else
        mise install
    fi
}

install_maple_font() {
    local font_dir
    if [[ "$OS" == "Darwin" ]]; then
        font_dir="$HOME/Library/Fonts"
    else
        font_dir="$HOME/.local/share/fonts"
    fi

    if compgen -G "$font_dir/MapleMono-NF*" >/dev/null 2>&1; then
        log "Maple Mono NF already installed in $font_dir"
        return 0
    fi

    log "Downloading Maple Mono NF into $font_dir"
    local temp_dir
    temp_dir="$(mktemp -d)"
    trap 'rm -rf "$temp_dir"' RETURN

    curl -fsSL \
        "https://github.com/subframe7536/maple-font/releases/latest/download/MapleMono-NF.zip" \
        -o "$temp_dir/MapleMono-NF.zip"
    mkdir -p "$font_dir"
    unzip -qo "$temp_dir/MapleMono-NF.zip" -d "$font_dir"

    if [[ "$OS" == "Linux" ]] && have fc-cache; then
        fc-cache -f "$font_dir"
    fi
}

install_macos_wezterm() {
    if [[ ! -d "/Applications/WezTerm.app" ]]; then
        log "Downloading WezTerm nightly into /Applications"
        local temp_dir
        temp_dir="$(mktemp -d)"
        trap 'rm -rf "$temp_dir"' RETURN

        curl -fsSL \
            "https://github.com/wezterm/wezterm/releases/download/nightly/WezTerm-macos-nightly.zip" \
            -o "$temp_dir/WezTerm.zip"
        unzip -qo "$temp_dir/WezTerm.zip" -d "$temp_dir"
        mv "$temp_dir"/WezTerm-macos-*/WezTerm.app /Applications/WezTerm.app
    else
        log "WezTerm already installed in /Applications"
    fi

    # Expose `wezterm` CLI on PATH (needed by smart-splits.nvim without Homebrew cask)
    mkdir -p "$HOME/.local/bin"
    ln -sfn "/Applications/WezTerm.app/Contents/MacOS/wezterm" "$HOME/.local/bin/wezterm"
}

install_linux_wezterm() {
    if have wezterm; then
        log "WezTerm already installed"
        return 0
    fi

    log "Installing WezTerm nightly from the WezTerm apt repository"
    curl -fsSL https://apt.fury.io/wez/gpg.key \
        | sudo gpg --yes --dearmor -o /usr/share/keyrings/wezterm-fury.gpg
    echo 'deb [signed-by=/usr/share/keyrings/wezterm-fury.gpg] https://apt.fury.io/wez/ * *' \
        | sudo tee /etc/apt/sources.list.d/wezterm.list >/dev/null
    sudo chmod 644 /usr/share/keyrings/wezterm-fury.gpg
    sudo apt-get update
    sudo apt-get install -y wezterm-nightly
}

if [[ "$OS" == "Linux" ]]; then
    install_linux_prerequisites
fi

install_stow_script
link_dotfiles
install_antidote
install_mise_and_tools
install_maple_font

if [[ "$OS" == "Darwin" ]]; then
    install_macos_wezterm
elif [[ "$OS" == "Linux" && -n "${XDG_CURRENT_DESKTOP:-}" ]]; then
    install_linux_wezterm
else
    log "No desktop session found, skipping WezTerm"
fi

log "Bootstrap complete"
echo "Open a new shell or run: exec zsh"
