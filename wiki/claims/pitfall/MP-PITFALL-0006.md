---
id: MP-PITFALL-0006
kind: correction
claim: onMemoryWarning 在 iOS 与 Android 都会触发，但 level 分级只有 Android 有（5/10/15 对应系统 TRIM 宏）；触发告警不等于小程序会被杀，只是提醒回收资源
platforms: [wx, ios, android]
confidence: official-quoted
verified_at: 2026-12-10
env: 微信官方 onMemoryWarning 文档（2026-12-10 抓取）；分级清理策略来自 2026-07 实战
repro: manual: 真机反复加载大图/长列表触发告警，打日志看 res.level（iOS 上该字段无意义）；配合真机调试内存面板看分布
expires_when: 微信文档修改 level 的平台支持范围，或告警语义变更
sources:
  - https://developers.weixin.qq.com/miniprogram/dev/api/device/memory/wx.onMemoryWarning.html
---

## 结论

官方原文要点：

- 「当 **iOS/Android** 向小程序进程发出内存警告时，触发该事件。」
- 「触发该事件**不意味小程序被杀**，大部分情况下仅仅是告警」——收到后应主动回收资源。
- `res.level`：「内存告警等级，**只有 Android 才有**，对应系统宏定义」，合法值 5 / 10 / 15（`TRIM_MEMORY_RUNNING_MODERATE` 等）。

> 修正：旧笔记写成「iOS 内存紧张时微信会直接销毁小程序 + level 分级」——平台归因错了。iOS 上只有告警，没有 level。

## 反例 / 症状

- 在 iOS 上按 `level` 做分级清理：字段恒为 undefined，分级逻辑永远走默认分支。
- 以为"收到告警就会崩"，于是恐慌式清空所有缓存（包括用户输入），体验灾难。

## 迁移影响

- 清理策略按"能重建的资源"分档，不要依赖 iOS 的 level；Android 可按 5/10/15 分级。
- 治本仍是解绑监听、清定时器、断闭包引用；告警只是应急。
