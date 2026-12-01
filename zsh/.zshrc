# User scripts and mise live in ~/.local/bin
export PATH="$HOME/.local/bin:$PATH"

# Activate mise early so CLI tools (fzf, starship, neovim, etc.) are on PATH
if command -v mise >/dev/null 2>&1; then
    eval "$(mise activate zsh)"
fi

# --------------------------------------------------------------------------------
# Plugins
# --------------------------------------------------------------------------------
if [[ -f "$HOME/.antidote/antidote.zsh" ]]; then
    source "$HOME/.antidote/antidote.zsh"
    # Actual plugins are found in .zsh_plugins.txt, this will initialize them.
    antidote load
fi

# --------------------------------------------------------------------------------
# Plugin Settings
# --------------------------------------------------------------------------------
# Set up fzf key bindings and fuzzy completion.
if command -v fzf >/dev/null 2>&1; then
    source <(fzf --zsh)
fi

# Initialize starship prompt once per shell process (using a non-exported shell variable
# so nested shells like Neovim :terminal still init starship, while repeated
# `source ~/.zshrc` never recursively wraps `starship_zle-keymap-select-wrapped`).
if command -v starship >/dev/null 2>&1 && [[ -z "${_STARSHIP_INIT_DONE:-}" ]]; then
    _STARSHIP_INIT_DONE=1
    eval "$(starship init zsh)"
fi

# --------------------------------------------------------------------------------
# Aliases
# --------------------------------------------------------------------------------
# Snacks Explorer style `ls` wrapper around `eza`:
# Keeps folder icons colored (ANSI slot 11 -> steel-blue) and resets folder names to Default ink.
unalias ls 2>/dev/null
function ls() {
    if ! command -v eza >/dev/null 2>&1; then
        command ls "$@"
        return
    fi

    if [[ ! -t 1 ]]; then
        command eza --icons=never --color=never "$@"
        return
    fi

    local -a layout_args=(--grid)
    local -a eza_args=()
    local seen_ddash=0
    local arg
    for arg in "$@"; do
        if (( seen_ddash )); then
            eza_args+=("$arg")
            continue
        fi
        case "$arg" in
            --)
                seen_ddash=1
                eza_args+=("$arg")
                continue
                ;;
            --depth)
                eza_args+=(--level)
                continue
                ;;
            --depth=*)
                eza_args+=("--level=${arg#--depth=}")
                continue
                ;;
        esac
        eza_args+=("$arg")
        case "$arg" in
            --long|--tree|--oneline|--grid|--across)
                layout_args=()
                ;;
            --*) ;;
            -*[lT1Gx]*)
                layout_args=()
                ;;
        esac
    done

    command eza \
        --icons=always \
        --color=always \
        --time-style=relative \
        --sort=modified \
        --reverse \
        --width="${COLUMNS:-80}" \
        "${layout_args[@]}" \
        "${eza_args[@]}" \
        | perl -CSD -pe 's/\e\[93m[^\x00-\x7f]\S*\s+\K/\e[39m/g'
    return $pipestatus[1]
}
alias la="ls -a"
alias ll="ls -la"
alias lt="ls --tree"
alias lta="ls -a --tree"
alias lsa="ls --long --header"
alias cat="bat"
alias catp="bat --plain"
alias xcode="open -a Xcode"
alias godot="/Applications/Godot.app/Contents/MacOS/Godot"
alias v="nvim"
alias vv="nvim ."
alias venv='source .venv/bin/activate'
alias btm="btm -b"
alias top="btm"
alias htop="btm"

# --------------------------------------------------------------------------------
# Exports
# --------------------------------------------------------------------------------
# Distilled ANSI 0-15 `LS_COLORS` matching `dusk-distilled` & `dusk-dawn`:
# Directories use slot 11 (`93` -> Snacks steel-blue);
# regular files stay plain fg (Nerd Font icons identify file types).
# Executables are green, symlinks teal, secrets crimson, and lock/db artifacts grey.
_build_ls_colors() {
    local dir="93"
    local exec="32"
    local link="36"
    local secret="31"
    local muted="90"

    local entries=(
        "ow=0" "tw=0"
        "di=$dir" "ex=$exec" "ln=$link"
        "*.env=$secret" "*.p8=$secret" "*.pem=$secret" "*.key=$secret"
        "*.lock=$muted" "package-lock.json=$muted" "Pipfile.lock=$muted"
        "*.sqlite=$muted" "*.sqlite-wal=$muted" "*.sqlite-shm=$muted" "*.db=$muted"
    )
    print -r -- "${(j.:.)entries}"
}
export LS_COLORS="$(_build_ls_colors)"
unset -f _build_ls_colors
export EDITOR="nvim"
export BAT_THEME="ansi"
export EZA_CONFIG_DIR="$HOME/.config/eza"
export EZA_ICON_SPACING=2
export WEZTERM_CONFIG_FILE="$HOME/.config/wezterm/wezterm.lua"

if [[ -d "/Library/Java/JavaVirtualMachines/zulu-17.jdk/Contents/Home" ]]; then
    export JAVA_HOME="/Library/Java/JavaVirtualMachines/zulu-17.jdk/Contents/Home"
fi

# Tree preview for fzf (ignores noisy build/cache folders)
export FZF_EZA_IGNORES=".venv|__pycache__|*.pyc|*.cpython*|.vscode|.pytest_cache|.git"
export FZF_EZA_PREVIEW="eza --color=always --icons=always --all --tree --level=3 --ignore-glob '$FZF_EZA_IGNORES'"

export FZF_LIST_DIRECTORIES="fd --type d --hidden --exclude .git"
export FZF_LIST_FILES="fd --type f --hidden --exclude .git"

