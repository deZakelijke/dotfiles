#!/bin/bash
# Checks that setup.sh installed everything. Run in a login shell (bash -l).

set -euo pipefail

nvim --version | head -1
node --version
cargo --version
lazygit --version
kitty --version
uv --version
pre-commit --version
~/.local/share/nvim-py/bin/python -c 'import pynvim; print("pynvim ok")'
grep -q CommitMono <<< "$(fc-list)" && echo "CommitMono font ok"

for LINK in ~/.bashrc ~/.profile ~/.config/kitty; do
    TARGET="$(readlink "$LINK")"
    case "$TARGET" in
        "$HOME/dotfiles/"*) echo "$LINK -> $TARGET" ;;
        *) echo "$LINK is not linked into the repo" >&2; exit 1 ;;
    esac
done

echo "All checks passed"
