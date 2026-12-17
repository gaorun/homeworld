# homeworld

个人 monorepo：承载各种应用、接口服务、CLI 工具与可复用库。语言不限（TypeScript / Go / Rust / ...），每个项目保留自己生态的原生工具链，仓库层只提供目录约定和统一的 `just` 入口。

## 目录结构

```
apps/        可运行、可部署的项目：服务、CLI、Web（如 hello-cli）
packages/    可被 apps/ 或其他 packages/ 复用的库（如 greeting）
scripts/     仓库级脚本（task.sh 任务分发器）
justfile     统一任务入口
tsconfig.base.json   TS 项目共享编译选项
pnpm-workspace.yaml  pnpm workspace 范围（只覆盖带 package.json 的项目）
```

## 快速开始

```sh
just verify      # 改完代码的统一验证：doctor + build + check + test + lint
just doctor      # 校验仓库级约束（包源、提交身份、lockfile、项目清单）
just projects    # 列出项目及生态（加 --json 机器可读）
just install     # 装依赖（TS: pnpm install；Go: go mod download；Rust: cargo fetch）
just check       # 静态检查（TS: check 脚本；Go: go vet；Rust: clippy）
just test        # 跑测试
just build       # 构建
just lint
just fmt

# 只对某个项目执行
just verify packages/greeting
```

运行示例 CLI：

```sh
node apps/hello-cli/src/index.ts world --upper
# 或
pnpm --filter @homeworld/hello-cli start -- world --upper
```

## AI 优先约定

- 任务入口只有 `just`：人看 `just --list`，程序看 `just --dump --dump-format json`。
- 改完代码必须跑 `just verify [目录...]`（内部先跑 `just doctor`），全部通过才算完成；新增项目后跑 `just projects` 确认已被发现。
- 项目清单与生态由 `just projects --json` 给出，项目约束由 `scripts/doctor.sh` 自动校验（包源锁定官方注册表、git 身份、lockfile 无公司源、TS/Go/Rust 命名一致），具体执行内容看 `scripts/task.sh`。
- 硬约束清单见 `AGENTS.md`，以 `AGENTS.md` 和本文件为准，不靠会话里口头交代。

## 约定

### 目录与任务分发

- 可运行的东西放 `apps/<kebab-case>`，可复用的库放 `packages/<kebab-case>`。
- `scripts/task.sh` 自动发现 `apps/*`、`packages/*`，按项目中的 manifest 分发：
  - `package.json` → TS/JS 项目，`pnpm run <task>`，只执行存在的同名脚本；
  - `go.mod` → `go mod download` / `go build ./...` / `go test ./...` / `go vet ./...` / `gofmt -l -w .`；
  - `Cargo.toml` → `cargo fetch` / `cargo build` / `cargo test` / `cargo clippy --all-targets -- -D warnings` / `cargo fmt`；
  - 新增语言（如 Python `pyproject.toml`）在 `scripts/task.sh` 里加一个分支即可。
- 每个项目目录自包含，不跨语言共享依赖；跨项目引用用各自生态原生方式：
  - TS：`"@homeworld/xxx": "workspace:*"`，被依赖的库放 `packages/`；
  - Go：module 路径 `github.com/gaorun/homeworld/<apps|packages>/<name>`，需要联合开发时在仓库根加 `go.work` 或 `replace`；
  - Rust：`Cargo.toml` 用 path 依赖或 workspace。

### TypeScript

- 包名 `@homeworld/<目录名>`，`private: true`，`"type": "module"`，每个包有自己的 `tsconfig.json`（extends 根 `tsconfig.base.json`，`include: ["src"]`）。
- Node >= 24 直接运行 `.ts`（类型擦除），不依赖 tsx 或编译产物；`tsconfig.base.json` 开了 `erasableSyntaxOnly` 保证语法可擦除。
- 库的 `exports` 直接指向 `./src/index.ts`；相对导入必须带 `.ts` 后缀。
- 类型检查用 `check` 脚本（`tsc --noEmit`），测试用内置 `node --test`。

### 新建项目

- TS CLI：照 `apps/hello-cli` 复制一份，改 `package.json` 的 name/bin 和目录名，然后 `just install`。
- TS 库：照 `packages/greeting` 复制一份。
- Go：`mkdir -p apps/<name> && cd apps/<name> && go mod init github.com/gaorun/homeworld/apps/<name>`。
- Rust：`cargo new apps/<name>`。

### 包源

- 仓库内 `.npmrc` 锁定 `registry=https://registry.npmjs.org/`，覆盖本机 `~/.npmrc` 的公司源；npm / pnpm / yarn 在本仓一律走 npm 官方注册表。不要改回公司源，也不要提交带公司源 tarball 地址的 lockfile。

### Git

- 本仓库提交身份固定为 `run.gao <run.gao1993@gmail.com>`，写在仓库 local config 里（`.git/config`），优先于全局 includeIf。
- 远端：`github.com/gaorun/homeworld`（个人 GitHub 账号 `gaorun`）。
