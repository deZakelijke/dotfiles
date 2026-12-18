#!/bin/bash

set -euo pipefail

printf "\nInstalling python tools and packages...\n"
sudo apt update \
    && sudo apt install -y \
    libsqlite3-dev \
    libncurses-dev \
    libreadline-dev \
    liblzma-dev \
    libbz2-dev

curl -LsSf https://astral.sh/uv/install.sh | sh
# The installer puts uv in ~/.local/bin, which may not be on PATH in this shell yet
export PATH="$HOME/.local/bin:$PATH"

uv python install 3.10

# CLI tools, each in its own isolated environment
uv tool install pre-commit

# Dedicated virtualenv for Neovim's Python provider.
# Point Neovim at it with: vim.g.python3_host_prog = vim.fn.expand("~/.local/share/nvim-py/bin/python")
uv venv --allow-existing ~/.local/share/nvim-py
uv pip install --python ~/.local/share/nvim-py pynvim
