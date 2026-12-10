---
id: MP-OPS-0001
kind: constraint
claim: CI 上传后一律是「开发版本」；微信 robot / 抖音 channel 只是来源槽位，改不了版本类型，体验版只能后台手动提升（支付宝 experience 例外）
platforms: [wx, tt, my]
confidence: field-verified
verified_at: 2026-08-21
env: miniprogram-ci ^2.1.31（wx）、tt-ide-cli ^0.1.33（tt）、minidev ^2.2.5（my）
repro: manual: 用各 CLI 上传一次，到对应平台后台「版本管理」看该版本的类型字段；或直接查上传 API 入参是否有版本类型参数
expires_when: 某 CLI 新增「设体验版 / 版本类型」参数（如 miniprogram-ci 增 setExperience、tma.upload 增 versionType）
sources:
  - 无官方出处（三端 CLI 上传 API 入参实测）
---

## 结论

| 项 | 微信 `miniprogram-ci` | 抖音 `tt-ide-cli` | 支付宝 `minidev` |
|---|---|---|---|
| 上传参数能设体验版 | ❌ | ❌ | ✅ `experience: true` |
| `robot` / `channel` 语义 | 1–30 上传槽位 | 来源/渠道标记 | 无此概念 |
| 决定版本类型 | ❌ | ❌ | —（由 `experience` 决定） |
| 上传后版本类型 | 开发版本 | 开发版本 | 由 `experience` 决定 |

结论：**`robot` / `channel` 与版本类型无关**。它们只影响"谁传的、传到哪个槽"，上传产物始终进「开发版本」列表；体验版要么后台手动「设为体验版本」，要么（仅支付宝）上传时带 `experience: true`。

## 反例 / 症状

典型误用是按命令分配槽位来表达"开发版 / 体验版"：

```js
// ❌ 微信：以为 robot 1 = 体验版、2 = 开发版
ci.upload({ robot: 2 })   // ci:dev
ci.upload({ robot: 1 })   // ci:trial

// ❌ 抖音：以为 channel 1 = 体验版、2 = 开发版
tma.upload({ channel: '2' })  // ci:dev
tma.upload({ channel: '1' })  // ci:trial
```

实际结果：两份都躺在「开发版本」列表里，体验版仍是旧版本或为空；而且槽位被打散后，多人并发上传更容易互相覆盖。

## 迁移影响

- 三端 `ci:*` 上传**统一用同一个** `robot` / `channel`（只当来源标记），dev/trial 仅靠默认 `desc` / `changelog` 区分意图。
- 体验版：微信/抖音在后台手动提升，写进发布 checklist；支付宝用 `experience` 布尔自动设。
- 判断某 CLI 是否支持：看 `upload` 入参有没有"版本类型"字段，而不是看文档里有没有"体验版"三个字。
