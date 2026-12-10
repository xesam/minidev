# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

`{{name}}` 是微信小程序自定义组件。本仓库同时作为 `@mini-dev` 小程序 UI 组件库的**标准模板**：单组件平铺的 `libs/` 结构、共享基座 `_Component`、独立平台示例工程、统一工具链。组件库**不跨平台**——每个平台是独立仓库，从本模板实例化而来；本仓库 = 微信端。

## 仓库结构

```
libs/                       # 组件源码（package.json miniprogram:"libs"）
  _Component.js             # 共享基座工厂（所有组件的 options/外部类都在这里管）
  index.js                  # 首组件（= {{component}}）注册；兼作包 main 入口
  index.json / index.wxml / index.wxss
  index.d.ts                # 首组件类型声明；兼作包 types 入口
  <name>/                   # 第二个组件起，每个一个子目录
sample-{{component}}-wechat/  # 微信示例工程，file:.. 本地依赖本包
package.json / tsconfig.json / .eslintrc.cjs / .prettierrc.json / commitlint.config.cjs / .changeset/ .husky/
```

根目录是**纯 npm 包**（不自带 demo）。示例在独立的 `sample-{{component}}-{platform}/` 工程，通过 `"{{name}}": "file:.."` 本地依赖本包，再在各平台 IDE 走"构建 npm"消费。

## 常用命令

- `npm run lint` — eslint 检查 `libs/`
- `npm run format` / `npm run format:check` — prettier 格式化 / 校验
- `npm run typecheck` — `tsc --noEmit` 校验 `.d.ts`
- `npm run changeset` / `version` / `release` — changeset 增量 / 升版本 / 发布
- 示例运行：`cd sample-{{component}}-wechat && npm install`，用微信开发者工具打开该目录 → 工具-构建 npm → 模拟器看效果。

## 架构要点

### 共享基座 `libs/_Component.js`

`_Component` 包装全局 `Component()`，为每个组件注入统一默认，**组件的 options 与外部样式类都在这里管，不要在组件 `index.js` 里重复声明**：

- `externalClasses`：注入 `mini-class`、`ui-class`
- `options`：`virtualHost: true`、`styleIsolation: 'isolated'`、`multipleSlots: true`、`pureDataPattern: /^\$_/`（`$_` 前缀的 data 为纯数据，不进视图）
- 返回 `Component(opts)`，便于组合

组件 `index.js` 只写 `const {_Component} = require('./_Component'); _Component({ properties, methods })`（首组件在 `libs/` 根）；子目录组件写 `require('../_Component')`。

### 多组件与"构建 npm"平铺（关键）

微信"构建 npm"会把 `miniprogram` 字段目录（`libs/`）的**内容平铺**到 `miniprogram_npm/<pkg>/` 根，`libs/` 这层目录被剥离。因此：

- `libs/index.*` → `miniprogram_npm/{{name}}/index.*`（首组件在包根）
- `libs/_Component.js` → `miniprogram_npm/{{name}}/_Component.js`
- `libs/index.js` 里的 `require('./_Component')` 平铺后仍成立（两者都在包根）
- **首组件消费路径**：`usingComponents` 写 **`{{name}}`**（根，包名一致，存量依赖方零改动）
- **新增组件**：放 `libs/<name>/`，消费方写 `{{name}}/<name>`（`libs/` 被平铺，子路径无 `libs/` 前缀）；其 `index.js` 用 `require('../_Component')` 引基座

### 类型声明

`libs/index.d.ts` 声明首组件属性/事件类型，依赖 `miniprogram-api-typings`（`WechatMiniprogram` 命名空间），兼作包 `types` 入口。`tsconfig.json` 校验 `.d.ts`。

## 约定

- 组件 options 与外部样式类只在 `libs/_Component.js` 声明，组件 `index.js` 不重复。
- 源码用 CJS（`require`/`module.exports`），不用 ESM。`module.exports` 仅供 JS 消费者二次封装基座；作为组件被 `usingComponents` 加载时微信组件系统忽略它。
- 提交信息遵循**约定式提交** `type(scope): subject`（`feat({{component}}): ...`、`fix({{component}}): ...`、`docs(readme): ...`、`chore(tooling): ...`），由 commitlint 强制；husky `pre-commit` 跑 lint-staged，`commit-msg` 跑 commitlint。
- 版本与 CHANGELOG 由 changeset 流程驱动（`npm run changeset` → `npm run version` → `npm run release`），不手工 version commit。
- 发布包只含 `libs/`（`package.json` 的 `files: ["libs"]` 白名单）；示例与配置不进发布包。
- README 是公共组件 API 的事实来源，改属性/事件需同步 README 的属性表/事件表（格式见 `minidev-ui-modal/README.md`）。
- 新平台（alipay/douyin）是独立仓库，不在此仓库建示例；命名约定 `sample-{组件}-{平台}`，见 README。

## 兄弟项目参考

共享基座形状参考 `minidev-ui-modal/libs/_Component.js`；多组件聚合参考 `minidev-ui-states-view/libs/index.js`（老项目，仅参考 `libs/` 代码结构，工程层面套本模板）。
