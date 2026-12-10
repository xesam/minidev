---
id: MP-PITFALL-0002
kind: pitfall
claim: 官方明确「不要定义空的 onPageScroll」——只要定义了就会产生不必要的事件派发与渲染层-逻辑层通信开销；在滚动回调里频繁 setData 会显著拖慢
platforms: [wx]
confidence: official-quoted
verified_at: 2026-12-10
env: 微信官方 Page 文档 onPageScroll 条目（2026-12-10 抓取）；掉帧程度来自 2026-07 实测
repro: manual: 页面里给 onPageScroll 一个空函数，滚动模拟器看是否持续有回调；再对比删掉该函数后的表现
expires_when: 微信文档移除该注意事项，或 onPageScroll 改为按需注册
sources:
  - https://developers.weixin.qq.com/miniprogram/reference/api/Page.html
---

## 结论

官方在 `onPageScroll` 条目下写明两点：

1. 「请只在需要的时候才在 page 中定义此方法，**不要定义空方法**。以减少不必要的事件派发对渲染层-逻辑层通信的影响。」
2. 「请避免在 onPageScroll 中过于频繁的执行 setData」，尤其是每次传输大量数据。

也就是说：**"留个空函数占位"本身就是成本**，滚动事件会持续跨线程派发。

## 反例 / 症状

- `onPageScroll() {}` 占位 → 滚动时逻辑层持续收到事件，掉帧。
- 在滚动回调里 `setData({ scrollTop })` → 往返通信叠加，长列表直接卡死。

## 迁移影响

- 不需要滚动数据就不要定义该方法；需要时用节流，且回调里只读不写。
- 视觉联动优先用 WXS 响应事件或 `IntersectionObserver`，把计算留在渲染层。