export FZF_CTRL_T_COMMAND=$FZF_LIST_FILES
export FZF_CTRL_T_OPTS="--preview 'bat -n -r :100 --color=always {}'"

# The filetree is much flatter so we can do preview 30%
export FZF_ALT_C_COMMAND=$FZF_LIST_DIRECTORIES
export FZF_ALT_C_OPTS="
 --preview \"$FZF_EZA_PREVIEW {} | perl -CSD -pe 's/\\e\\[93m[^\\x00-\\x7f]\\S*\\s+\\K/\\e[39m/g'\"
 --preview-window 'right,30%'"

# Arguments for searching in history
export FZF_CTRL_R_OPTS="
 --prompt 'command >'
 --preview ''
 --color header:italic"

# This Env var what is actually read by fzf
export FZF_DEFAULT_COMMAND=$FZF_LIST_DIRECTORIES

# Default arguments for FZF.
export FZF_DEFAULT_OPTS="
 --style full
 --pointer '○'
 --marker '⏺'
 --height 100%
 --preview \"$FZF_EZA_PREVIEW {} | perl -CSD -pe 's/\\e\\[93m[^\\x00-\\x7f]\\S*\\s+\\K/\\e[39m/g'\"
 --preview-window 'right,50%'
 --layout reverse-list
 --info inline
 --multi
 --bind 'result:transform-list-label:\
    if [[ -z \$FZF_QUERY ]]; then \
        echo \" \$FZF_MATCH_COUNT items \"; \
    else \
        echo \" \$FZF_MATCH_COUNT matches for [\$FZF_QUERY] \"; \
    fi'
 --bind 'ctrl-p:toggle-preview'
 --bind 'ctrl-y:execute-silent(echo -n {2..} | pbcopy)'
 --color=16
 --color bg:-1,fg:-1,hl:3
 --color bg+:0,fg+:-1,hl+:3
 --color pointer:1,marker:2,info:4
 --color border:8,gutter:-1
 --color header:italic"

# --------------------------------------------------------------------------------
# Functions
# --------------------------------------------------------------------------------
# Our fzf wrapper that allows cd and opening files in editor
function ff() {
    local selection=$(fzf -i)
    [[ -z "$selection" ]] && return 0

    if [[ -d "$selection" ]]; then
        cd "$selection"
    else
        "$EDITOR" "$selection"
    fi
}

# Copy a starter mise.toml template into the current project directory
function misei() {
    local templates_dir="$HOME/.config/mise/templates"
    if [[ $# -eq 0 || "$1" == "-l" || "$1" == "--list" ]]; then
        echo "Usage: mise-init <template>"
        echo "Available templates:"
        for template_file in "$templates_dir"/*.toml(N); do
            echo "  $(basename "$template_file" .toml)"
        done
        return 0
    fi

    local template_path="$templates_dir/$1.toml"
    if [[ ! -f "$template_path" ]]; then
        echo "Error: template '$1' not found in $templates_dir" >&2
        return 1
    fi

    if [[ -e "./mise.toml" ]]; then
        echo "Error: ./mise.toml already exists in $(pwd)" >&2
        return 1
    fi

    cp "$template_path" "./mise.toml"
    echo "Created ./mise.toml from '$1' template."
    echo "Review versions, then run: mise trust && mise install"
}

help() {
    print -P "%B%F{cyan}######################## Shell Help ########################%F%B"
    print -P "%B%F{blue}Files%f%b"
    print "  ff              FZF picker for cd/open"
    print "  ls              eza (relative dates, icons, newest first)"
    print "  la ll lt lsa    eza variants (all)(long)(tree)(long+header)"
    print "  zmv             regex file moves (-n dryrun) (-i interactive)"
    print ""
    print -P "%B%F{red}Editors/Viewers%f%b"
    print "  cat         bat"
    print "  catp        bat --plain"
    print "  <C-xC-e>    edit current command in \$EDITOR"
    print "  <C-xu>      undo command-line edit"
    print ""
    print -P "%B%F{green}FZF%f%b"
    print "  <ALT-c> directories"
    print "  <C-t> files"
    print "  <C-p> toggle preview"
    print "  <C-y> copy"
    print ""
    print -P "%B%F{green}Other%f%b"
    print "  misei           copy a project mise.toml template (--list to view)"
    print "  venv            activate python .venv"
    print ""
}

# --------------------------------------------------------------------------------
# Miscellaneous Tool Paths
# --------------------------------------------------------------------------------
# Bun
if [[ -d "$HOME/.bun" ]]; then
    export BUN_INSTALL="$HOME/.bun"
    export PATH="$BUN_INSTALL/bin:$PATH"
    [[ -s "$HOME/.bun/_bun" ]] && source "$HOME/.bun/_bun"
fi

# Nimble binaries (e.g. nimlangserver)
export PATH="$HOME/.nimble/bin:$PATH"

# Android SDK (if installed)
if [[ -d "$HOME/Library/Android/sdk" ]]; then
    export ANDROID_HOME="$HOME/Library/Android/sdk"
    export PATH="$PATH:$ANDROID_HOME/emulator:$ANDROID_HOME/platform-tools"
fi

# --------------------------------------------------------------------------------
# ZSH Setup
# --------------------------------------------------------------------------------
autoload -U edit-command-line
zle -N edit-command-line
bindkey '^x^e' edit-command-line

# zsh undo is bound to <C-xu>

# This allows regex file moves
autoload zmv

# Run functions on directory change.
chpwd() {
    ls
}

# Allows local overrides for zshrc.
if [[ -f "$HOME/.zshrc.local" ]]; then
    source "$HOME/.zshrc.local"
fi
