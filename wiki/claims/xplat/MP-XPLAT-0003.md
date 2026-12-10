---
id: MP-XPLAT-0003
kind: difference
claim: 支付宝全局对象是 my 而非 wx；多数 API 只差前缀，但支付完全不同（wx.requestPayment vs my.tradePay）——分享类 API 则同名（见 [[MP-XPLAT-0002]]）
platforms: [wx, my]
confidence: official+verified
verified_at: 2026-08-11
env: 支付宝开发者工具 3.x / 微信开发者工具 Stable；对照支付宝官方 API 概览（2026-06-29）
repro: manual: 对照两平台官方 API 列表逐项比对命名与参数；重点核支付与分享
expires_when: 任一方 API 概览更新导致命名/参数变化
sources:
  - https://opendocs.alipay.com/mini/api
---

## 结论

| 能力 | 微信 | 支付宝 |
|---|---|---|
| 全局对象 | `wx` | `my`（无 `wx`） |
| 网络 / 存储 / 路由 | `wx.request` / `wx.setStorage` / `wx.navigateTo` | `my.*` 同名，参数略有差异 |
| 支付 | `wx.requestPayment` | `my.tradePay`（命名与参数结构都不同） |
| 分享菜单 | `wx.showShareMenu` / `hideShareMenu` | 同名（`my.showShareMenu` / `my.hideShareMenu`，见 [[MP-XPLAT-0002]]） |

## 反例 / 症状

按 `wx.xxx` 批量替换成 `my.xxx` 做跨端迁移——90% 能跑，**支付直接挂**（`tradePay` 与 `requestPayment` 参数结构完全不同）；这类"看起来只差前缀"的差异最容易被自动化替换掩盖。

## 迁移影响

- 跨端库按平台分子路径（`wx` / `my` / `tt`），不要运行时改前缀。
- 支付、分享、登录等强绑定平台的 API 单独适配层，不要放进通用封装。
