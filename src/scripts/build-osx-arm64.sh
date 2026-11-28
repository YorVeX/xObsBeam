#!/bin/bash
set -euo pipefail
exec bash "$(dirname "$0")/build-osx.sh" osx-arm64
