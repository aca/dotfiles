#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export LC_ALL=C

bundle=${1:-init}
case "$bundle" in
    init) output=init.lua ;;
    lazy) output=lua/lazy.lua ;;
    *) echo "Expected init or lazy" >&2; exit 2 ;;
esac

if ! command -v luajit >/dev/null; then
    exec nix-shell --extra-experimental-features "nix-command flakes" -p luajit luajitPackages.stdlib \
        --run "./scripts/build_init_lua.sh $bundle"
fi

# Keep a working bundle in place if concatenation or compilation fails.
tmp=$(mktemp "$output.XXXXXX")
trap 'rm -f "$tmp"' EXIT
{
    if [[ $bundle == init ]]; then
        # No runtimepath lookup or source parsing on the first tabline draw.
        echo 'package.preload["ui.tabline"] = function()'
        cat lua/ui/tabline.lua
        printf '\nend\n'
    fi
    cat "$bundle"/*.lua
} | luajit -bd - "$tmp"
chmod 644 "$tmp"
mv "$tmp" "$output"
