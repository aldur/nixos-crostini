#!/usr/bin/env bash
set -euo pipefail

pin=packages/termina-kernel.json
url=$(jq -er .url "$pin")
rev=$(git ls-remote --exit-code "$url" refs/heads/chromeos-6.6 | cut -f1)
[[ $rev =~ ^[0-9a-f]{40}$ ]]
if [[ $rev == "$(jq -r .rev "$pin")" ]]; then
  echo "Termina is current at $rev."
  exit 0
fi

source_info=$(nix run --inputs-from . nixpkgs#nix-prefetch-git -- \
  --name "kernel-${rev:0:7}" --url "$url" --rev "$rev" --fetch-submodules)
src=$(jq -er .path <<< "$source_info")
hash=$(jq -er .hash <<< "$source_info")
version=$(awk '/^(VERSION|PATCHLEVEL|SUBLEVEL) =/ { print $3 }' "$src/Makefile" | paste -sd .)
[[ $version =~ ^6\.6\.[0-9]+$ ]]

if grep -qw __u128 "$src/tools/include/linux/types.h"; then
  echo "Check the ARM64 backport in packages/termina-kernel.nix. The source defines __u128."
fi

tmp=$(mktemp "$pin.XXXXXX")
trap 'rm -f "$tmp"' EXIT
jq --arg rev "$rev" --arg hash "$hash" --arg version "$version" \
  '.rev = $rev | .hash = $hash | .kernelVersion = $version' "$pin" > "$tmp"
chmod 644 "$tmp"
mv "$tmp" "$pin"
echo "Updated Termina to $version at $rev."
