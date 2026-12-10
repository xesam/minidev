---
id: MP-PITFALL-0010
kind: pitfall
claim: WebView 渲染下 view 的 UA 盒模型是 content-box，原生 button 是 border-box；width:100% + padding 的 view 溢出右缘后会被 overflow:hidden 静默裁掉
platforms: [wx]
confidence: field-verified
verified_at: 2026-10-13
env: 迁自旧笔记 08/12（2026-10-13 记录）
repro: manual: 同一个 class 同时挂 view 与 button，量各自 rect 宽度；再加 overflow:hidden 看右缘元素是否消失
expires_when: 微信统一 view/button 的盒模型
sources:
  - 无官方出处（渲染行为实测）
---

## 结论

- 同一份样式在两种标签上几何不同：`view` 走 **content-box**（padding 撑大外框），原生 `button` 走 **border-box**。
- 行样式写成 `width:100%` + `padding` 后挂到 view 上，实际宽度超出容器；父级若带 `overflow:hidden` + 圆角，**右缘元素被静默裁掉**。
- 最毒的地方是"不报错、不溢出滚动条"，只是个别行内容凭空消失。

## 反例 / 症状

列表行用同一 class 同时渲染 `view`（普通行）与 `button`（可点行）：按钮行正常，view 行右侧的箭头/徽标消失。

## 迁移影响

- 公共行样式显式 `box-sizing: border-box`；`width:100%` 只留给 button。
- 「个别行内容消失」先量 rect 与父级 overflow，别先怀疑 flex。
