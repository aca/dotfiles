#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
./init/build.sh
./lazy/build.sh
