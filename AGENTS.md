# AGENTS.md

homeworld 是 AI 优先的多语言 monorepo。本文件是仓库级硬约束，动任何东西前先读完；完整说明见 README.md。

## 硬约束

- 目录：可运行项目只放 `apps/<kebab-case>`，可复用库只放 `packages/<kebab-case>`；根目录不放业务代码。每个项目自包含，保留原生 manifest（`package.json` / `go.mod` / `Cargo.toml`）。
- 任务入口只有 `just`：`just install|build|test|check|lint|fmt|verify|doctor|projects`，由 `scripts/task.sh` 按生态分发。不得另起入口，也不得擅自引入 turbo / nx / moon / bazel。
- 验证门禁：改完代码先跑 `just verify [目录...]`（内部先跑 `just doctor`），全部通过才算完成；新增项目后跑 `just projects` 确认已被发现。不得用 `--no-verify` 绕过钩子。
- 包源：仓库内 `.npmrc` 锁定 `registry=https://registry.npmjs.org/`，不得修改；不得提交含公司源（`amh-group`）地址的 lockfile。装包只用 pnpm，不用 npm / yarn 生成另一份 lockfile。
- TS 约定：包名 `@homeworld/<目录名>`、`private: true`、`"type": "module"`；Node >= 24 直接运行 `.ts`（类型擦除），不引入 tsx / ts-node / 编译产物链；相对导入带 `.ts` 后缀；不得关闭 `tsconfig.base.json` 的 `erasableSyntaxOnly`。
- Go 项目 module 路径固定 `github.com/gaorun/homeworld/<apps|packages>/<name>`；Rust 项目 package name 与目录名一致。
- Git：提交身份固定 `run.gao <run.gao1993@gmail.com>`（仓库 local config），不得改动。未经用户明确要求不要 commit / push / 建分支 / rebase / reset；多行提交说明用 `git commit -F <文件>`。
- 文档同步：改动目录结构、任务或技术栈后，同步更新 README.md 与本文件。
- 范围：只做用户要求的事，不顺手重构无关代码、不擅自改根配置、不删已有约束。

## 常用命令

```sh
just verify [目录...]   # 统一验证门禁：doctor + build + check + test + lint
just doctor             # 校验仓库级约束（包源、身份、lockfile、项目清单）
just projects --json    # 机器可读的项目清单
just --list             # 全部任务
```

## 新增项目

- TS CLI / 库：复制 `apps/hello-cli` 或 `packages/greeting`，改目录名和 `package.json` 的 name，然后 `just install`、`just verify`。
- Go：`mkdir -p apps/<name> && cd apps/<name> && go mod init github.com/gaorun/homeworld/apps/<name>`。
- Rust：`cargo new apps/<name>`。
- 新语言：先在 `scripts/task.sh` 加分支、在 `scripts/doctor.sh` 加校验，再在 README.md 记录。
