---
id: MP-XPLAT-0001
kind: difference
claim: 微信逻辑层各端引擎不同——iOS 是 JSCore 且无 JIT（CPU 密集逻辑明显更慢），Android 是 V8，开发者工具是 NW.js；工具性能结论不能代理真机
platforms: [ios, android, devtools]
confidence: official-quoted
verified_at: 2026-08-10
env: 官方「运行时」env.html；由旧笔记 10/01 迁移，未重新实跑
repro: manual: 真机（iOS + Android）跑同一段 CPU 密集循环计时对比；工具里跑同段代码对照
expires_when: 微信运行时文档更新引擎说明，或 iOS 端引入 JSC 以外的可 JIT 引擎
sources:
  - https://developers.weixin.qq.com/miniprogram/dev/framework/runtime/env.html
---

## 结论

| 端 | 逻辑层 | 视图层 | JIT |
|---|---|---|---|
| iOS / iPadOS / macOS | JavaScriptCore | WKWebView | ❌ 无 JIT |
| Android | V8 | XWeb（Mobile Chromium） | ✅ |
| Windows PC | Chromium | Chromium | ✅ |
| 开发者工具 | NW.js | Chromium Webview | ✅ |

推论：同一段 CPU 密集逻辑（大循环、复杂计算、加解密）在 iOS 上明显慢于 Android；开发者工具跑得快不代表真机快。

## 反例 / 症状

- 只在本机（Mac + 开发者工具）压测通过，上线后 iOS 低端机卡顿/超时。
- 把"工具里 60fps"当作性能结论，忽略 iOS 无 JIT。

## 迁移影响

- 性能结论一律标注机型与端；跨端库不要做"工具里够快就行"的判断。
- CPU 密集逻辑下沉后端或 Worker；iOS 侧预留更宽的耗时预算。

🔗 相关：[[MP-VIEW-0002]]
