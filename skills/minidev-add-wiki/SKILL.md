---
name: minidev-add-wiki
description: Use when adding a mini-program fact, pitfall, cross-platform difference, or project constraint to the minidev evidence ledger. Turns a rough observation into a verified claim (front-matter + repro + expiry), or into a fixture-backed case when it can only be settled by running code. Does NOT create tutorial-style notes — the old 14-dimension note structure is gone.
---

# Add a claim

Work through steps 1–9 in order. If step 2 rejects the observation, **stop**: not writing is the correct outcome.

## 0. Resolve repo root

```bash
bash {SKILL_DIR}/get-repo-path.sh
```

Store as `$REPO_ROOT`. claims 在 `$REPO_ROOT/wiki/claims/`，夹具在 `$REPO_ROOT/fixtures/`，工具在 `$REPO_ROOT/tools/`。

## 1. Intake

If the user hasn't described the observation, ask:

> 这次要记的是什么？现象 / 坑 / 三端差异 / 项目约束都行，粗糙没关系；如果有报错原文、机型或版本信息，一起给我。

## 2. 准入三问（硬门槛）

1. **模型不查资料能答对吗？** 能 → 不收（这是常识，不是取证）。
2. **官方文档一句话说清、且照做不会踩坑吗？** 是 → 不收。
3. **这条结论会过期吗？怎么复测？** 说不清 → 不收。

三条全过才继续。拒绝时直接说明理由，不要"先记下来以后再说"——那正是当年知识库膨胀到 89 篇的原因。

## 3. 凑齐四件套

| 字段 | 要求 |
|---|---|
| `verified_at` | 你实际验证的日期（`YYYY-MM-DD`），不是今天 |
| `env` | 平台 + 工具/版本 + 关键编译选项 |
| `repro` | `fixtures/<platform>/cases/<id>` 或 `manual: <可照做的步骤>` |
| `expires_when` | 什么情况出现即结论过时（要可判定，指向具体文档页/条目/输出） |
| `sources` | 官方 URL；无官方出处就写"无官方出处（实测）" |

缺任何一项都不要写文件，先补。

## 4. 查官方文档（仅当结论涉及官方行为）

用 web_fetch 抓具体页面，不要凭记忆：

- 抓到 → 把 URL 写进 `sources`，`confidence` 用 `official-quoted`（仅引用）或 `official+verified`（引用 + 自己实测/复核）。
- 页面没写或写不清 → 在 claim 里如实说明，不要补全成"看起来完整"的结论。
- 抓不到（SPA/404）→ `confidence: field-verified`，并在 `env` 里写明没拿到官方页。

## 5. 写 claim

文件：`wiki/claims/<域>/MP-<域大写>-<4 位序号>.md`，**文件名必须等于 id**，否则 `[[id]]` 解析不到。

域：`xplat`（跨端差异）· `view`（模板/样式/渲染）· `comp`（组件）· `ops`（构建/CI/配置）· `pitfall`（坑）。

```markdown
---
id: MP-XPLAT-0007
kind: difference                # difference | pitfall | constraint | correction
claim: 一句话结论（模型会答错的那句）
platforms: [wx, my]             # wx | my | tt | ios | android | devtools
confidence: field-verified      # official-quoted | official+verified | field-verified | inferred
verified_at: 2026-12-10
env: 平台 + 工具版本 + 编译选项
repro: manual: 具体步骤
expires_when: 什么情况出现即过时
sources:
  - https://...
---

## 结论

（表格或 3–5 条要点，只写事实）

## 反例 / 症状

（怎么发现的、报错原文、最容易踩的写法）

## 迁移影响

（跨端库/业务代码该怎么改；一句一句能落地）
```

正文控制在 40 行内。不要复述官方用法，不要写教程。

## 6. 需要夹具时

只有「读文档、读代码判不出来、必须跑一下」的 claim 才建夹具（运行时行为、渲染/样式、时序、CLI 与构建结果）。

1. 在 `fixtures/<platform>/cases/<id>.js` 写断言，返回 `{ pass, detail }`；
2. 在 `fixtures/<platform>/cases/index.js` 注册 `'<id>': require('./<id>')`；
3. 更新 `fixtures/README.md` 的覆盖表；
4. `repro` 改成 `fixtures/<platform>/cases/<id>`。

页面级差异一律 `manual:`，不要为它建工程。

## 7. 重建索引

```bash
bash tools/verify.sh --index
```

`wiki/claims/README.md` 由脚本生成，**不要手改**。

## 8. 自检

```bash
bash tools/check.sh
```

六项全绿再提交：verify.sh 全过、索引一致、`[[...]]` 可解析、md 链接可解析、无硬编码本机路径、`docs/superpowers/` 未入库。

## 9. 交叉引用与复测

- 在相关 claim 末尾用 `[[<claim-id>]]` 互链；**不要链接已删除的旧笔记路径**。
- 复测后更新 `verified_at`（必要时收紧 `expires_when`）。
- 结论被推翻：改写成 `kind: correction` 的 claim，或在 `wiki/AGENTS.md` 的「已证伪」小节记一笔后删除原 claim——**不要悄悄改口**。
