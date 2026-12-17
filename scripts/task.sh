#!/usr/bin/env bash
set -euo pipefail

# 用法: scripts/task.sh <install|build|test|check|lint|fmt> [项目目录...]
# 按项目生态（package.json / go.mod / Cargo.toml）分发到原生工具链。

task="${1:?用法: scripts/task.sh <task> [项目目录...]}"
shift

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

projects=()
if [ "$#" -gt 0 ]; then
  projects=("$@")
else
  for dir in apps/* packages/*; do
    [ -d "$dir" ] && projects+=("$dir")
  done
fi

failed=0

run_in() {
  local dir="$1"
  shift
  printf '\n==> %s: %s\n' "$dir" "$task"
  if ! (cd "$dir" && "$@"); then
    failed=1
  fi
}

has_script() {
  node -e '
    const pkg = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"));
    process.exit(pkg.scripts && pkg.scripts[process.argv[2]] ? 0 : 1);
  ' "$1/package.json" "$task"
}

for p in "${projects[@]}"; do
  if [ ! -d "$p" ]; then
    echo "跳过不存在的目录: $p" >&2
    failed=1
    continue
  fi

  if [ -f "$p/package.json" ]; then
    if has_script "$p"; then
      run_in "$p" pnpm run "$task"
    else
      echo "跳过 ${p}（无 ${task} 脚本）"
    fi
  elif [ -f "$p/go.mod" ]; then
    case "$task" in
      install) run_in "$p" go mod download ;;
      build)   run_in "$p" go build ./... ;;
      test)    run_in "$p" go test ./... ;;
      check|lint) run_in "$p" go vet ./... ;;
      fmt)     run_in "$p" gofmt -l -w . ;;
      *)       echo "跳过 ${p}（Go 不支持 ${task}）" ;;
    esac
  elif [ -f "$p/Cargo.toml" ]; then
    case "$task" in
      install) run_in "$p" cargo fetch ;;
      build)   run_in "$p" cargo build ;;
      test)    run_in "$p" cargo test ;;
      check|lint) run_in "$p" cargo clippy --all-targets -- -D warnings ;;
      fmt)     run_in "$p" cargo fmt ;;
      *)       echo "跳过 ${p}（Rust 不支持 ${task}）" ;;
    esac
  else
    echo "跳过 ${p}（未识别项目类型）"
  fi
done

exit "$failed"
