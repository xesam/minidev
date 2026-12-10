---
id: MP-VIEW-0003
kind: difference
claim: AXML 用 a:if / a:for，事件绑定是 onTap / catchTap（微信 bind:tap / catch:tap），双向绑定机制也不同；WXML 的指令前缀整体换成 a:
platforms: [wx, my]
confidence: official+verified
verified_at: 2026-08-11
env: 支付宝开发者工具 3.x / 微信工具 Stable；对照支付宝 AXML / 条件渲染 / 列表渲染官方页
repro: manual: 同一页面模板分别用 wx: 与 a: 前缀写，看编译结果与事件是否触发
expires_when: 任一方模板语法调整
sources:
  - https://opendocs.alipay.com/mini/framework/axml
  - https://developers.weixin.qq.com/miniprogram/dev/framework/view/wxml/
---

## 结论

| 维度 | 微信 WXML | 支付宝 AXML |
|---|---|---|
| 文件扩展名 | `.wxml` | `.axml` |
| 条件渲染 | `wx:if` | `a:if` |
| 列表渲染 | `wx:for` | `a:for` |
| 事件绑定 | `bind:tap` / `catch:tap` | `onTap` / `catchTap` |
| 数据绑定 | `{{msg}}` | `{{msg}}`（一致） |
| 双向绑定 | `model:value` | `controlled` 🟡 |

## 反例 / 症状

- 模板从 WXML 复制到 AXML，只改扩展名：`wx:if` 被当普通属性忽略，整块内容条件失效但页面不报错。
- 事件写成 `bind:tap`，支付宝端不触发。

## 迁移影响

- 模板层跨端必须做语法转换（构建期 AST 改写），不能靠运行时。
- 事件命名差异意味着跨端组件库的模板不能共用同一份源码。
