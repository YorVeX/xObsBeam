#!/bin/bash
# Explicitly update Linux prebuilts from Ubuntu 22.04 (glibc 2.35).
# Prerequisites: clang, clang++, make, libxml2-utils.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/../native-codecs.sh"
if [ "$(getconf GNU_LIBC_VERSION)" != "glibc 2.35" ]; then
  echo "Build these prebuilts in the Ubuntu 22.04 / glibc 2.35 environment." >&2
  exit 1
fi
paths=$(native_codec_paths linux-x64)
build_dir="$NATIVE_CODEC_ROOT/artifacts/native/linux-x64-glibc-2.35"
while IFS= read -r relative; do
  library="${relative%%/*}"
  case "$library" in
    QoirLib)
      source_dir="$NATIVE_CODEC_ROOT/lib/QoirLib"
      make_build_dir="../../artifacts/native/linux-x64-glibc-2.35/$library"
      ;;
    Density)
      source_dir="$NATIVE_CODEC_ROOT/lib/Density/density"
      make_build_dir="../../../artifacts/native/linux-x64-glibc-2.35/$library"
      ;;
    *) echo "No native build recipe for $library" >&2; exit 1 ;;
  esac
  make -C "$source_dir" -B library CC=clang CXX=clang++ BUILD_DIRECTORY="$make_build_dir"
done <<< "$paths"
while IFS= read -r relative; do
  library="${relative%%/*}"
  destination="$NATIVE_CODEC_ROOT/lib/$relative"
  mkdir -p "$(dirname "$destination")"
  cp "$build_dir/$library/${relative##*/}" "$destination"
  echo "Updated $relative"
done <<< "$paths"
