#!/bin/bash

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ORIGINAL_BASHRC=$HOME/.bashrc
ORIGINAL_PROFILE=$HOME/.profile

# Read --with arguments first, so typos are caught before anything is installed
WITH=()
while [ $# -gt 0 ]; do
    case $1 in
        -w | --with)
            if [ $# -lt 2 ]; then
                echo "Missing value for $1" >&2
                exit 1
            fi
            WITH+=("$2")
            shift
            ;;
        *)
            echo "Unknown argument: $1" >&2
            exit 1
            ;;
    esac
    shift
done

for NAME in "${WITH[@]}"; do
    if [ ! -f "$REPO_DIR/scripts/${NAME}_setup.sh" ]; then
        echo "The file $REPO_DIR/scripts/${NAME}_setup.sh does not exist." >&2
        exit 1
    fi
done

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

# Install basic packages
printf "\nInstalling apt packages...\n"
sudo apt update
sudo apt install -y software-properties-common
sudo add-apt-repository -y ppa:neovim-ppa/unstable
sudo apt update \
    && sudo apt install -y \
    wget \
    curl \
    unzip \
    fontconfig \
    build-essential \
    git \
    htop \
    make \
    libssl-dev \
    libffi-dev \
    zlib1g-dev \
    llvm \
    tree \
    ripgrep \
    vim \
    neovim \
    powerline \
    fonts-powerline \
    libclang-dev \
    imagemagick \
    fd-find \
    npm \
    python3-venv

# Install latest version of Node.js
printf "\nInstalling Node.js...\n"
sudo npm install -g n
sudo n stable

# Install Cargo and Rust (PATH is handled by files/profile and files/bashrc)
printf "\nInstalling Rust...\n"
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
# shellcheck source=/dev/null
. "$HOME/.cargo/env"

mkdir -p ~/.config
mkdir -p ~/.local/bin
mkdir -p ~/.local/share/applications

# Install CommitMono Nerd Font
printf "\nInstalling CommitMono Nerd Font...\n"
curl -fL https://github.com/ryanoasis/nerd-fonts/releases/download/v3.3.0/CommitMono.zip -o "$TMP_DIR/CommitMono.zip"
sudo mkdir -p /usr/share/fonts/truetype/CommitMono
sudo unzip -o "$TMP_DIR/CommitMono.zip" -d /usr/share/fonts/truetype/CommitMono
sudo rm -f /usr/share/fonts/truetype/CommitMono/README.md /usr/share/fonts/truetype/CommitMono/LICENSE
fc-cache -f

# Link shell config files
printf "\nLinking config files...\n"
ln -sf "$REPO_DIR/files/bashrc" "$ORIGINAL_BASHRC"
ln -sf "$REPO_DIR/files/profile" "$ORIGINAL_PROFILE"

# Install Kitty
printf "\nInstalling kitty...\n"
curl -fL https://sw.kovidgoyal.net/kitty/installer.sh | sh /dev/stdin launch=n
# Create symbolic links to add kitty and kitten to PATH
ln -sf ~/.local/kitty.app/bin/kitty ~/.local/kitty.app/bin/kitten ~/.local/bin/
# Place the kitty.desktop file somewhere it can be found by the OS
cp ~/.local/kitty.app/share/applications/kitty.desktop ~/.local/share/applications/
# Also add the kitty-open.desktop file to open text files and images in kitty via the file manager
cp ~/.local/kitty.app/share/applications/kitty-open.desktop ~/.local/share/applications/
# Update the paths to the kitty and its icon in the kitty desktop file(s)
sed -i "s|Icon=kitty|Icon=$(readlink -f ~)/.local/kitty.app/share/icons/hicolor/256x256/apps/kitty.png|g" ~/.local/share/applications/kitty*.desktop
sed -i "s|Exec=kitty|Exec=$(readlink -f ~)/.local/kitty.app/bin/kitty|g" ~/.local/share/applications/kitty*.desktop
# Make xdg-terminal-exec (and hence desktop environments that support it) use kitty
echo 'kitty.desktop' > ~/.config/xdg-terminals.list
# Create a symbolic link to the kitty config directory in this repo
rm -rf ~/.config/kitty
ln -sfn "$REPO_DIR/files/kitty" ~/.config/kitty

# Download and install lazygit
printf "\nInstalling lazygit...\n"
LAZYGIT_VERSION=$(curl -fs "https://api.github.com/repos/jesseduffield/lazygit/releases/latest" | grep -Po '"tag_name": *"v\K[^"]*')
curl -fLo "$TMP_DIR/lazygit.tar.gz" "https://github.com/jesseduffield/lazygit/releases/latest/download/lazygit_${LAZYGIT_VERSION}_Linux_x86_64.tar.gz"
tar xf "$TMP_DIR/lazygit.tar.gz" -C "$TMP_DIR" lazygit
sudo install "$TMP_DIR/lazygit" /usr/local/bin

# Copy neovim config
printf "\nCopying neovim config...\n"
rm -rf ~/.config/nvim
# Clone over https (works before an SSH key is set up), but push over SSH
git clone https://github.com/deZakelijke/kickstart.nvim.git ~/.config/nvim
git -C ~/.config/nvim remote set-url --push origin git@github.com:deZakelijke/kickstart.nvim.git
# Link the neovim config next to this repo for easy editing
ln -sfn ~/.config/nvim "$(dirname "$REPO_DIR")/nvim"

# Execute additionally passed setups
for NAME in "${WITH[@]}"; do
    "$REPO_DIR/scripts/${NAME}_setup.sh"
done

printf "\nDone! Log out and back in (or open a new terminal) to load the new shell config.\n"
