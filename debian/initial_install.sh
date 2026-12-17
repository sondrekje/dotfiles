#!/usr/bin/env bash
set -euo pipefail

. /etc/os-release
if ((EUID == 0)) || [[ $ID != debian || ${VERSION_ID:-} != 13 ]]; then
    echo "Run as your normal user on Debian 13." >&2
    exit 1
fi

packages=(ca-certificates curl git git-delta vim universal-ctags tmux zsh fzf bat fd-find ripgrep eza zoxide bsdextrautils less hyperfine)
echo "Install: ${packages[*]}"
read -rp "Continue with apt? (y/N) " answer
[[ $answer == y ]] || exit 0

sudo apt-get update --error-on=any 2>&1 | tail -n 6
sudo apt-get install -y --no-remove --no-install-recommends "${packages[@]}" 2>&1 | tail -n 10

mkdir -p "$HOME/.local/bin"
export PATH="$HOME/.local/bin:$PATH"
link_command() {
    local target="$HOME/.local/bin/$1" source
    if ! command -v "$1" >/dev/null; then
        source=$(type -P "$2")
        ln -sT "$source" "$target"
    fi
    command -v "$1"
}
link_command bat batcat
link_command fd fdfind

delta_config="$(cd "$(dirname "$0")/.." && pwd -P)/common/git/delta.gitconfig"
if ! git config --global --includes --get core.pager >/dev/null &&
    ! git config --global --includes --get interactive.diffFilter >/dev/null &&
    read -rp "Use the shared Delta settings for Git? (y/N) " answer && [[ $answer == y ]]; then
    git config --global --add include.path "$delta_config"
fi

# Oh My Posh isn't packaged in trixie.
install_prompt() (
    version=v33.4.2
    arch=$(dpkg --print-architecture)
    case $arch in
    amd64) sha=87817a0cdc77ebb8d037784bc13544966e4a3010dd4f18ebf0ebcb306e284aa2 ;;
    arm64) sha=0b7624ee34f11d616d8d0f03a3762518d379b14e89d2d34928281975eccbd0f2 ;;
    *)
        echo "Using the fallback prompt on $arch"
        return
        ;;
    esac
    tmp=$(mktemp "$HOME/.local/bin/.posh.XXXXXX")
    trap 'rm -f "$tmp"' EXIT
    curl -fsSL "https://github.com/JanDeDobbeleer/oh-my-posh/releases/download/$version/posh-linux-$arch" -o "$tmp"
    echo "$sha  $tmp" | sha256sum -c -
    chmod 755 "$tmp"
    ln -T "$tmp" "$HOME/.local/bin/oh-my-posh"
)

if ! command -v oh-my-posh >/dev/null &&
    read -rp "Install Oh My Posh from GitHub? (y/N) " answer && [[ $answer == y ]]; then
    install_prompt
fi

tpm="$HOME/.tmux/plugins/tpm"
if [[ ! -e $tpm && ! -L $tpm ]] &&
    read -rp "Install the tmux plugin manager from GitHub? (y/N) " answer && [[ $answer == y ]]; then
    git clone --depth 1 https://github.com/tmux-plugins/tpm "$tpm"
fi
