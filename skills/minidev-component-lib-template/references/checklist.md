# 现有项目对照检查清单

以 `@mini-dev/modal`（`minidev-ui-modal`，自称标准模板）为基准。逐项对照一个现有小程序组件库，标出"缺了/错了"并按指引修复。

## 1. 目录结构（对照 [layout.md](layout.md)）

- [ ] `libs/` 下组件是四件套（`index.js/json/wxml/wxss`）+ `index.d.ts` + `_Component.js`。
- [ ] **单组件平铺在 `libs/` 根**（`libs/index.*`）；多组件署名组件在根、其余在 `libs/<name>/`。**常见错**：单组件也建子目录，或所有组件都塞子目录、`libs/index.*` 缺失（署名组件不在根，存量依赖方消费路径变长）。
- [ ] 有共享基座 `libs/_Component.js`，统一管 `externalClasses`/`options`；组件 `index.js` 不重复声明 options。**常见错**：无基座，options 散落各组件（`@mini-dev/chat-views` 的问题）。
- [ ] 源码是 **CJS**（`require`/`module.exports`），不是 ESM。**常见错**：用 `export const`（`@mini-dev/chat-views`）。
- [ ] 命令式句柄/缓存用 `$_` 前缀（`pureDataPattern: /^\$_/`），不是 `_` 前缀。

## 2. package.json（对照 [package-fields.md](package-fields.md)）

- [ ] `miniprogram: "libs"`（源码目录，不是 `dist`）。
- [ ] `main: "libs/index.js"`、`types: "libs/index.d.ts"`。
- [ ] `files: ["libs"]` 白名单。**常见错**：缺 `files`（靠 `.npmignore` 兜底却漏排 sample → demo 泄漏，`@mini-dev/chat-views`）。
- [ ] `scripts` 含 `lint`/`format`/`format:check`/`typecheck`/`changeset`/`version`/`release`/`prepare`。
- [ ] `lint-staged` 配置 + `prepare: "husky"`。
- [ ] `repository`/`homepage`/`bugs`/`description`/`keywords`（含 `miniprogram`）齐全。
- [ ] 不含 `module`/`exports`/`build`/`test`/`publishConfig.access` 等逻辑库字段。**常见错**：混入 tsdown/jest 脚本或 `publishConfig`（`access` 应在 `.changeset/config.json`）。

## 3. 样例与联调（对照 [sample.md](sample.md)）—— 自动模式

- [ ] sample 依赖写 `"@mini-dev/xxx": "file:.."`，不是版本号。**常见错**：版本号 pin，sample 跑已发布版（`@mini-dev/chat-views`）。
- [ ] sample `project.config.json` 的 `packNpmManually: false` + `packNpmRelationList: []`（自动模式）。
- [ ] 微信开发者工具**直接打开 sample 目录**，不是仓库根。**常见错**：打开仓库根却无根 `project.config.json`，或误加根 `project.config.json` 配 manual 模式（本模板用自动模式即可）。
- [ ] sample 命名 `sample-{组件}-{平台}`，一仓库一平台。
- [ ] 改 `libs/` 后重新「构建 npm」能反映到 sample（端到端验证）。
- [ ] sample 的 `project.config.json` `appid` 留占位符 `your-appid`；真实 appid 放 gitignore 的 `project.private.config.json`（不进版本库）。

## 4. 代码风格（对照 [lint.md](lint.md)）

- [ ] `.eslintrc.cjs` **真启用** `eslint:recommended`，不是 `extends` 注释掉 + `rules: {}`。**常见错**：假启用（`@mini-dev/chat-views`）。
- [ ] `sourceType: 'commonjs'`（组件源码 CJS）。
- [ ] `globals` 声明 `wx`/`App`/`Page`/`Component`/`Behavior`/`getCurrentPages`/`getApp` 等。
- [ ] `ignorePatterns` 排除 `sample-*/node_modules`、`miniprogram_npm`。
- [ ] `.prettierrc.json` + `.prettierignore`（`*.wxml` 必须忽略）。
- [ ] husky `pre-commit`（lint-staged）+ `commit-msg`（commitlint）就位；`commitlint.config.cjs` extends conventional。
- [ ] `npx eslint libs` 能跑且有实际规则触发。

## 5. 类型声明（对照 [layout.md](layout.md)）

- [ ] 有手写 `libs/index.d.ts`，`package.json.types` 指向它。
- [ ] `tsconfig.json` `noEmit: true`、`include: ["libs/**/*.d.ts"]`、`types: ["miniprogram-api-typings"]`。
- [ ] `npm run typecheck` 通过。**常见错**：无 `.d.ts`，JS 消费者无类型提示（`@mini-dev/chat-views` 完全没类型）。

## 6. 文档与元信息（对照 [docs-and-meta.md](docs-and-meta.md)）

- [ ] README 按 `minidev-ui-modal` 格式：编号章节（安装/快速上手/API 参考/使用示例/平台示例/作为模板使用/工具链/Changelog），API 用**属性表 + 事件表**（非 bullet "可选配置项"）；改属性/事件同步改表。**常见错**：README 只有占位或 API 平铺成 bullet（`@mini-dev/chat-views`）。
- [ ] （建议）LICENSE 文件存在（`@mini-dev/modal` 也缺，建议补）。
- [ ] `.gitignore` 含 `node_modules`/`miniprogram_npm`/`project.private.config.json`。
- [ ] 无 `.npmignore`（`files: ["libs"]` 白名单足够）。**常见错**：用 `.npmignore` 兜底却漏排 sample（`@mini-dev/chat-views`）。
- [ ] `.changeset/config.json` 存在且 `"access": "public"`。
- [ ] CLAUDE.md 存在（结构参考 `minidev-ui-modal/CLAUDE.md`）。

## 7. 端到端验证

联调验证步骤（lint + typecheck + sample install + 微信开发者工具构建 npm/预览）见 [sample.md「验证」](sample.md#验证)。本节不重列。

## 常见历史偏差速查（带反例）

| 现象 | 可能原因 | 修复 |
|---|---|---|
| 改 libs 后 sample 不变 | sample 依赖用版本号 pin | 改 `file:..`，自动模式 |
| 「构建 npm」报找不到组件 | 打开错目录 / `miniprogram` 指错 / 误用 manual 模式 | 直接打开 sample 目录，`miniprogram: "libs"`，`packNpmManually: false` |
| npm 包里混进 sample | 缺 `files: ["libs"]`，靠 `.npmignore` 漏排 | 加 `files: ["libs"]` 白名单 |
| `npx eslint .` 永远通过 | `extends` 注释掉、`rules: {}` 假启用 | 真启用 `eslint:recommended` |
| 源码 `export const` ESM | 混了 lib-template 习惯 | 改 CJS（`require`/`module.exports`） |
| 组件 options 散落各处 | 无 `_Component.js` 共享基座 | 抽 `libs/_Component.js`，统一注入 |
| 纯数据键用 `_` 前缀 | `pureDataPattern` 写成 `/^_/` | 本模板用 `/^\$_/`（`$_` 前缀） |
| JS 消费者无类型 | 无 `index.d.ts`/`miniprogram-api-typings` | 手写 `.d.ts` + `tsconfig` `tsc --noEmit` |
| 手工 version commit | 无 changeset | 接 changeset 流程，`access:public` 在 `.changeset/config.json` |
| scoped 包发布为私有 | `access` 未设 | `.changeset/config.json` 的 `access: "public"` |
| README 无 API 表 | 未把 README 当 API 事实来源 | 补属性表/事件表并随属性同步 |
