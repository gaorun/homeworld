#!/usr/bin/env bash
set -euo pipefail

# 用法: scripts/projects.sh [--json]
# 列出 apps/* 与 packages/* 下的项目及其生态。

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

json=0
if [ "${1:-}" = "--json" ]; then
  json=1
fi

project_type() {
  local dir="$1"
  if [ -f "$dir/package.json" ]; then
    echo "node"
  elif [ -f "$dir/go.mod" ]; then
    echo "go"
  elif [ -f "$dir/Cargo.toml" ]; then
    echo "rust"
  else
    echo "unknown"
  fi
}

if [ "$json" -eq 1 ]; then
  printf '['
else
  printf '%-32s %s\n' "PATH" "TYPE"
fi

first=1
for dir in apps/* packages/*; do
  [ -d "$dir" ] || continue
  type="$(project_type "$dir")"
  if [ "$json" -eq 1 ]; then
    [ "$first" -eq 1 ] || printf ','
    printf '{"path":"%s","type":"%s"}' "$dir" "$type"
  else
    printf '%-32s %s\n' "$dir" "$type"
  fi
  first=0
done

if [ "$json" -eq 1 ]; then
  printf ']\n'
fi
