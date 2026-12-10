# wiki · 三端取证库

`@mini-dev` 的**事实层**：25 条 claim，只记录「模型会答错」的结论——官方没写清、官方写了但会踩、三端（微信 / 支付宝 / 抖音）不一致、以及本项目私有的工程约束。

每条 claim 都可复测、会过期、可被引用。这里不解释小程序「是什么」，那部分交给官方文档；这里只回答「它会怎么坑你，以及你怎么证明」。

## 入口

| 想做的事 | 去哪 |
|---|---|
| 查一条三端差异 / 坑 | [claims/README.md](claims/README.md)（索引表：ID / 平台 / 结论 / 可信度 / 验证时间） |
| 看怎么复测 | `bash tools/verify.sh --run`（计划）；`bash tools/run-fixture.sh <id>`（真跑夹具） |
| 看覆盖缺口 | `bash tools/coverage.sh`（域 × 平台矩阵） |
| 加一条新结论 | [../skills/minidev-add-wiki/SKILL.md](../skills/minidev-add-wiki/SKILL.md) |
| 写作与准入规则 | [AGENTS.md](AGENTS.md) |

## 结构

```
wiki/
├── claims/            # 一条一 claim：MP-<域>-<NNNN>.md
│   ├── README.md      # 索引表（由 tools/verify.sh --index 生成，勿手改）
│   ├── xplat/         # 跨端差异
│   ├── view/          # 模板 / 样式 / 渲染
│   ├── comp/          # 组件
│   ├── ops/           # 构建 / 配置 / 发布
│   └── pitfall/       # 微信自身行为的坑
└── AGENTS.md          # claim 的写作与准入规则（含「已证伪」名单）
```

夹具在仓库根的 `fixtures/`，校验脚本在 `tools/`，都不属于本目录。

## 现状

- 25 条：`xplat 6 · view 4 · comp 2 · ops 2 · pitfall 11`
- 可信度：official-quoted 12 · official+verified 7 · field-verified 6
- 自动复测 2 条（微信 / 抖音各一），其余为 `manual:` 步骤
