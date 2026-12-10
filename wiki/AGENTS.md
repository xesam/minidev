# wiki/AGENTS.md

本文件是 `wiki/` 目录（三端取证库）的写作与准入规则。仓库级规则见 [../AGENTS.md](../AGENTS.md)。

## 准入三问（硬规则）

新增任何 claim 前必须全部回答，任一为「否」即不收：

1. **模型不查资料能答对吗？** 能 → 不收。
2. **官方文档一句话说清、且照做不会踩坑吗？** 是 → 不收。
3. **这条结论会过期吗？怎么复测？** 说不清 → 不收。

一句话：**只收「模型会答错」的东西。**

## claim 规范

一条 claim 一个 `.md`，文件名 = `id`（`wiki/claims/<域>/<id>.md`），这样在别处写 `[[<claim-id>]]` 才能解析到。

```yaml
---
id: MP-XPLAT-0004
kind: difference                # difference | pitfall | constraint | correction
claim: 一句话结论（模型会答错的那句）
platforms: [tt]                 # wx | my | tt | ios | android | devtools
confidence: official+verified   # official-quoted | official+verified | field-verified | inferred
verified_at: 2026-08-11
env: 平台 + 工具版本 + 关键编译选项
repro: fixtures/tt/cases/MP-XPLAT-0004   # 或 manual: <步骤>
expires_when: 复测返回 'object'，或抖音运行时文档移除「运行限制」条目
sources:
  - https://developer.open-douyin.com/docs/resource/zh-CN/mini-app/develop/runtime/...
---
```

字段与正文要求：

- `expires_when` 必填且可判定（指向具体文档页/条目/输出）。
- `repro` 二选一：`fixtures/...`（夹具）或 `manual: <步骤>`；两者皆无不许进库。
- **夹具门槛**：只有「读文档、读代码判不出来、必须跑一下」的 claim 才建 `fixtures/`；页面级差异用 `manual:`。
- `confidence: inferred` 必须写明推断链，不要用 🟡 表情替代。
- 正文三段：`## 结论` / `## 反例 · 症状` / `## 迁移影响`，控制在 40 行内，不复述官方用法。

域：`xplat`（跨端差异）· `view`（模板/样式/渲染）· `comp`（组件）· `ops`（构建/CI/配置）· `pitfall`（坑）。新增域需有量，不为一条两条开目录。

## 复测与过期

- 复测后更新 `verified_at`；结论被推翻就改写成 `kind: correction`（保留"错在哪"），或删除后在下面「已证伪」名单记一笔。
- 软过期阈值：`official-quoted` / `official+verified` 180 天、`field-verified` 120 天、`inferred` 90 天。
- 项目不接 CI：复测靠 `bash tools/verify.sh --run` 出清单、人工执行。

## 命令（在仓库根执行）

```bash
bash tools/verify.sh --index     # 重建 wiki/claims/README.md（勿手改索引）
bash tools/verify.sh --strict    # 字段/夹具/过期全过才算过
bash tools/check.sh              # 六项自检（含索引一致、[[]]、md 链接、本机路径、过程产物）
bash tools/run-fixture.sh <id>   # 真跑夹具（tt: douyinide；wx: wechatide）
```

## 交叉引用

- claim 之间用 `[[<claim-id>]]`；不要链接旧笔记路径（已全部删除）。
- 一条更正落地后，顺手 grep 同主题的其它 claim——旧结论会以"另一条的细节"形式活下来（XPLAT-0003 就发生过）。

## 已证伪（不要写回来）

这些结论曾被写进仓库、后在复核中被推翻，留在此处只为防止再次出现：

| 曾经的说法 | 实际情况 |
|---|---|
| `tt.getEnterOptionsSync` 是抖音特有 API | 微信同样有 `wx.getEnterOptionsSync` |
| 抖音 SJS 仅支持 ES5 | 抖音**没有**视图层脚本语言（无 WXS/SJS 对等物） |
| 支付宝「无 hideShareMenu、页面分享关不掉」 | 支付宝有 `my.hideShareMenu` / `showShareMenu` / `showSharePanel`，见 `MP-XPLAT-0002`（kind: correction） |
