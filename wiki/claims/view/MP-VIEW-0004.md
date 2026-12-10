---
id: MP-VIEW-0004
kind: constraint
claim: ACSS 不支持属性选择器、本地图片只能绝对路径、行内 style 不支持 !important；rpx 换算与微信相同（750rpx = 屏宽）
platforms: [wx, my]
confidence: official+verified
verified_at: 2026-08-11
env: 支付宝开发者工具 3.x / 微信工具 Stable；对照支付宝 ACSS 语法参考（2022-05-16）
repro: manual: 写 `[data-x]` 属性选择器与 `background:url('./x.png')`，看支付宝是否生效
expires_when: 支付宝 ACSS 补齐属性选择器或相对路径支持
sources:
  - https://opendocs.alipay.com/mini/framework/acss
  - https://developers.weixin.qq.com/miniprogram/dev/framework/view/wxss.html
---

## 结论

| 维度 | WXSS | ACSS |
|---|---|---|
| 属性选择器 | 支持 | ❌ 不支持；`.a-` / `.am-` 前缀为系统保留 |
| 本地资源 | 相对/绝对 | ❌ 仅绝对路径 |
| 行内 `!important` | 支持 | ❌ 不支持 |
| rpx | 750rpx = 屏宽 | 同 |
| 组件样式隔离 | `styleIsolation` | `styleIsolation`（2.7.2+） |

## 反例 / 症状

跨端复用样式：微信端属性选择器命中、支付宝端整块样式失效；图片相对路径在支付宝端 404。

## 迁移影响

- 样式层避免属性选择器，改用类名；资源路径统一绝对。
- 需要行内覆盖时用类切换，不要 `!important`。
