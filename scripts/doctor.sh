#!/usr/bin/env bash
set -euo pipefail

# 用法: scripts/doctor.sh
# 校验仓库级约束（包源、lockfile、提交身份、项目清单），违反时退出非 0。

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

failed=0
ok()   { printf '  ok   %s\n' "$1"; }
fail() { printf '  FAIL %s\n' "$1" >&2; failed=1; }

echo "== 包源 =="
expected_registry="https://registry.npmjs.org/"
if [ -f .npmrc ] && grep -Eq '^registry=https://registry\.npmjs\.org/?$' .npmrc; then
  ok ".npmrc 锁定官方注册表"
else
  fail ".npmrc 未锁定 registry=${expected_registry}"
fi
actual="$(pnpm config get registry 2>/dev/null || true)"
if [ "$actual" = "$expected_registry" ] || [ "$actual" = "${expected_registry%/}" ]; then
  ok "pnpm 生效 registry = ${actual}"
else
  fail "pnpm 生效 registry = ${actual:-<空>}（应为 ${expected_registry}）"
fi

echo "== lockfile =="
if [ -f pnpm-lock.yaml ]; then
  if grep -q 'amh-group' pnpm-lock.yaml; then
    fail "pnpm-lock.yaml 含公司源地址（amh-group）"
  else
    ok "pnpm-lock.yaml 无公司源地址"
  fi
else
  echo "  skip 无 pnpm-lock.yaml"
fi

echo "== 提交身份 =="
name="$(git config user.name || true)"
email="$(git config user.email || true)"
if [ "$name" = "run.gao" ] && [ "$email" = "run.gao1993@gmail.com" ]; then
  ok "git 身份 ${name} <${email}>"
else
  fail "git 身份为 ${name:-<空>} <${email:-<空>}>（应为 run.gao <run.gao1993@gmail.com>）"
fi

echo "== 项目清单 =="
found=0
for dir in apps/* packages/*; do
  [ -d "$dir" ] || continue
  found=1
  base="$(basename "$dir")"
  if [ -f "$dir/package.json" ]; then
    problems="$(node -e '
      const fs = require("fs");
      const pkg = JSON.parse(fs.readFileSync(process.argv[1] + "/package.json", "utf8"));
      const want = "@homeworld/" + process.argv[2];
      const out = [];
      if (pkg.name !== want) out.push("name 应为 " + want + "，实际 " + pkg.name);
      if (pkg.private !== true) out.push("需 private: true");
      if (pkg.type !== "module") out.push("需 type: module");
      process.stdout.write(out.join("；"));
    ' "$dir" "$base")"
    if [ -z "$problems" ]; then
      ok "$dir (node)"
    else
      fail "$dir (node)：$problems"
    fi
  elif [ -f "$dir/go.mod" ]; then
    module="$(grep -m1 '^module ' "$dir/go.mod" | awk '{print $2}')"
    if [ "$module" = "github.com/gaorun/homeworld/$dir" ]; then
      ok "$dir (go)"
    else
      fail "$dir (go)：module 应为 github.com/gaorun/homeworld/${dir}，实际 ${module:-<空>}"
    fi
  elif [ -f "$dir/Cargo.toml" ]; then
    crate="$(grep -m1 '^name = ' "$dir/Cargo.toml" | sed -E 's/^name = "(.*)"$/\1/')"
    if [ "$crate" = "$base" ]; then
      ok "$dir (rust)"
    else
      fail "$dir (rust)：package name 应为 ${base}，实际 ${crate:-<空>}"
    fi
  else
    fail "${dir}：未识别项目类型（缺 package.json / go.mod / Cargo.toml）"
  fi
done
if [ "$found" -eq 0 ]; then
  fail "apps/ 与 packages/ 下没有项目"
fi

exit "$failed"
