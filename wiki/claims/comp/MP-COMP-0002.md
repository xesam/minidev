---
id: MP-COMP-0002
kind: difference
claim: 支付宝组件用 props + onXxx 回调传事件、生命周期是 didMount/didUnmount，且支持 relations/observers/mixins；抖音 Component 与微信几乎一致
platforms: [wx, my, tt]
confidence: official+verified
verified_at: 2026-08-11
env: 支付宝开发者工具 3.x / 微信工具 Stable；对照支付宝「组件对象」页（2025-06-20）
repro: manual: 三端各写一个带属性与事件的组件，对比属性声明、生命周期命名与事件触发写法
expires_when: 支付宝组件构造器参数调整，或抖音引入 props 风格
sources:
  - https://opendocs.alipay.com/mini/framework/component_object
  - https://developers.weixin.qq.com/miniprogram/dev/framework/custom-component/
---

## 结论

| 维度 | 微信 | 支付宝 | 抖音 |
|---|---|---|---|
| 属性定义 | `properties` | `props` | 同微信 |
| 生命周期 | `created/attached/ready/detached` | `onInit/didMount/didUpdate/didUnmount` | 同微信 |
| 事件 | `this.triggerEvent` | `this.props.onXxx()` | 同微信 |
| 关系 | `relations` | `relations`（2.8.5+，非微信独有） | 支持 |
| 复用 | `behaviors` | `mixins`（2.8.2+） | 支持 behaviors |

## 反例 / 症状

- 照搬微信组件到支付宝：`properties` 不生效、`triggerEvent` 无接收方、`attached` 不执行（应为 `didMount`）。
- 误以为 `relations` 是微信独有——支付宝 2.8.5+ 也有。

## 迁移影响

- 跨端组件库必须每端一套组件实现（可共享逻辑，不共享构造器参数形态）。
- 事件约定从 `triggerEvent` 改成 `props.onXxx`，需要适配层统一。

🔗 相关：[[MP-VIEW-0003]]
