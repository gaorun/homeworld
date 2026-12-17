# homeworld 统一任务入口：just <task> [apps/xxx packages/xxx ...]
# 不传目录时对 apps/* 与 packages/* 下全部项目执行。

default:
    @just --list

# 安装全部项目依赖（TS: pnpm install，Go: go mod download，Rust: cargo fetch）
install:
    pnpm install
    @scripts/task.sh install

# 校验仓库级约束：包源、提交身份、lockfile、项目清单
doctor:
    @scripts/doctor.sh

# 改完代码后的统一验证：依次跑 doctor、build、check、test、lint
verify *projects:
    just doctor
    just build {{projects}}
    just check {{projects}}
    just test {{projects}}
    just lint {{projects}}

# 列出仓库内项目及生态（加 --json 输出机器可读列表）
projects *args:
    @scripts/projects.sh {{args}}

# 构建全部项目
build *projects:
    @scripts/task.sh build {{projects}}

# 运行测试
test *projects:
    @scripts/task.sh test {{projects}}

# 类型检查 / 静态检查（TS: check 脚本，Go: go vet，Rust: cargo clippy）
check *projects:
    @scripts/task.sh check {{projects}}

# lint（TS: lint 脚本，Go: go vet，Rust: cargo clippy）
lint *projects:
    @scripts/task.sh lint {{projects}}

# 格式化（TS: fmt 脚本，Go: gofmt，Rust: cargo fmt）
fmt *projects:
    @scripts/task.sh fmt {{projects}}
