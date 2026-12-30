#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
[[ $(uname -s) == Darwin && $(sw_vers -productVersion | cut -d. -f1) -ge 13 ]] || { echo 'Requires macOS 13+'; exit 1; }
[[ $EUID != 0 ]] || { echo 'Run as your regular user'; exit 1; }
target="$HOME/Applications/Agent Island.app"
exe="$target/Contents/MacOS/Island"
owned(){
 [[ -d "$target" && ! -L "$target" && $(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$target/Contents/Info.plist") == io.github.tommie-04.agent-island ]]
}
case "${1:-install}" in
  install|--codex)
    xcrun --find swiftc >/dev/null
    node -e "if (+process.versions.node.split('.')[0]<20) throw Error('Node.js 20+ required')"
    if [[ -e "$target" || -L "$target" ]]; then
      owned || { echo 'Another app occupies this path'; exit 1; }
      if pgrep -f -x "$exe" >/dev/null; then echo 'Quit Agent Island before upgrading'; exit 1; fi
    fi
    npm ci --no-audit --no-fund --ignore-scripts
    bash macOS/build.sh
    mkdir -p "$HOME/Applications"
    tmp=$(mktemp -d "$HOME/Applications/.island.XXXXXXXX")
    ditto 'dist/Agent Island.app' "$tmp/new.app"
    codesign --verify --strict "$tmp/new.app"
    if [[ -d "$target" ]]; then mv "$target" "$tmp/old.app"; fi
    if ! mv "$tmp/new.app" "$target"; then
      if [[ -d "$tmp/old.app" ]]; then mv "$tmp/old.app" "$target"; fi
      exit 1
    fi
    if [[ -d "$tmp/old.app" ]]; then mv "$tmp/old.app" "$HOME/.Trash/Agent Island-$(basename "$tmp").app"; fi
    rmdir "$tmp"
    if [[ ${1:-} == --codex ]]; then node macOS/hooks.mjs connect; fi
    open "$target"
    ;;
  connect) owned && test -x "$exe" || exit 1; node macOS/hooks.mjs connect ;;
  disconnect) node macOS/hooks.mjs disconnect ;;
  status) owned || exit 1; node macOS/hooks.mjs status ;;
  live) "$exe" --live ;;
  follow) "$exe" --follow ;;
  doctor) node macOS/doctor.mjs ;;
  check) "$exe" --check ;;
  demo) "$exe" --demo ;;
  uninstall)
    owned || exit 1
    if pgrep -f -x "$exe" >/dev/null; then echo 'Quit Agent Island before uninstalling'; exit 1; fi
    node macOS/hooks.mjs disconnect
    mv "$target" "$HOME/.Trash/Agent Island-$(uuidgen).app"
    ;;
  *) echo 'Usage: ./install.sh [--codex|connect|status|doctor|live|follow|check|demo|disconnect|uninstall]'; exit 2 ;;
esac
