#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
{ fdf --extension lua . init lazy; echo lua/ui/tabline.lua; } | entr ./build.sh
