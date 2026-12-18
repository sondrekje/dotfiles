#!/usr/bin/env bash
set -e

repo=$(cd "$(dirname "$0")" && pwd -P)
dotfiles="$HOME/.dotfiles"
common="$dotfiles/common"
os=$(uname -s)
if (($#)); then
    echo "Usage: $0" >&2
    exit 2
fi

confirm() {
    local answer
    read -rp "$1 (y/N) " answer && [[ $answer == y ]]
}

resolve_conflict() {
    local target=$1 backup
    echo "$target already exists. What would you like to do?"
    select _ in "Back up (rename) and overwrite" "Overwrite without backup (only if symlink)" "Skip" "Abort"; do
        case $REPLY in
        1)
            backup="${target##*/}"
            backup="${target%/*}/.predotfiles_symlink.${backup#.}"
            if [[ -e $backup || -L $backup ]]; then
                echo "Refusing to overwrite $backup" >&2
                exit 1
            fi
            mv "$target" "$backup" || exit 1
            echo "Backed up $target to $backup"
            return 0
            ;;
        2)
            if [[ -L $target ]]; then
                rm "$target" || exit 1
                return 0
            fi
            echo "Only symlinks can be replaced without backup." >&2
            ;;
        3) return 1 ;;
        4) exit 1 ;;
        esac
    done
    exit 1
}

link_file() {
    local source=$1 target=$2
    if [[ -L $target && $target -ef $source ]]; then
        return 0
    fi
    if [[ -e $target || -L $target ]]; then
        if [[ $target == "$dotfiles" ]]; then
            echo "Refusing to replace $target" >&2
            exit 1
        fi
        resolve_conflict "$target" || return 0
    elif [[ -n ${3:-} ]]; then
        confirm "Link $target ($3)?" || return 0
    fi
    mkdir -p "$(dirname "$target")"
    ln -s "$source" "$target"
    echo "$target -> $source"
}

setup_zsh() {
    link_file "$common/ohmyposh/theme.toml" "$HOME/.config/ohmyposh/theme.toml"
    link_file "$common/zsh/ohmyposh.zsh" "$HOME/.config/zsh/ohmyposh.zsh"
    if [[ $os == Darwin ]]; then
        link_file "$common/ghostty/themes/habamax" "$HOME/.config/ghostty/themes/habamax"
    fi
    link_file "$common/zsh/zshrc" "$HOME/.zshrc"
}

setup_bin() {
    link_file "$common/bin/uptime_human_readable" "$HOME/bin/uptime_human_readable" "tmux status"
    link_file "$common/bin/tmux_edit" "$HOME/bin/tmux_edit" "edit and paste in tmux"
    link_file "$common/bin/gho" "$HOME/bin/gho" "opens github repo in default browser"
    link_file "$common/bin/repo" "$HOME/bin/repo" "opens repo in default browser"
    link_file "$common/bin/rfv" "$HOME/bin/rfv" "search with ripgrep and fzf, open in Vim"
    if [[ $os == Darwin ]]; then
        link_file "$common/bin/aerospace_get_focused_window_label" "$HOME/bin/aerospace_get_focused_window_label" "tmux status"
        link_file "$common/bin/aerospace_force_kill_focused" "$HOME/bin/aerospace_force_kill_focused" "force quit focused app"
    fi
}

link_file "$repo" "$dotfiles"
link_file "$common/bat/config" "$HOME/.config/bat/config" "bat"
link_file "$common/ripgrep/.ripgreprc" "$HOME/.ripgreprc" "ripgrep"
if confirm "Set up Zsh including Oh My Posh?"; then
    setup_zsh
fi

link_file "$common/tmux/tmux.config" "$HOME/.tmux.conf" "tmux"
link_file "$common/vim/vimrc" "$HOME/.vimrc" "Vim"
if confirm "Set up bin scripts?"; then
    setup_bin
fi

if confirm "Set up Neovim?"; then
    link_file "$common/nvim/init.lua" "$HOME/.config/nvim/init.lua"
    link_file "$common/nvim/lua" "$HOME/.config/nvim/lua"
fi
link_file "$common/pgcli/config" "$HOME/.config/pgcli/config" "pgcli"
if [[ $os == Darwin ]]; then
    link_file "$common/alacritty/alacritty.toml" "$HOME/.config/alacritty/alacritty.toml" "Alacritty"
    link_file "$common/ghostty/config" "$HOME/.config/ghostty/config" "Ghostty"
    link_file "$dotfiles/jetbrains/ideavimrc" "$HOME/.ideavimrc" "IdeaVim"
    link_file "$dotfiles/macos/aerospace/aerospace.toml" "$HOME/.config/aerospace/aerospace.toml" "AeroSpace"
fi
