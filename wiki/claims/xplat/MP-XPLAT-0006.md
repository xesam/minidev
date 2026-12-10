---
id: MP-XPLAT-0006
kind: difference
claim: 抖音没有视图层脚本语言（无 WXS/SJS 对等物）；微信 WXS 是 CommonJS + ES5 子集，支付宝 SJS 用 ES module 且支持部分 ES6——三者不能直接语法转换
platforms: [wx, my, tt]
confidence: official+verified
verified_at: 2026-08-11
env: 微信/支付宝开发者工具实测；抖音开放平台「视图层」目录核对（仅 TTML / TTSS / 基础组件）
repro: manual: 抖音 TTML 里试 <wxs>/<import-sjs> 是否被识别；微信/支付宝各建一个视图层脚本验证导出机制
expires_when: 抖音新增视图层脚本能力，或任一方改变模块规范/语法标准
sources:
  - https://opendocs.alipay.com/mini/framework/sjs
  - https://developers.weixin.qq.com/miniprogram/dev/framework/view/wxs/
  - https://developer.open-douyin.com/docs/resource/zh-CN/mini-app/develop/tutorial/miniapp-framework/view/ttml
---

## 结论

| 维度 | 微信 WXS | 支付宝 SJS | 抖音 |
|---|---|---|---|
| 视图层脚本 | ✅ | ✅ | ❌ 无对等物 |
| 模块导出 | CommonJS `module.exports` | ES module `export default` | — |
| 引入方式 | `<wxs module="m" src>` | `<import-sjs name="m" from>` | — |
| 语法 | ES5 子集 | ES5 子集 + 部分 ES6（let/const/箭头/模板串/解构） | — |
| 不支持 | try-catch / function* / for-of / Promise / class | 同上 | — |

## 反例 / 症状

- 把 `.wxs` 直接改名成 `.sjs`：支付宝端 `module.exports` 不被识别，整个视图层脚本静默失效。
- 在抖音模板里依赖 WXS 做格式化/过滤：无处安放，只能把计算移回逻辑层 `setData`。

## 迁移影响

- 三端统一的模板内计算要"下沉到逻辑层预计算"，不要指望视图层脚本；抖音端根本没有这条通路。
- 微信 ↔ 支付宝的视图层脚本必须重写导出方式，不是改扩展名。
