# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

`{{name}}` 是 {{description}}。

整个库的核心是 `src/index.js`。直接读它，没有别的实现面。

## Commands

- Run tests: `npm test` (runs `jest` against `tests/`)
- Run a single test: `npx jest -t "<test name>"`
- Build: `npm run build` (tsdown → `dist/cjs` + `dist/esm`)
- No build step is required to consume the lib——发布产物已构建好；本地开发改源码后跑 `npm run build` 出新产物。
- No lint/format scripts are wired into `package.json`; `.eslintrc.cjs` and `.prettierrc.json` exist for editor integration only — run `npx eslint .` / `npx prettier --check .` directly if needed.

## Architecture

- 源码 `src/index.js` 用标准 ESM（import/export），由 tsdown 构建成双格式产物（CJS + ESM），运行时依赖内联进单文件。
- 产物布局：`dist/cjs/`（CommonJS，含 `package.json: {"type":"commonjs"}`）+ `dist/esm/`（ESM，含 `package.json: {"type":"module"}`）。
- `package.json` 的 `miniprogram: "dist/cjs/index.js"`（完整文件路径，与 `main` 同一 CJS 入口）让微信 / 支付宝 / 抖音开发者工具「构建 npm」都能取到产物。

## Samples

`sample-wechat/` 是微信小程序样例工程，通过 `file:..` 依赖本库。在微信开发者工具里打开**仓库根目录**（根 `project.config.json` 的 `miniprogramRoot` 指向 `sample-wechat/`），「工具 → 构建 npm」后即可联调。样例不进 npm 包（`files: ["dist","README.md"]` 白名单已排除），仅用于本地手测，无自动化测试。

## Testing conventions

若库在模块加载时捕获全局 `App`/`Page`/`Component`，测试需在每用例前 stub 全局并 `jest.resetModules()` 重新加载源码，`afterEach` 清理。详见 `references/test.md`。
