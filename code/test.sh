#!/bin/bash
# 스케줄 계산·저장 형식·글자 맞춤을 검사합니다: code/test.sh
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
export CLANG_MODULE_CACHE_PATH="$PWD/build/module-cache"
xcrun swiftc -parse-as-library -swift-version 5 -target arm64-apple-macos26.0 \
  shared/*.swift tests/*.swift -o build/tests
build/tests
