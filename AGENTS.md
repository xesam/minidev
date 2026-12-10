# AGENTS.md

本文件为在本仓库工作的 AI coding agent 提供指引。

## 这是什么

`@mini-dev` 的**文档与示例仓**：仓库主体是 `README.md` 里的工具箱总览；`examples/` 下的示例只是可运行样板，不承担说明职责。各库源码在各自独立仓库维护（见 README「包总览」的仓库列），本仓库不发布 npm 包。

## 硬性约定

### 不接入 CI

**本项目无需 CI，不要新增任何 CI 配置。**

### 示例依赖边界

- 示例运行时依赖只放在 `examples/<name>/miniprogram/package.json`，用 npm 安装在该目录内；**不要**把 `miniprogram/` 纳入 pnpm workspace 或做依赖提升——微信开发者工具「构建 npm」按 `miniprogramRoot` 内的 `package.json` / `node_modules` 工作，依赖被提升出去会导致构建失败。
- 示例依赖 `@mini-dev/*` 的 npm 发布版，不依赖本地库源码。
- 微信开发者工具打开的是示例根目录（含 `project.config.json` 的那一层），不是 `miniprogram/`。

### 目录与文档

- `README.md`：工具箱总览，仓库核心内容；示例相关内容只放在文末「示例」小节，不占用正文章节。
- `examples/<name>/`：自包含的小程序示例工程；新增示例后同步更新根 README 文末的「示例」列表与根 `package.json` 的脚本路径。
- 根 `package.json`：只放仓库工具链与编排脚本，保持 `private: true`，不要发布。

## 常用命令

```bash
pnpm install
pnpm install:examples
pnpm typecheck
```

## 提交信息

中文描述，沿用 Conventional Commits 前缀（`feat:` / `fix:` / `docs:` / `chore:` / `refactor:`），例如 `docs(readme): ...`。
