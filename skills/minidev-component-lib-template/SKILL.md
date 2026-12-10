---
name: minidev-component-lib-template
description: Scaffold or audit a WeChat mini-program (小程序) custom-component library that ships SOURCE directly (no build, no dist) — the @mini-dev standard template: single-component flat libs/ layout with shared _Component base factory, CJS source, hand-written .d.ts + miniprogram-api-typings, files:["libs"] whitelist, sample-{component}-{platform} project opened directly in WeChat DevTools with automatic 构建 npm (packNpmManually:false + file:.. dependency), eslint:recommended (commonjs, mini-program globals) + prettier, changeset/husky/commitlint/lint-staged toolchain. Use when creating a new mini-program UI component library or checking/adjusting an existing one. Sibling to minidev-logic-lib-template (built JS/TS logic libraries); this one covers source-shipping component libraries.
---

# minidev Component Library Template

## Goal

提供一份"小程序自定义组件库（源码直发型）"的**工程模板**，两条用途：

- **scaffold** —— 从零搭建一个新组件库工程。
- **audit** —— 对照检查现有组件库项目的工程配置，定位缺失/错误。

## 参考实现（基准）

**`@mini-dev/modal`**（源仓库 `minidev-ui-modal`，与本 wiki 同级：`../minidev-ui-modal`）—— 这是 `@mini-dev` 小程序 UI 组件库**自称的"标准模板"**（见其 CLAUDE.md/README）。本 skill 即以它为基准提炼。它示范了：

- 单组件平铺布局：`libs/index.{js,json,wxml,wxss,d.ts}` + `libs/_Component.js`（共享基座）。（`libs/i.wxs` 为可选 wxs 助手，模板未预置，见 layout.md。）
- CJS 源码（`require`/`module.exports`），`eslint sourceType: 'commonjs'`。
- 共享基座 `libs/_Component.js`：包装 `Component()`，统一注入 `externalClasses: ['mini-class','ui-class']` + `options: { virtualHost, styleIsolation:'isolated', multipleSlots, pureDataPattern: /^\$_/ }`。
- 手写 `libs/index.d.ts` + `miniprogram-api-typings`，`tsc --noEmit` 校验类型。
- `files: ["libs"]` 白名单（无 `.npmignore`）。
- 自动模式联调：`sample-modal-wechat/` 用 `"@mini-dev/modal": "file:.."`，`packNpmManually: false`，直接用微信开发者工具打开 sample 目录。
- 工具链：changeset（版本/CHANGELOG/发布，`access:public` 在 `.changeset/config.json`）+ husky + commitlint + lint-staged。

**注意**：`minidev-ui-modal` 仓库**只有一个组件**，示范的是**单组件平铺布局**。多组件有两种实证组织（见 [references/layout.md](references/layout.md) "多组件"）：

- **方式 A**（modal README 描述，推荐）：署名组件在 `libs/` 根 + 其余在 `libs/<name>/` 子目录。
- **方式 B**（兄弟项目 `minidev-ui-states-view` 实证）：全部子目录 + `libs/index.js` 纯 JS 工厂聚合 + `libs/StateBehaviors.js` 共享 `Behavior()`。适合一组带 relations 的对等组件。`minidev-ui-states-view` 是老项目，只参考其 `libs/` 代码结构、工程层面仍套本模板——详见 layout.md。

本 skill 默认教单组件，多组件作为 layout.md 里的两种扩展方式。

## 与 minidev-logic-lib-template 的边界

| 维度 | minidev-logic-lib-template | 本 skill |
|---|---|---|
| 产物 | JS/TS **逻辑库**（被 `require`/`import` 调函数） | **组件库**（被 `usingComponents` 注册标签） |
| 构建 | tsdown 双格式 + 依赖内联 | **无构建**，直发源码 |
| 源码模块 | ESM（`import`/`export`） | CJS（`require`/`module.exports`） |
| `miniprogram` 指向 | `dist/cjs`（构建产物） | `libs`（源码目录） |
| 联调模式 | manual（根 `project.config.json` + `packNpmRelationList`） | **automatic**（直接打开 sample 目录，`packNpmManually: false`） |
| 平台 | 一仓库多平台 sample | **一平台一仓库**，`sample-{组件}-{平台}` |
| 测试 | jest + esbuild | 无单测，靠 sample 真机预览 |
| 发布 | 手工 version commit | changeset 流程 |

**判断该用哪个 skill**：产物是"被 `require` 调用的函数/对象" → lib-template；产物是"被 `usingComponents` 注册的标签" → 本 skill。不要混用。

## Workflow

### 路径 A：scaffold（新组件库）

1. 按目录结构（[references/layout.md](references/layout.md)）建 `libs/`：单组件平铺 `libs/index.*` + `libs/_Component.js`；多组件则首组件在根、其余在 `libs/<name>/`。
2. 按 [references/package-fields.md](references/package-fields.md) 填 `package.json`（`miniprogram: "libs"`、`files: ["libs"]`、changeset/husky 脚本）。
3. 按 [references/sample.md](references/sample.md) 建 `sample-{组件}-wechat/`（`file:..` 依赖、自动模式 `packNpmManually: false`），微信开发者工具打开该目录。
4. 按 [references/lint.md](references/lint.md) 放 eslint（`sourceType: 'commonjs'` + 小程序 globals）+ prettier + `.prettierignore` + husky/commitlint/lint-staged。
5. 按 [references/docs-and-meta.md](references/docs-and-meta.md) 写 README（**组件 API 事实来源**）、CLAUDE.md、`.gitignore`；按 [references/layout.md](references/layout.md) 写 `libs/index.d.ts` + `tsconfig.json`。
6. 按 [references/checklist.md](references/checklist.md) 的验证一节跑一遍（`npm run lint && npm run typecheck` + 开发者工具「构建 npm」+ 预览 sample）。

### 路径 B：audit（现有组件库）

拿 [references/checklist.md](references/checklist.md) 逐项对照——分 7 节，每节带"常见错"提示（含 `@mini-dev/chat-views` 反例），末尾有「常见历史偏差速查」表。本 skill 的关键机制（构建 npm 平铺、联调三件套、CJS 源码、`pureDataPattern: /^\$_/`、首组件在根、`access` 在 changeset、一平台一仓库）分别在 [layout.md](references/layout.md) 与 [sample.md](references/sample.md) 讲透，SKILL.md 不重列。

## 约束

- 只做最小必要改动；不引入构建步骤（组件库就该直发源码）。
- 涉及通用打包/发布细节（仅当以后要加构建产物时）引用 [`npm-publish-config`](../npm-publish-config/SKILL.md) / [`minidev-npm-publish-config`](../minidev-npm-publish-config/SKILL.md)，默认用不到。
- 改动后跑 `npm run lint && npm run typecheck` + 微信开发者工具「构建 npm」预览 sample 验证，如实报告结果。
