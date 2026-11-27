#!/bin/sh
# Installs the squall CLI: curl -fsSL https://raw.githubusercontent.com/NordAI-Technologie/cloud/main/install.sh | sh
# Published to NordAI-Technologie/cloud by the monorepo's cli-release workflow.
set -eu
repo="NordAI-Technologie/cloud"
version="${SQUALL_VERSION:-latest}"
dest="${SQUALL_INSTALL_DIR:-$HOME/.local/bin}"
os=$(uname -s | tr '[:upper:]' '[:lower:]')
case "$(uname -m)" in
  x86_64|amd64) arch=amd64 ;;
  arm64|aarch64) arch=arm64 ;;
  *) echo "unsupported architecture $(uname -m)" >&2; exit 1 ;;
esac
case "$os" in linux|darwin) ;; *) echo "unsupported system $os (on Windows, download squall_windows_amd64.exe from the releases)" >&2; exit 1 ;; esac
if [ "$version" = latest ]; then base="https://github.com/$repo/releases/latest/download"; else base="https://github.com/$repo/releases/download/$version"; fi
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
file="squall_${os}_${arch}"
curl -fsSL --retry 3 -o "$tmp/$file" "$base/$file"
curl -fsSL --retry 3 -o "$tmp/checksums.txt" "$base/checksums.txt"
(cd "$tmp" && grep " $file\$" checksums.txt > sum && if command -v sha256sum >/dev/null; then sha256sum -c sum; else shasum -a 256 -c sum; fi) >/dev/null
mkdir -p "$dest"
install -m 0755 "$tmp/$file" "$dest/squall"
echo "squall installed in $dest/squall"
case ":$PATH:" in *":$dest:"*) ;; *) echo "add $dest to your PATH" ;; esac
