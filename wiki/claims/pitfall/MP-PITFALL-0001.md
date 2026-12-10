---
id: MP-PITFALL-0001
kind: pitfall
claim: navigateBack 回退不会重触发 onLoad（onLoad 一个页面只调用一次），返回时只有 onShow 会执行；把数据加载写在 onLoad 里就永远不会刷新
platforms: [wx]
confidence: official+verified
verified_at: 2026-12-10
env: 微信开发者工具实测（fixtures/wx，2026-12-10）+ 官方 Page / 路由文档（同日抓取）；栈上限与 reLaunch 语义来自 2026-07 实测
repro: fixtures/wx/cases/MP-PITFALL-0001
expires_when: 微信路由/生命周期文档修改 onLoad 语义（如允许重新触发）
sources:
  - https://developers.weixin.qq.com/miniprogram/reference/api/Page.html
  - https://developers.weixin.qq.com/miniprogram/dev/framework/app-service/route.html
---

## 结论

- 官方原文：`onLoad`「页面加载时触发。**一个页面只会调用一次**」。
- `navigateBack` 弹出栈顶页，A 实例仍在栈中 → 只触发 `onShow`，不触发 `onLoad`。
- 因此「把加载数据写在 onLoad」的页面，从详情页返回后必然不刷新。

🟡 同族的两个实测结论（非官方文档）：

- 页面栈默认上限 **10 层**，超限 `navigateTo` 静默失败。
- `reLaunch` 清栈重建首页，但 **AppService 不重启**：不触发 `App.onLaunch`，全局单例/状态不重置。

## 反例 / 症状

列表页 `onLoad` 拉数据 → 详情页改完返回 → 列表还是旧数据，看起来像缓存，实为 `onLoad` 没再跑。

## 迁移影响

- 刷新逻辑放 `onShow`，或用事件通道 / `getCurrentPages` 主动通知。
- 要"彻底重置"就显式清 store，别用 `reLaunch` 代替。
