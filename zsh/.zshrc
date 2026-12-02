# User scripts and mise live in ~/.local/bin
export PATH="$HOME/.local/bin:$PATH"
export EDITOR="nvim"

# Activate mise early (provides all CLI tools, runtimes, and tool env vars)
if command -v mise >/dev/null 2>&1; then
    eval "$(mise activate zsh)"
fi

# --------------------------------------------------------------------------------
# Plugins & Prompt
# --------------------------------------------------------------------------------
if [[ -f "$HOME/.antidote/antidote.zsh" ]]; then
    source "$HOME/.antidote/antidote.zsh"
    antidote load
fi

if command -v fzf >/dev/null 2>&1; then
    source <(fzf --zsh)
fi

# Init starship once per shell process (non-exported guard lets nested shells like
# Neovim :terminal initialize starship while preventing recursive `source ~/.zshrc`).
if command -v starship >/dev/null 2>&1 && [[ -z "${_STARSHIP_INIT_DONE:-}" ]]; then
    _STARSHIP_INIT_DONE=1
    eval "$(starship init zsh)"
fi

# --------------------------------------------------------------------------------
# Aliases
# --------------------------------------------------------------------------------
(( $+functions[ls] )) && unfunction ls
(( $+functions[misei] )) && unfunction misei
alias ls="eza-snacks"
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
# FZF
# --------------------------------------------------------------------------------
export FZF_DEFAULT_COMMAND="fd --type d --hidden --exclude .git"
export FZF_CTRL_T_COMMAND="fd --type f --hidden --exclude .git"
export FZF_CTRL_T_OPTS="--preview 'bat -n -r :100 --color=always {}'"
export FZF_ALT_C_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_OPTS="
 --preview 'eza-snacks --preview {}'
 --preview-window 'right,30%'"
export FZF_CTRL_R_OPTS="
 --prompt 'command >'
 --preview ''
 --color header:italic"
export FZF_DEFAULT_OPTS="
 --style full
 --pointer '○'
 --marker '⏺'
 --height 100%
 --preview 'eza-snacks --preview {}'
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
# FZF picker to cd into a directory or open a file in $EDITOR
function ff() {
    local selection=$(fzf -i)
    [[ -z "$selection" ]] && return 0

    if [[ -d "$selection" ]]; then
        cd "$selection"
    else
        "$EDITOR" "$selection"
    fi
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
    print "  cat / catp      bat / bat --plain"
    print "  <C-xC-e>        edit current command in \$EDITOR"
    print "  <C-xu>          undo command-line edit"
    print ""
    print -P "%B%F{green}FZF%f%b"
    print "  <ALT-c>         directories"
    print "  <C-t>           files"
    print "  <C-p> / <C-y>   toggle preview / copy"
    print ""
    print -P "%B%F{green}Other%f%b"
    print "  misei           compose a project mise.toml (--list, chaining, --add)"
    print "  venv            activate python .venv"
    print ""
}

# --------------------------------------------------------------------------------
# ZSH Setup
# --------------------------------------------------------------------------------
autoload -U edit-command-line
zle -N edit-command-line
bindkey '^x^e' edit-command-line
autoload zmv

chpwd() { ls }

if [[ -f "$HOME/.zshrc.local" ]]; then
    source "$HOME/.zshrc.local"
fi

# Keep sandboxed shell history ephemeral in /tmp instead of locking ~/.zsh_history
if [[ -n "${SB_HISTFILE:-}" ]]; then
    HISTFILE="$SB_HISTFILE"
fi
