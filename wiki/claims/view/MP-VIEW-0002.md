---
id: MP-VIEW-0002
kind: difference
claim: 同一份 WXSS 在 iOS(WKWebView) / Android(XWeb) / 工具(Chromium) 上渲染不一致——亚像素细线、字体粗细、0.5px 都需按端处理；Skyline 下 WXSS 是精简子集
platforms: [ios, android, devtools]
confidence: official-quoted
verified_at: 2026-08-10
env: 官方 env / wxss 文档 + 旧笔记实战经验；由 10/03 迁移
repro: manual: 同一样式在三端各截图比对（细线、字体、圆角）；重点看 0.5px 与 1px 边框
expires_when: 各端内核统一，或 Skyline 支持完整 WXSS
sources:
  - https://developers.weixin.qq.com/miniprogram/dev/framework/runtime/env.html
  - https://developers.weixin.qq.com/miniprogram/dev/framework/view/wxss.html
---

## 结论

| 端 | 视图层内核 |
|---|---|
| iOS / macOS | WKWebView |
| Android | XWeb（Mobile Chromium） |
| PC | Chromium |
| 开发者工具 | Chromium Webview |
| Skyline | 自研原生渲染（WXSS 精简子集） |

典型不一致：`0.5px` 细线在部分端显示为 0 或 1px；字体回退导致粗细不同；圆角/阴影渲染有差异。

## 反例 / 症状

- 只在一端调样式，另一端细线消失或糊成 2px。
- 用 Skyline 后照搬 WebView 下的 WXSS（`float`、`position:sticky` 等），样式直接不生效。

## 迁移影响

- 细线用 `transform: scaleY(0.5)` 之类的做法，别指望亚像素。
- 字体显式指定 `font-family`，不依赖系统默认。
- 迁 Skyline 前先读它的 WXSS 支持列表，按子集重写，而不是微调。
