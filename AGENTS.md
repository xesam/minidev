# AGENTS.md

本文件为在本仓库工作的 AI coding agent 提供指引。

## 这是什么

`@mini-dev` 的**文档与示例仓**：主体是 `README.md` 里的工具箱总览，外加 `wiki/` 三端取证库、`skills/` 对外服务、`fixtures/` 复测工程与 `examples/` 可运行示例。各库源码在各自独立仓库维护（见 README「包总览」的仓库列），本仓库不发布 npm 包。

## 硬性约定

### 不接入 CI

**本项目无需 CI，不要新增任何 CI 配置。**

### 示例依赖边界

- 示例运行时依赖只放在 `examples/<name>/miniprogram/package.json`，用 npm 安装在该目录内；**不要**做依赖提升或软链到仓库根——微信开发者工具「构建 npm」按 `miniprogramRoot` 内的 `package.json` / `node_modules` 工作，依赖被提升出去会导致构建失败。
- 示例依赖 `@mini-dev/*` 的 npm 发布版，不依赖本地库源码。
- 微信开发者工具打开的是示例根目录（含 `project.config.json` 的那一层），不是 `miniprogram/`。

### 目录分工与文档约定

```
README.md     唯一首页：工具箱 + 取证 + 技能 + 示例
wiki/         三端取证库：claims/（25 条，一条一结论）+ 索引；规则见 wiki/AGENTS.md
skills/       对外服务：给 agent/人用的工作流与工程模板
fixtures/     复测工程：给脚本跑的断言壳，不是示例
tools/        仓库级脚本：check.sh / verify.sh / run-fixture.sh / coverage.sh
examples/     给人看的可运行示例
```

- `README.md`：仓库唯一首页；示例只放在文末「示例」小节，不占正文章节。
- `examples/<name>/`：自包含示例工程；新增后同步根 README「示例」列表。
- **仓库根不放 `package.json`**：运行时依赖在 `examples/<name>/miniprogram/package.json`，仅开发用的工具（如 `typescript`）放 `examples/<name>/package.json`；`tools/` 的脚本在仓库根用 `bash tools/...` 执行。
- **`examples/` vs `fixtures/`**：前者展示用法、可以随便改；后者承载 `repro` 断言、改动必须同步 claim。不要把两者混用。
- **`wiki/` 有自己的规则**：进入该目录前先读 `wiki/AGENTS.md`（三问准入、claim 规范、复测与过期）。

## 常用命令

```bash
# 示例运行时依赖（装在 miniprogram 内）
npm --prefix examples/combo-wechat/miniprogram install

# 示例开发工具 + 类型检查（工具链在示例根）
cd examples/combo-wechat && npm install && npm run typecheck

# 取证库（不接 CI，本地跑）
bash tools/check.sh            # 六项自检
bash tools/verify.sh --strict  # 字段 / 夹具 / 过期
bash tools/run-fixture.sh MP-XPLAT-0004   # 真跑夹具（抖音）
bash tools/run-fixture.sh MP-PITFALL-0001 # 真跑夹具（微信）
```

## 提交信息

中文描述，沿用 Conventional Commits 前缀（`feat:` / `fix:` / `docs:` / `chore:` / `refactor:`），例如 `docs(readme): ...`。
