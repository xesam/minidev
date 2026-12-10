---
id: MP-PITFALL-0011
kind: pitfall
claim: safeArea.top 与 statusBarHeight 语义不同、值可能不等（灵动岛机型多约 5pt），不能合并成一个字段；safeArea 是 View 级属性，不是设备级常量
platforms: [ios]
confidence: field-verified
verified_at: 2026-10-13
env: 迁自旧笔记 08/13（2026-10-13 记录）；iPhone 14 Pro 起机型实测
repro: manual: 灵动岛机型打印 statusBarHeight 与 safeArea.top；同设备全屏页与半屏/嵌入页对比 safeArea.top
expires_when: iOS 或微信统一两者语义，或新机型不再有差值
sources:
  - https://developers.weixin.qq.com/miniprogram/dev/api/base/system/wx.getWindowInfo.html
---

## 结论

- `statusBarHeight` 描述状态栏矩形；`safeArea.top` 是内容安全区起点——**两者不保证相等**。
- 无刘海/刘海机型两值恰好相同（20/44/47pt），所以代码一直"看着正常"；**灵动岛机型（iPhone 14 Pro 起）`safeArea.top` 比 `statusBarHeight` 多约 5pt**，用状态栏高度做 inset 的内容会顶进系统预留区。
- `safeArea` 是 **View 级属性**：受导航栏、容器、`additionalSafeAreaInsets` 影响，同一设备在全屏/半屏/嵌入页下可能不同；不能当设备常量缓存。

## 反例 / 症状

- 自定义导航栏用 `statusBarHeight` 做顶部 padding：灵动岛机型内容压到胶囊下面。
- 把两者合并成一个 `insets.top`：当状态栏用则内容重叠，当安全区用则胶囊按钮公式（`menuButton.top - statusBarHeight`）错位。

## 迁移影响

- 跨端 Insets 封装分字段建模（statusBar / safeArea / menuButton），禁止合并。
- 内容顶部一律用 `safeArea.top`；胶囊相关计算单独用 `statusBarHeight`，并每帧/每页重算，不缓存成常量。

🔗 相关：[[MP-VIEW-0002]]
