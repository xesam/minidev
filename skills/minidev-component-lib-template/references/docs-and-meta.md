# 文档与元信息

提炼自 `@mini-dev/modal`。

## README.md —— 组件 API 的事实来源

**格式以 `@mini-dev/modal` 的 README 为范本**（`minidev-ui-modal/README.md`）：编号章节、API 用表格、消费者文档与"作为模板使用"分章。带占位符的骨架见 [templates/README.md](../templates/README.md)，下面只列格式要求。

章节结构：

1. **安装** — `npm install`。
2. **快速上手** — 2.1 构建 npm（`libs/` 平铺到 `miniprogram_npm/<pkg>/` 根）/ 2.2 声明组件（`usingComponents`）/ 2.3 基础用法（页面 `index.js` + `index.wxml`）。
3. **API 参考** — **属性表**（属性 / 类型 / 默认值 / 说明）、**事件表**（事件 / 触发时机）、**插槽**。
4. **使用示例** — 多个典型场景（4.1/4.2/…）。
5. **平台示例工程** — `sample-{{component}}-wechat/`，`file:..` 依赖，开发者工具打开该目录 → 构建 npm。
6. **作为模板使用** — 面向"以此仓库新建组件库"的使用者：6.1 目录结构 / 6.2 共享基座 `_Component` / 6.3 多组件扩展 / 6.4 各平台示例命名约定。
7. **开发与工具链** — 命令表（lint/format/typecheck/changeset/version/release）+ 约定式提交 + husky + 类型声明。
8. **Changelog** — changeset 流程生成（`npm run version`），不手写。

要点：

- **API 用表格**（属性表 / 事件表），不要平铺成 bullet "可选配置项"——表格列固定（属性/类型/默认值/说明），改 `properties`/`triggerEvent` 时同步改表。
- **README 是公共组件 API 的事实来源**：改 `properties`/`triggerEvent` 必须同步 §3 的表。
- **消费者文档（§1-5）与模板复用文档（§6-7）分章**：§1-5 给组件使用者，§6-7 给"以此仓库为模板新建组件库"的人。开篇用 blockquote 指向 §6/§7，让模板复用者一眼看到入口（见 ui-modal README 顶部）。

## CLAUDE.md

`@mini-dev/modal` 的 CLAUDE.md 是范本：仓库职责、仓库结构、常用命令、架构要点（共享基座、多组件与平铺、组件本身、类型声明）、约定、兄弟项目参考。建议照其结构写一份。

## LICENSE

`@mini-dev/modal` 的 `package.json` 声明 `MIT` 但**无 LICENSE 文件**。MIT 法律上要求随包附带版权声明。建议加一个 LICENSE 文件（npm 会自动打进包，即使 `files: ["libs"]` 白名单也会自动附带 LICENSE/README/CHANGELOG/package.json）。模板见 [templates/LICENSE](../templates/LICENSE)——这条是"建议补充"，`minidev-ui-modal` 现状也没加。

## .gitignore（模板）

```
.idea
*.iml
node_modules
miniprogram_npm
.DS_Store
project.private.config.json
```

`miniprogram_npm/` 是开发者工具「构建 npm」产物，不入版本。`project.private.config.json` 是本地私有配置。

## .npmignore

**不需要**。`files: ["libs"]` 白名单已确保只发 `libs/`，sample/配置/dotfile 都不会进包。npm 自动附带 `package.json`/`README`/`LICENSE`/`CHANGELOG`。`@mini-dev/modal` 就没有 `.npmignore`。

> `@mini-dev/chat-views` 用 `.npmignore` 兜底却漏排 `sample*` 导致 demo 泄漏——那是它 `files` 字段也缺失的双重问题。本模板用 `files: ["libs"]` 白名单从根上避免。

## package-lock.json

- 进 git（锁版本）。
- `prettier` 忽略（`.prettierignore` 的 `*.lock`）。
- 不需要 `.npmignore` 排除——`files` 白名单已排除它。

## .changeset/

- `.changeset/config.json` —— changeset 配置，含 `"access": "public"`（scoped 包发布公开）。
- `.changeset/README.md` —— changeset 说明（`@changesets/cli init` 生成）。

详见 [package-fields.md](package-fields.md) 的 scripts 与 [lint.md](lint.md) 的工具链。
