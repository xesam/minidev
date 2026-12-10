---
id: MP-PITFALL-0008
kind: pitfall
claim: scope 授权被拒后再调用不再弹窗而是静默失败，必须引导用户去设置页；未在 requiredPrivateInfos 声明就调用定位等隐私接口会直接失败
platforms: [wx]
confidence: official-quoted
verified_at: 2026-07-17
env: 迁自旧笔记 08/09，未重新实测
repro: manual: 拒绝定位授权后再调 getLocation，看是否还有弹窗；删掉 app.json 的 requiredPrivateInfos 再调定位
expires_when: 微信授权/隐私声明机制调整
sources:
  - https://developers.weixin.qq.com/miniprogram/dev/framework/user-privacy/PrivacyAuthorize.html
---

## 结论

- 授权被拒后，再次调用相关接口**不再弹窗**，直接走 `fail`（静默失败）；只能引导用户去「设置」里手动开启。
- 隐私接口必须在 `app.json` 的 `requiredPrivateInfos` 声明，否则调用直接失败。
- 未配置隐私协议/未同意隐私授权时，相关接口会被拦截。

## 反例 / 症状

- 首页一进来就 `getLocation`：用户拒过一次后，后续永远失败且无任何提示。
- 新项目忘配 `requiredPrivateInfos`，本地工具正常、真机失败（或反之）。

## 迁移影响

- 授权前先 `getSetting` 查状态：未决 → 申请；已拒 → 引导设置页；已授权 → 直接调。
- 隐私接口清单与 `requiredPrivateInfos` 一起维护，纳入发布检查。
