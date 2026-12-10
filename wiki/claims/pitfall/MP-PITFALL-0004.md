---
id: MP-PITFALL-0004
kind: pitfall
claim: Skyline 下默认 display 是 flex、盒模型是 border-box，且不支持 float / sticky / overflow 滚动、z-index 不构成层叠上下文、Media Query 仅支持 DarkMode——WebView 的样式不能直接搬
platforms: [wx]
confidence: official-quoted
verified_at: 2026-07-17
env: 迁自旧笔记 08/04，未重新实测
repro: manual: 同一页面分别用 WebView 与 Skyline 渲染，逐项对比布局、浮动、sticky、层级
expires_when: Skyline 补齐这些 CSS 能力
sources:
  - https://developers.weixin.qq.com/miniprogram/dev/framework/runtime/skyline/introduction.html
---

## 结论

| 能力 | WebView | Skyline |
|---|---|---|
| 默认 display | block | **flex** |
| 默认盒模型 | content-box（view） | **border-box** |
| float | 支持 | ❌ |
| overflow 滚动 | 支持 | ❌（滚动容器另有约束） |
| position: sticky | 支持 | ❌ |
| z-index 层叠上下文 | 支持 | 不按该模型 |
| Media Query | 完整 | 仅 DarkMode |
| 长列表样式共享 | — | 需声明 `list-item` |

## 反例 / 症状

迁到 Skyline 后"布局全乱、浮动块堆叠、吸顶失效"，但控制台无任何报错。

## 迁移影响

- Skyline 是重写而非微调：按 flex/border-box 重新布局，去掉 float/sticky。
- 长列表按 list-item 规范声明，否则样式不共享、性能优势拿不到。
