---
id: MP-OPS-0002
kind: constraint
claim: 微信/抖音用 project.private.config.json 覆盖 public 配置里的占位 appid；支付宝没有该机制——appid 不写进配置，IDE 导入时填写
platforms: [wx, tt, my]
confidence: field-verified
verified_at: 2026-09-05
env: 三端 IDE 打开示例工程（public 写占位 appid，private 写真值）
repro: manual: public 配置写占位 appid，新建 gitignore 的 project.private.config.json 写真 appid，打开 IDE 看工具栏/编译用哪个
expires_when: 某端 IDE 不再读取 private 覆盖文件（打开后仍用占位 appid 或报 appid 无效）
sources:
  - 无官方出处（三端 IDE 行为实测 + 官方文档对照）
---

## 结论

| 项 | 微信 | 抖音 | 支付宝 |
|---|---|---|---|
| 配置文件 | `project.config.json` | `project.config.json` | `mini.project.json`（格式不同） |
| private 覆盖 | ✅ | ✅ | ❌ 无此机制 |
| 覆盖 appid | ✅ | ✅ | ❌ appid 不进配置，IDE 导入时填 |
| 占位惯例 | `your-appid` | `testAppId` | 不写 appid |
| private 应 gitignore | ✅ | ✅ | N/A |

## 反例 / 症状

- 把真 appid 提交进 public 配置：仓库里泄露，且多人协作时互相覆盖。
- 照搬微信的 `project.private.config.json` 到支付宝工程：文件被忽略，IDE 打开后要求重新导入。

## 迁移影响

- 三端示例工程统一"public 写占位 + private 写本地真值（gitignore）"；支付宝端改为文档说明"导入时填 appid"。
- CI 里 appid 从环境变量注入，不落配置文件。

🔗 相关：[[MP-OPS-0001]]
