#!/bin/bash
# Link the `iphone-backup` command into ~/.local/bin (no sudo needed).
#
#   ./install.sh              install / update
#   ./install.sh --uninstall  remove the link
set -eu

HERE=$(cd "$(dirname "$0")" && pwd)
LINK=$HOME/.local/bin/iphone-backup

if [ "${1:-}" = --uninstall ]; then
  if [ -L "$LINK" ] && [ "$(readlink "$LINK")" = "$HERE/iphone-backup" ]; then
    rm -f "$LINK"; echo "removed $LINK"
  else
    echo "$LINK is not a link to this folder; left alone"
  fi
  exit 0
fi

mkdir -p "$(dirname "$LINK")"
if [ -e "$LINK" ] && [ ! -L "$LINK" ]; then
  mv "$LINK" "$LINK.bak"; echo "existing $LINK moved to $LINK.bak"
fi
ln -sfn "$HERE/iphone-backup" "$LINK"
echo "installed: $LINK -> $HERE/iphone-backup"
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) echo "note: add ~/.local/bin to your PATH" ;; esac
