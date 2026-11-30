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

# Initialize starship prompt usage.
if command -v starship >/dev/null 2>&1; then
    eval "$(starship init zsh)"
fi

# --------------------------------------------------------------------------------
# Aliases
# --------------------------------------------------------------------------------
alias ls="lsd"
alias la="ls -a"
alias ll="ls -la"
alias lt="ls --tree"
alias lta="ls -a --tree"
alias lsa="lsd --long --header"
alias cat="bat"
alias catp="bat --plain"
alias xcode="open -a Xcode"
alias godot="/Applications/Godot.app/Contents/MacOS/Godot"
alias v="nvim"
alias vv="nvim ."
alias venv='source .venv/bin/activate'
alias btm="btm -b"
alias htop="btm -b"

# --------------------------------------------------------------------------------
# Exports
# --------------------------------------------------------------------------------
# Pastel per-extension colors for `lsd` matching Neovim's `mini.icons` palette
_build_ls_colors() {
    local yellow="38;2;239;208;137"
    local purple="38;2;190;152;224"
    local blue="38;2;124;170;217"
    local green="38;2;156;209;160"
    local cyan="38;2;147;199;194"
    local peach="38;2;242;170;126"
    local coral="38;2;226;125;135"
    local grey="38;2;142;147;159"

    local entries=(
        "ow=0" "tw=0"
        "di=$yellow" "ex=$purple" "ln=$cyan"
        "*.py=$blue" "*.pyi=$blue"
        "*.lua=$purple"
        "*.ts=$blue" "*.tsx=$blue" "*.js=$yellow" "*.jsx=$yellow" "*.svelte=$peach"
        "*.c=$blue" "*.h=$blue" "*.swift=$peach" "*.kt=$purple" "*.kts=$purple" "*.nim=$yellow"
        "*.toml=$cyan" "*.yaml=$cyan" "*.yml=$cyan" "*.json=$cyan" "*.jsonc=$cyan"
        "*.md=$green" "*.txt=$green"
        "*.sh=$green" "*.zsh=$green" "*.bash=$green"
        "*.env=$coral" "*.p8=$coral" "*.pem=$coral" "*.key=$coral"
        "*.sqlite=$grey" "*.sqlite-wal=$grey" "*.sqlite-shm=$grey" "*.db=$grey" "*.lock=$grey"
    )
    print -r -- "${(j.:.)entries}"
}
export LS_COLORS="$(_build_ls_colors)"
unset -f _build_ls_colors
export EDITOR="nvim"
export WEZTERM_CONFIG_FILE="$HOME/.config/wezterm/wezterm.lua"

if [[ -d "/Library/Java/JavaVirtualMachines/zulu-17.jdk/Contents/Home" ]]; then
    export JAVA_HOME="/Library/Java/JavaVirtualMachines/zulu-17.jdk/Contents/Home"
fi

# Tree preview for fzf (ignores noisy build/cache folders)
export FZF_LSD_IGNORES="--ignore-glob '.venv'\
 --ignore-glob '__pycache__'\
 --ignore-glob '*.pyc'\
 --ignore-glob '*.cpython*'\
 --ignore-glob '.vscode'\
 --ignore-glob '.pytest_cache'"
export FZF_LSD_PREVIEW="lsd --color always --icon always --tree $FZF_LSD_IGNORES"

export FZF_LIST_DIRECTORIES="fd --type d --hidden --exclude .git"
export FZF_LIST_FILES="fd --type f --hidden --exclude .git"

export FZF_CTRL_T_COMMAND=$FZF_LIST_FILES
export FZF_CTRL_T_OPTS="--preview 'bat -n -r :100 --color=always {}'"

# The filetree is much flatter so we can do preview 30%
export FZF_ALT_C_COMMAND=$FZF_LIST_DIRECTORIES
export FZF_ALT_C_OPTS="
 --preview '$FZF_LSD_PREVIEW -d {}'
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
 --preview \"$FZF_LSD_PREVIEW -d {}\"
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
 --color bg:#1c2025,fg:#e3e2d9,hl:#e5c07b
 --color bg+:#2c323a,fg+:#ececd5,hl+:#e5c07b
 --color pointer:#AF86D1,marker:#8ab895,info:#7CAAD9
 --color border:#70708f,gutter:#1c2025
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
    print "  ls              lsd (relative dates)"
    print "  la ll lt lsa    lsd variants (all)(long)(tree)(all-long)"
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
    if command -v lsd >/dev/null 2>&1; then
        command lsd
    fi
}

# Allows local overrides for zshrc.
if [[ -f "$HOME/.zshrc.local" ]]; then
    source "$HOME/.zshrc.local"
fi
