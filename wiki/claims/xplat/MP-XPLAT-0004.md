---
id: MP-XPLAT-0004
kind: difference
claim: 抖音运行时没有 globalThis / window，读 globalThis.tt 会抛 TypeError；跨平台库必须用平台裸标识符
platforms: [tt]
confidence: official+verified
verified_at: 2026-08-11
env: 抖音开发者工具，编译选项 es6: true + minified: true；抖音官方「小程序运行时 → JavaScript 支持情况 → 运行限制」
repro: fixtures/tt/cases/MP-XPLAT-0004
expires_when: 复测输出 typeof globalThis 为 'object'，或抖音运行时文档删除「运行限制」中的 globalThis 条目
sources:
  - https://developer.open-douyin.com/docs/resource/zh-CN/mini-app/develop/tutorial/runtime
---

## 结论

抖音小程序运行时里：

- `typeof globalThis === 'undefined'`，`typeof window === 'undefined'`；
- 读 `globalThis.tt` 不是抛 `ReferenceError`，而是 **`TypeError: Cannot read properties of undefined (reading 'tt')`**——说明标识符能解析，只是求值成 `undefined`；
- 可用的只有平台裸标识符 `tt`，以及 `global`（实测 `'object'`，无官方出处）。

抖音官方「运行限制」明文禁止访问 `globalThis` 与 `window`，因此这不是基础库版本问题，`canIUse` 判不了、也没有降级版本可等。

## 反例 / 症状

```js
// ❌ web 习惯写法：抖音上直接 TypeError
const native = globalThis.tt;

// ❌ 看似安全的短路也救不了：globalThis 是 undefined，短路后 native 为 undefined
const native2 = globalThis && globalThis.tt;
```

`Reflection` 式探测同样不可靠——`typeof` 能判出来，但业务代码里通常不会先 `typeof` 再取属性。

## 迁移影响

- 跨平台库按平台分子路径入口（`wx` / `my` / `tt`），每个入口直接用裸标识符，**不要** `globalThis[platform]` 兜底。
- 需要在运行时判断"当前是哪个平台"时，用 `typeof wx !== 'undefined'` 这类裸标识符探测，而不是 `globalThis.wx`。
- 这条与"微信/支付宝上 `globalThis` 可用"是**不对称**的：同一份通用库在 tt 端会挂，在 wx/my 端不会——所以它必须由平台入口隔离，不能靠运行时兜底。
