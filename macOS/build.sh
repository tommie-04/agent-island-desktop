#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
[[ $(uname -s) == Darwin ]] || { echo "Requires macOS"; exit 1; }
out="dist/Agent Island.app/Contents"
mkdir -p "$out/MacOS" "$out/Resources"
npm run build
cp dist/index.html "$out/Resources/"
cp macOS/Info.plist "$out/"
swiftc -swift-version 5 -target "$(uname -m)-apple-macosx13.0" -O -module-cache-path "${TMPDIR:-/tmp}/agent-island-swift-$(id -u)" macOS/Session.swift macOS/main.swift -o "$out/MacOS/Island"
codesign --force --sign - "dist/Agent Island.app"
codesign --verify --strict "dist/Agent Island.app"
