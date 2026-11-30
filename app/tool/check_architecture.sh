#!/usr/bin/env bash
# Enforces the layer rules in ARCHITECTURE.md. Exit code 1 on any violation.
cd "$(dirname "$0")/.." || exit 2
fail=0
check() { # <description> <files-glob-root> <regex>
  local desc="$1" root="$2" re="$3" hits
  [ -d "$root" ] || [ -n "$(ls -d $root 2>/dev/null)" ] || return 0
  hits=$(grep -rnE --include='*.dart' "$re" $root 2>/dev/null)
  if [ -n "$hits" ]; then echo "✗ $desc"; echo "$hits" | sed 's/^/    /'; fail=1; else echo "✓ $desc"; fi
}

check "domain is pure Dart (no Flutter/Riverpod/Dio/network/storage)" "lib/features/*/domain" \
  "^import 'package:(flutter|flutter_riverpod|riverpod|dio|shared_preferences|flutter_secure_storage)|^import '.*(core/network|core/storage|/data/|/presentation/|/di/)"
check "data layer has no UI / Riverpod / presentation imports" "lib/features/*/data" \
  "^import 'package:(flutter/material|flutter/widgets|flutter/cupertino|flutter_riverpod|riverpod)|^import '.*(/presentation/|/di/)"
check "di does not import presentation" "lib/features/*/di" "^import '.*/presentation/"
check "presentation does not import data/, network or storage" "lib/features/*/presentation" \
  "^import '.*(/data/|core/network/|core/storage/|core/api/|core/repositories/)"
check "presentation does not parse JSON or read raw maps" "lib/features/*/presentation" \
  "\bJ\.(str|pick|list|obj|child|children|integer|number|date|boolean|strings|id|ref)\(|\.raw\b"
check "shared widgets do not depend on features' data" "lib/shared" "^import '.*(/data/|core/network/)"
check "no legacy layer folders remain" "lib" "^import '.*(core/models/|core/repositories/|core/api/|core/auth/|features/(student|mentor|common)/)"

exit $fail
