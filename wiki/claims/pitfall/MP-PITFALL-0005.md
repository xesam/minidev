---
id: MP-PITFALL-0005
kind: pitfall
claim: 分包之间默认不能互相 require/引用组件，需分包异步化（2.11.2+）且 require.async 返回 Promise；自定义 tabBar 每个 tab 页各有一个实例，切换不自动同步选中态，pageLifetimes 也不触发
platforms: [wx]
confidence: official-quoted
verified_at: 2026-07-17
env: 迁自旧笔记 08/05，未重新实测
repro: manual: 分包 A 里 require 分包 B 的模块看是否报错；自定义 tabBar 切 tab 观察选中态与 pageLifetimes
expires_when: 微信放开分包互相引用，或自定义 tabBar 行为变更
sources:
  - https://developers.weixin.qq.com/miniprogram/dev/framework/subpackages/async.html
  - https://developers.weixin.qq.com/miniprogram/dev/framework/ability/custom-tabbar.html
---

## 结论

- 跨分包 `require` / 引用组件**静默不可用**（不报错但拿不到）。
- 解法是分包异步化：基础库 **2.11.2+**，`require.async` 返回 **Promise**，后续代码不能同步紧接使用。
- 自定义 tabBar：完全由自定义组件渲染，**每个 tab 页有独立实例**；切 tab 不会自动更新选中态，`pageLifetimes` 不触发。

## 反例 / 症状

- 分包里 `require('../sub-b/util')` 返回 undefined，逻辑静默走空。
- 自定义 tabBar 高亮停在第一个 tab；在 tabBar 组件里写 `pageLifetimes.show` 永远不执行。

## 迁移影响

- 跨分包依赖统一走异步化，并给最低基础库设 2.11.2。
- tabBar 选中态用全局状态或 `getTabBar()` 主动同步，别依赖生命周期回调。
