---
name: minidev-logic-lib-template
description: Scaffold or audit a WeChat/Alipay/Douyin mini-program (小程序) JS library project — the full engineering template (tsdown dual CJS+ESM build with deps inlined, dist type-markers, miniprogram field, jest+esbuild tests, eslint/prettier, per-platform sample projects with a root project.config.json for devtools npm-build debugging, README/LICENSE/CLAUDE.md). Use when creating a new mini-program-consumable JS library, or checking/adjusting an existing mini-program library project's engineering setup against the template. Builds on npm-publish-config and minidev-npm-publish-config; only adds the library-project template delta.
---

# minidev Logic Library Template

## Goal

提供一份"能被小程序『构建 npm』消费的 JS 库"的**工程模板**，两条用途：

- **scaffold** —— 从零搭建一个新库工程。
- **audit** —— 对照检查现有小程序库项目的工程配置，定位缺失/错误的文件、字段、配方。

聚焦「库的工程化」：构建、打包、测试、样例联调、代码风格、文档。**不**涉及业务页面/UI 组件脚手架，**不**涉及 CI/发布自动化（见 `publish-android` / 各平台发布 skill 的边界）。

## 参考实现

两个基准样本，分别代表 JS 库与 TS 库：

- **`@mini-dev/hook`**（源仓库 `minidev-hook`，与本 wiki 同级：`../minidev-hook`）—— JS 库样本。有运行时依赖（`object-hook`），靠内联打包成零依赖单文件；带三平台 sample 做本地联调。核心工程实践已提炼进 references。
- **`@mini-dev/unipath`**（源仓库 `unipath`，与本 wiki 同级：`../unipath`）—— TS 库样本。零运行时依赖的纯逻辑库，双格式 + dts 各自跟随 pass，`test:dist` 冒烟脚本验证双格式产物。TS 相关细节（dts/exports.types/tsconfig.verbatimModuleSyntax）直接看它，不在这里重复。

- 源码用标准 ESM（`import/export`）。
- 双格式构建（CJS + ESM），把依赖**内联打包**成零外部依赖单文件——同一份产物既能被 Node/打包器 `require/import`，又能被小程序「构建 npm」直接消费，无需小程序侧解析库的依赖树。
- `dist/cjs`、`dist/esm` 各放目录级 `package.json` 标记 `{type}`，避免 dual-package hazard。
- `package.json` 加 `miniprogram: dist/cjs/index.js`（完整文件路径，与 `main` 同一 CJS 入口），让微信 / 支付宝 / 抖音开发者工具「构建 npm」都能取到产物——目录形式只有微信认。
- 每平台一个 `sample-*` 工程 + 根 `project.config.json` 做本地 devtools 联调。
- jest + esbuild transform 测 ESM 源码；eslint + prettier 仅编辑器集成。

## 与既有 skill 的边界

| 主题 | 由谁负责 | 本 skill 做什么 |
|---|---|---|
| 通用 tsdown 双格式打包、`exports`/`types`、产物布局、target 兼容 | [`npm-publish-config`](../npm-publish-config/SKILL.md) | 在 build/package-fields 里**引用**其约定，不重写 |
| `miniprogram` 字段 + 小程序关键词 + CJS 纯度检查 | [`minidev-npm-publish-config`](../minidev-npm-publish-config/SKILL.md) | 同上，引用而非重写 |
| **依赖内联打包**（`noExternal`/unbundle 成零依赖单文件） | 本 skill | 这是 @mini-dev/hook 的核心招式，既有 skill 不含 |
| **sample 工程 + 根 project.config.json 联调** | 本 skill | 既有 skill 不含 |
| jest + esbuild 测试、eslint/prettier、README/CLAUDE.md 骨架 | 本 skill | 既有 skill 不含 |

执行时若涉及 TS 类型声明（`.d.ts`）、`exports` 的 `types` 条件排序、`attw`/`publint` 验证等细节，**先读 `npm-publish-config` 的对应章节**，不要在这里另造一套。

## Workflow

### 路径 A：scaffold（新库）

1. 建空目录，按 [templates/](templates/) 拷贝文件，把 `{{name}}`（包名，如 `@mini-dev/xxx`）、`{{description}}`、`{{author}}`、`{{owner}}`、`{{repo}}` 替换为实际值。`appid` 不用替换——sample 的 `project.config.json` 留占位符 `your-appid`，真实 appid 由开发者在本地 gitignore 的 `project.private.config.json` 里填（见 [references/sample.md](references/sample.md)）。
2. 按 [references/build.md](references/build.md) 落地 `tsdown.config.js`（双格式 + 依赖内联 + dist 标记）。
3. 按 [references/package-fields.md](references/package-fields.md) 填 `package.json` 字段。
4. 按 [references/test.md](references/test.md) 接 jest + esbuild transform。
5. 按 [references/lint.md](references/lint.md) 放 eslint/prettier dotfile。
6. 按 [references/sample.md](references/sample.md) 建一个最小 sample 工程（默认微信）+ 根 `project.config.json`。
7. 按 [references/docs-and-meta.md](references/docs-and-meta.md) 写 README/LICENSE/CLAUDE.md，分好 `.gitignore`（`files` 白名单已足够，无需 `.npmignore`）。
8. 按 [references/checklist.md](references/checklist.md) 的「验证」一节跑一遍验证。

### 路径 B：audit（现有项目）

直接拿 [references/checklist.md](references/checklist.md) 逐项对照——分 7 节（构建/字段/测试/风格/样例/文档/验证），每节带"常见错"提示，末尾有「常见历史偏差速查」表。本 skill 不在 SKILL.md 重列坑点；坑点事实来源是 checklist，关键构建机制见 [build.md](references/build.md)。

## 约束

- 只做最小必要改动；已正确的部分不重配。
- 涉及通用打包/发布细节时引用 `npm-publish-config` / `minidev-npm-publish-config`，不重写。
- 改动后务必构建 + 验证，并如实报告结果（失败就贴输出）。
