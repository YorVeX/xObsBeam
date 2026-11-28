#!/bin/bash
# Explicitly rebuild and replace checked-in macOS codec binaries. Ordinary
# publishing never invokes this script or writes to lib/*/binaries/.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/native-codecs.sh"
export MACOSX_DEPLOYMENT_TARGET=12.0

case "${1:-all}" in
  all) rids="osx-arm64 osx-x64" ;;
  osx-arm64|osx-x64) rids="$1" ;;
  *) echo "Usage: $0 [all|osx-arm64|osx-x64]" >&2; exit 1 ;;
esac

for rid in $rids; do
  case "$rid" in osx-arm64) arch=arm64 ;; osx-x64) arch=x86_64 ;; esac
  build_dir="$NATIVE_CODEC_ROOT/artifacts/native/$rid/macos-12.0"
  paths=$(native_codec_paths "$rid")
  while IFS= read -r relative; do
    library="${relative%%/*}"
    case "$library" in
      QoirLib)
        source_dir="$NATIVE_CODEC_ROOT/lib/QoirLib"
        make_build_dir="../../artifacts/native/$rid/macos-12.0/$library"
        ;;
      Density)
        source_dir="$NATIVE_CODEC_ROOT/lib/Density/density"
        make_build_dir="../../../artifacts/native/$rid/macos-12.0/$library"
        ;;
      *) echo "No native build recipe for $library" >&2; exit 1 ;;
    esac
    # Force an explicit refresh even when compiler/SDK/flags changed without
    # changing source timestamps. Outputs remain separate for each architecture.
    make -C "$source_dir" -B library ARCH="$arch" \
      BUILD_DIRECTORY="$make_build_dir" MACOSX_DEPLOYMENT_TARGET=12.0
    validate_macos_binary "$build_dir/$library/${relative##*/}" "$arch"
  done <<< "$paths"
done

# Promote only after all requested libraries/architectures built and validated.
for rid in $rids; do
  build_dir="$NATIVE_CODEC_ROOT/artifacts/native/$rid/macos-12.0"
  paths=$(native_codec_paths "$rid")
  while IFS= read -r relative; do
    library="${relative%%/*}"
    destination="$NATIVE_CODEC_ROOT/lib/$relative"
    mkdir -p "$(dirname "$destination")"
    if ! cmp -s "$build_dir/$library/${relative##*/}" "$destination"; then
      cp "$build_dir/$library/${relative##*/}" "$destination"
      echo "Updated $relative"
    fi
  done <<< "$paths"
done
