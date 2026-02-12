#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENGINE_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
BUILD_DIR="${ENGINE_DIR}/build-native"

if [[ ! -d "${ENGINE_DIR}/gemrb" ]]; then
  echo "error: missing submodule at ${ENGINE_DIR}/gemrb"
  echo "run: git submodule update --init --recursive"
  exit 1
fi

mkdir -p "${BUILD_DIR}"
cd "${BUILD_DIR}"

cmake_args=(-DCMAKE_BUILD_TYPE=Debug)
build_jobs="$(sysctl -n hw.ncpu)"

if [[ "$(uname -s)" == "Darwin" ]]; then
  # Newer Apple SDKs deprecate OpenAL symbols; don't treat warnings as fatal.
  cmake_args+=(-DDISABLE_WERROR=1)

  # /usr/bin/ibtool exists with CLT, but fails unless full Xcode is installed.
  # Override to a no-op so app target still links for local native verification.
  if ! xcrun -f ibtool >/dev/null 2>&1; then
    cmake_args+=(-DIBTOOL=/usr/bin/true)
    build_jobs=1
    echo "ibtool from full Xcode not found; using IBTOOL=/usr/bin/true and -j1."
  fi
fi

cmake ../gemrb "${cmake_args[@]}"
cmake --build . -j"${build_jobs}"

if [[ -x "./gemrb/gemrb.app/Contents/MacOS/gemrb" ]]; then
  echo "Build OK."
  echo "Run:"
  echo "  cd \"${BUILD_DIR}\""
  echo "  ./gemrb/gemrb.app/Contents/MacOS/gemrb"
elif [[ -x "./gemrb/GemRB.app/Contents/MacOS/GemRB" ]]; then
  echo "Build OK."
  echo "Run:"
  echo "  cd \"${BUILD_DIR}\""
  echo "  ./gemrb/GemRB.app/Contents/MacOS/GemRB"
elif [[ -x "./gemrb" ]]; then
  echo "Build OK."
  echo "Run:"
  echo "  cd \"${BUILD_DIR}\""
  echo "  ./gemrb"
else
  echo "Build OK, but executable path was not auto-detected."
  echo "Try:"
  echo "  find \"${BUILD_DIR}\" -maxdepth 4 -type f \\( -name gemrb -o -name GemRB \\)"
fi
