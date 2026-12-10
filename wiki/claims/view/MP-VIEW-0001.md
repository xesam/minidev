---
id: MP-VIEW-0001
kind: constraint
claim: video/map/canvas 等原生组件渲染在 WebView 之上，普通组件 z-index 再高也会被遮挡；同层渲染能改善但各端稳定性不一，canvas 2d 还要处理 dpr 与绘制时机
platforms: [wx, ios, android]
confidence: official-quoted
verified_at: 2026-08-10
env: 官方 canvas / 框架组件文档；由旧笔记 10/02 迁移
repro: manual: 页面里放 video + 绝对定位弹窗（z-index 9999），看是否被遮挡；再开同层渲染对照
expires_when: 微信把原生组件全部改为同层渲染，或文档删除层级说明
sources:
  - https://developers.weixin.qq.com/miniprogram/dev/framework/ability/canvas.html
  - https://developers.weixin.qq.com/miniprogram/dev/component/video.html
---

## 结论

- `video` / `map` / `canvas` / `live-player` / `live-pusher` / `camera` 等由客户端原生渲染，**默认层级最高**，普通 `view` 的 `z-index` 无法覆盖。
- 覆盖方案：`cover-view` / `cover-image`（只能盖在原生组件上），或开启同层渲染。
- 同层渲染各端实现与稳定性不一；Skyline 下更稳。
- `canvas`：逻辑宽高与渲染宽高要分离，按 `dpr` 缩放否则模糊；先设 `canvas.width/height` 再 `ctx.scale`，顺序不能反；`canvas.createImage()` 要等 `onload` 才能画。

## 反例 / 症状

- 弹窗 / 蒙层被 `video` 遮挡，加 `z-index` 无效。
- canvas 画出来发虚：没按 dpr 放大画布尺寸，只改了 CSS 尺寸。

## 迁移影响

- 需要"浮在原生组件之上"的 UI 只能走 `cover-view` 或同层渲染，不能靠层级技巧。
- 跨端组件库不要在原生组件区域做自定义浮层；把浮层放到原生组件之外。
