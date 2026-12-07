#!/usr/bin/env bash
# Lightweight, dependency-free GNU Stow replacement for dotfiles management.
# Supports conflict pre-checks, smart directory folding, dry-run, and unstow.
set -euo pipefail

resolve_script_dir() {
    local source="${BASH_SOURCE[0]}"
    while [[ -L "$source" ]]; do
        local dir
        dir="$(cd -P "$(dirname "$source")" && pwd)"
        source="$(readlink "$source")"
        [[ "$source" != /* ]] && source="$dir/$source"
    done
    cd -P "$(dirname "$source")" && pwd
}

SOURCE_DIR="$(resolve_script_dir)"
TARGET_DIR="$HOME"
ACTION="stow"
DRY_RUN=0
NO_FOLDING=0
PACKAGES=()

# Shared top-level directories under $HOME that should always stay real dirs.
is_shared_dir() {
    case "$1" in
        .config|.local|.local/bin|.local/share|.cache|.gemini|.codex|.claude|.omp|.omp/agent) return 0 ;;
        *) return 1 ;;
    esac
}

show_help() {
    cat <<EOF
Usage: $(basename "$0") [options] <package> [package...]

Options:
  -d, --dir <dir>      Source dotfiles directory (default: $SOURCE_DIR)
  -t, --target <dir>   Target directory (default: \$HOME)
  -D, --delete         Unstow (remove symlinks belonging to <package>)
  -n, --dry-run        Preview actions without changing the filesystem
  --no-folding         Link individual files instead of folding new directories
  -h, --help           Show this help message
EOF
}

parse_arguments() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -d|--dir)
                SOURCE_DIR="$(cd -P "$2" && pwd)"
                shift 2
                ;;
            -t|--target)
                TARGET_DIR="$(cd -P "$2" && pwd)"
                shift 2
                ;;
            -D|--delete)
                ACTION="delete"
                shift
                ;;
            -n|--dry-run)
                DRY_RUN=1
                shift
                ;;
            --no-folding)
                NO_FOLDING=1
                shift
                ;;
            -h|--help)
                show_help
                exit 0
                ;;
            --)
                shift
                while [[ $# -gt 0 ]]; do
                    PACKAGES+=("$1")
                    shift
                done
                ;;
            -*)
                echo "Error: unknown option '$1'" >&2
                show_help >&2
                exit 1
                ;;
            *)
                PACKAGES+=("${1%/}")
                shift
                ;;
        esac
    done

    if [[ ${#PACKAGES[@]} -eq 0 ]]; then
        show_help >&2
        exit 1
    fi
}

run_action() {
    if [[ "$DRY_RUN" -eq 1 ]]; then
        printf '[dry-run] %s\n' "$1"
    else
        shift
        "$@"
    fi
}

# Check whether target already links to source (resolving relative stow links).
is_same_symlink() {
    local target="$1"
    local expected_source="$2"
    [[ -L "$target" ]] || return 1

    local raw_link
    raw_link="$(readlink "$target")"
    local resolved
    if [[ "$raw_link" == /* ]]; then
        resolved="$raw_link"
    else
        resolved="$(cd -P "$(dirname "$target")" && cd -P "$(dirname "$raw_link")" 2>/dev/null && pwd)/$(basename "$raw_link")" || return 1
    fi
    [[ "$resolved" == "$expected_source" ]]
}

# Pre-flight check: detect conflicts across a directory tree before linking.
check_tree_conflicts() {
    local package_root="$1"
    local rel_path="$2"
    local source_dir="$package_root"
    local target_dir="$TARGET_DIR"

    if [[ -n "$rel_path" ]]; then
        source_dir="$package_root/$rel_path"
        target_dir="$TARGET_DIR/$rel_path"
    fi

    local entry
    for entry in "$source_dir"/* "$source_dir"/.[!.]* "$source_dir"/..?*; do
        [[ -e "$entry" || -L "$entry" ]] || continue
        local name
        name="$(basename "$entry")"
        local child_rel="${rel_path:+$rel_path/}$name"
        local target="$target_dir/$name"

        if [[ -d "$entry" && ! -L "$entry" ]]; then
            if is_same_symlink "$target" "$entry"; then
                continue
            elif [[ -L "$target" ]]; then
                echo "Conflict: $target is a symlink to $(readlink "$target") (expected $entry)" >&2
                return 1
            elif [[ -e "$target" && ! -d "$target" ]]; then
                echo "Conflict: $target exists as a file (expected directory)" >&2
                return 1
            elif [[ -d "$target" ]] || [[ "$NO_FOLDING" -eq 1 ]] || is_shared_dir "$child_rel"; then
                check_tree_conflicts "$package_root" "$child_rel" || return 1
            fi
        else
            if is_same_symlink "$target" "$entry"; then
                continue
            elif [[ -e "$target" || -L "$target" ]]; then
                echo "Conflict: $target already exists (would overwrite with $entry)" >&2
                return 1
            fi
        fi
    done
}

# Link a directory tree into $TARGET_DIR (folding new non-shared directories).
stow_tree() {
    local package_root="$1"
    local rel_path="$2"
    local source_dir="$package_root"
    local target_dir="$TARGET_DIR"

    if [[ -n "$rel_path" ]]; then
        source_dir="$package_root/$rel_path"
        target_dir="$TARGET_DIR/$rel_path"
    fi

    local entry
    for entry in "$source_dir"/* "$source_dir"/.[!.]* "$source_dir"/..?*; do
        [[ -e "$entry" || -L "$entry" ]] || continue
        local name
        name="$(basename "$entry")"
        local child_rel="${rel_path:+$rel_path/}$name"
        local target="$target_dir/$name"

        if [[ -d "$entry" && ! -L "$entry" ]]; then
            if is_same_symlink "$target" "$entry"; then
                continue
            elif [[ ! -e "$target" && ! -L "$target" && "$NO_FOLDING" -eq 0 ]] && ! is_shared_dir "$child_rel"; then
                run_action "LINK $target -> $entry" ln -s "$entry" "$target"
            else
                if [[ ! -d "$target" ]]; then
                    run_action "MKDIR $target" mkdir -p "$target"
                fi
                stow_tree "$package_root" "$child_rel"
            fi
        else
            if is_same_symlink "$target" "$entry"; then
                continue
            fi
            run_action "LINK $target -> $entry" ln -s "$entry" "$target"
        fi
    done
}

# Unstow a directory tree, removing only symlinks that belong to this package.
unstow_tree() {
    local package_root="$1"
    local rel_path="$2"
    local source_dir="$package_root"
    local target_dir="$TARGET_DIR"

    if [[ -n "$rel_path" ]]; then
        source_dir="$package_root/$rel_path"
        target_dir="$TARGET_DIR/$rel_path"
    fi

    local entry
    for entry in "$source_dir"/* "$source_dir"/.[!.]* "$source_dir"/..?*; do
        [[ -e "$entry" || -L "$entry" ]] || continue
        local name
        name="$(basename "$entry")"
        local child_rel="${rel_path:+$rel_path/}$name"
        local target="$target_dir/$name"

        if is_same_symlink "$target" "$entry"; then
            run_action "UNLINK $target" rm "$target"
        elif [[ -d "$entry" && -d "$target" && ! -L "$target" ]]; then
            unstow_tree "$package_root" "$child_rel"
            if ! is_shared_dir "$child_rel" && [[ -z "$(ls -A "$target" 2>/dev/null)" ]]; then
                run_action "RMDIR $target" rmdir "$target"
            fi
        fi
    done
}

main() {
    parse_arguments "$@"

    local pkg
    for pkg in "${PACKAGES[@]}"; do
        local package_root="$SOURCE_DIR/$pkg"
        if [[ ! -d "$package_root" ]]; then
            echo "Error: package '$pkg' not found in $SOURCE_DIR" >&2
            exit 1
        fi
    done

    if [[ "$ACTION" == "stow" ]]; then
        # Pre-flight conflict check across all requested packages first.
        for pkg in "${PACKAGES[@]}"; do
            check_tree_conflicts "$SOURCE_DIR/$pkg" ""
        done
        for pkg in "${PACKAGES[@]}"; do
            stow_tree "$SOURCE_DIR/$pkg" ""
        done
    else
        for pkg in "${PACKAGES[@]}"; do
            unstow_tree "$SOURCE_DIR/$pkg" ""
        done
    fi
}

main "$@"
