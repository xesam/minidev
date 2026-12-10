---
name: minidev-wrap-native-method
description: 把一个小程序原生方法（wx/my/tt 的 getLocation / chooseLocation / getFuzzyLocation 等）包装成跨平台的「增强方法」——套洋葱中间件（缓存 / 超时 / 重试 / 取消 / 权限），原生入参/响应/错误原样透传，只增强不归一。用于在 @mini-dev/location（或任何遵循「augment-only + koa-compose 洋葱中间件 + 平台子路径」范式的库）里新增/包装一个原生方法时，按 9 步流程落地。当用户说「包一个 XX 原生方法」「给 XX 方法加缓存/超时/重试」「新增 chooseLocation」「把 wx.my 的 XX 方法接到这个库里」「加一个新的定位/位置相关原生 API」时触发——即便没明说「按范式」，只要意图是往这套洋葱中间件框架里接一个新原生方法就应触发。不要用于完全独立、不沿用此范式的新库设计；也不要用于只改某个已有中间件行为的局部调整。
---

# minidev Wrap Native Method

## Goal

把一个小程序原生方法（`wx/my/tt` 上的方法）包成一个**增强方法实例**：自带洋葱中间件链 + 独享缓存 + 外层重试，同时**原生入参、原生响应、原生错误原样透传**——只增强，不归一。

本 skill 沉淀自 `@mini-dev/location` 的实现范式。范式核心是「**给原生方法套洋葱中间件，平台差异由消费方选子路径暴露，库不探测、不归一**」。当你往这套框架里接一个新原生方法时，按下面的原则与 9 步流程走，能避开该项目踩过的所有坑（参数撞名、Promise 缺权限返 undefined、重试放进链内、缺方法静默降级……）。

## 范式的核心心智模型

`createMethod(name, {platform})` 把一个原生方法变成增强方法实例，做四件事：

1. **懒绑 Provider**：首次调用才读 `globalThis[platform]`，用 `createProvider(native, platform)` 把原生方法 `fn.bind(native)` 出来 + 注入该平台的 `isTransientError`。import 不抛、不探测。
2. **拆参数**：调用选项 = 原生参数平铺顶层 + 保留字段 `ext` + 原生回调 `success/fail/complete`。只剥固定 4 键 `{ext, success, fail, complete}`，其余原样 `nativeArgs` 喂原生。
3. **建链 + 外层 retry**：`compose([abort, cache, timeout, ...默认interceptors, ...ext.interceptors, core])(ctx)`，外层 `runWithRetry` 包裹整条链。
4. **双形态返回**：有回调 → 返回 `undefined` 异步触发 `success/fail/complete`（与原生一致）；无回调 → 返回 `Promise<原生响应>`。

`core` 是链尾，**用 `promisify` 以回调形式调原生**（不是 Promise 形式），结果写 `ctx.result`，失败 `throw` 原生 err（不归一）。

## 九条标准原则

| # | 原则 | 体现 |
|---|---|---|
| 1 | **只增强、不归一** | 原生入参原样进、原生结果原样出、原生错误原样 reject。库绝不 normalize 坐标系/字段名/错误码。 |
| 2 | **库控制隔离命名空间** | 库控制全收敛到保留字段 `ext`（`timeout/maxAge/retry/signal/interceptors`），原生参数平铺顶层。只剥固定 4 键——未来原生新增参数也不会与库撞名（旧版 `type` 冲突 bug 的教训）。 |
| 3 | **平台由消费方选定，库不探测** | 无 `detect.ts`。`platform` = 原生全局名 = 子路径名。懒绑 `globalThis[platform]`，import 不抛。 |
| 4 | **洋葱中间件 + retry 外层** | koa-compose 的 `next()` 只能调一次（内部 index 守卫），所以重试不能是链内中间件——做成 `runWithRetry` 外层 runner，失败重跑整条链。 |
| 5 | **中间件按 `ext` opt-in 激活** | `maxAge>0` 才缓存、`timeout>0` 才计时、`retry>0` 才重试、`signal` 才取消。全省略 = 纯透传。这是「包一层等于没包」的安全底线。 |
| 6 | **链路顺序固定** | `abort → cache → timeout → 方法默认 interceptors → ext.interceptors → core`，retry 在最外层。前置短路型中间件命中后不调原生。 |
| 7 | **core 用回调 `promisify` 调原生** | 规避微信 Promise 形式缺权限返 `undefined`；结果写 `ctx.result`，失败 `throw` 原生 err（不转库错误）。 |
| 8 | **终态判定两段式** | `LocationError`（库源：超时/取消/不支持/权限）→ 一律不重试；原生错误 → 交 `provider.isTransientError(err)` 决定（缺省默认可重试）。 |
| 9 | **缺方法不静默降级** | Provider 缺该方法 → core 抛 `UNSUPPORTED`，fuzzy 不回退精确。 |
| 10 | **洋葱引擎保持 external** | `koa-compose` 是普通 `dependencies`，不内联打包进 `dist`——产物里保留 `require('koa-compose')`；子路径只 `require('./index')`，不内联主包。`dist/cjs/package.json` 必须透传 `dependencies`，否则微信小程序运行时找不到 deps 会拒绝跨包 `require('koa-compose')`（即便它已构建进 `miniprogram_npm`）。 |

贯穿约定：**回调模式与原生一致返回 `undefined`**，否则返回 `Promise`。这是「看起来就像原生」的关键。

## 两个反直觉的 gotcha（最容易做错，务必记住）

1. **重试不是中间件**——koa-compose 的 `next()` 有 index 守卫只能调一次，所以重试必须是**外层 runner** 重跑整条 compose 链，而不是链内某层循环 `next()`。
2. **core 用回调 `promisify` 而不是 Promise 形式调原生**——微信某些缺权限场景下原生 Promise 形式会返回 `undefined` 而非 reject，只有回调形式能拿到真实的 `fail`。这条经验直接决定了 `core` 的实现形态。

## 标准流程（9 步）

按顺序执行。每步都给了「为什么」，照着做的同时理解原因，遇到范式外的具体情况能自己判断。

### Step 1 — 横向勘测原生方法

确认三平台（wx/my/tt）下该方法的：方法名是否一致、参数形态、回调形态（`success/fail/complete`）、错误形态（`errMsg` 文本 vs `error` 数字码）。结论决定要不要 per-platform 策略、要不要在 `Provider` 接口里加可选方法。

**为什么**：三平台错误形态不同（微信/抖音是 `{errMsg}` 文本，支付宝是 `{error, errorMessage}` 数字码），重试判定必须按平台分别写；方法名偶尔也有差异（如支付宝无 `getFuzzyLocation`），缺失要走 `UNSUPPORTED` 而不是兜底。

### Step 2 — 命名空间隔离

确认库控制字段都进 `ext`，原生参数平铺顶层；核对 `LIB_KEYS`（`{ext, success, fail, complete}`）这 4 个保留键**不和该方法的任何原生参数撞名**。

**为什么**：旧版曾把库控制的 `type` 平铺到顶层，与原生 `type` 参数撞名出 bug。把库控制收敛到 `ext`、只剥固定 4 键，能保证未来原生新增参数也不撞名。新方法若原生参数恰好叫 `ext`/`success`/`fail`/`complete`，停下来想清楚——这很罕见，但一旦中招就是无声错乱。

### Step 3 — 扩 Provider

在 `src/providers/base.ts` 的 `createProvider` 的 `pick(...)` 列表加该方法。缺失置 `undefined`，不抛——让 core 在调用时按 `UNSUPPORTED` 处理，保持「缺方法不静默降级」。三平台方法名一致就共用一个 `pick`。同步在 `src/types.ts` 的 `Provider` 接口加该方法的签名（可选方法加 `?`）。

**为什么**：Provider 是「唯一知道平台的地方」。把原生方法绑出来 + 注入该平台策略，集中在一处；缺方法留 `undefined` 让 core 抛 `UNSUPPORTED`，比在 provider 构造时抛错更可控（调用方按需触发，import 不抛）。

### Step 4 — 加 per-platform 瞬态策略

若该方法可重试，在 `src/providers/strategies.ts` 的 `TRANSIENT[platform]` 里补该方法的错误判定。微信/抖音看 `errMsg` 文本（排除 `auth|deny|permission|not\s*support|cancel|timeout`），支付宝看 `error` 数字码（权限/拒绝/不再询问是终态，网络/定位失败可重试）。同步 `test/strategies.test.ts`。

**为什么**：重试判定必须按平台错误形态分别写；终态（权限/不支持/取消/超时）重试无意义且会卡死用户，必须识别为不可重试。策略单点收敛在 `strategies.ts`，便于审计与测试。

### Step 5 — core 透传分支

`src/method.ts` 的 `core` 里按 `ctx.method` 选 `fn`，用 `promisify(fn, ctx.nativeArgs)` 调，结果写 `ctx.result`，失败 `throw` 原生 err（不要转成 `LocationError`）。`method` 的联合类型字面量扩一个值。同步 `CreateMethodOptions` / `AugmentedMethod` 的 `name` 类型（若该方法的入参/出参形态与现有方法差异大）。

**为什么**：core 是「纯透传」的物理体现——回调形式调原生规避微信 Promise 缺权限坑，结果原样写、错误原样抛，绝不归一。把新方法挂进 core 的 `ctx.method` 分支，就接入了整条增强链。

### Step 6 — 挂中间件链

决定新中间件位置：前置短路型（abort/cache/timeout）靠前；业务/权限型放在「方法默认 interceptors」之后、「`ext.interceptors`」之前。在 `src/method.ts` 的 `chain` 数组按位置插入。中间件本身放 `src/middleware/<name>.ts`，**必须是 `ext` opt-in 式**（不读 `ext` 对应字段就 `return next()`）。若该方法需要专属中间件（如 permission 这种基于 scope 的预判），写成工厂函数导出，**不进默认链**，由调用方按需装入 `createMethod({ interceptors: [...] })`。

**为什么**：链路顺序决定语义——abort/cache/timeout 必须在 core 之前才有意义（短路不调原生）；opt-in 激活保证「包一层等于没包」，不破坏纯透传底线；权限这类 UX 强相关的中间件不进默认链，把弹窗/openSetting 的选择权交给 app。

### Step 7 — 写中间件 + 100% 覆盖

新建 `test/<name>.test.ts`。该项目覆盖率阈值卡死 100（statements/branches/functions/lines），低于则 `npm test` 失败。中间件里凡有「迟到 success 忽略」逻辑（timeout/abort），都要 `done` 标记防双 resolve。可注入 `now`/`delay`/`native` 等便于测试。

**为什么**：覆盖率卡死 100 是该项目的硬约束，新代码不达标会直接挂 CI。`done` 标记是 timeout/abort 中间件正确性的关键——超时后迟到的 success 若不被忽略，会覆盖已 reject 的状态导致无声错乱。

### Step 8 — 平台单例 + 构建导出

- `src/platform/{wx,my,tt}.ts`：按各平台支持的方法导出单例（不支持的方法不导出，如支付宝不导出 `getFuzzyLocation`）。
- `tsdown.config.ts` 的 `entry` 加子路径。
- `package.json` 的 `exports` 加子路径映射。
- 小程序「构建 npm」落点 `miniprogram: "dist/cjs"`，新增子路径的 CJS 产物要在 `dist/cjs/` 下可 require（详见 `minidev-npm-publish-config` skill）。
- **保持 `koa-compose` external**：tsdown 不内联 `koa-compose`，产物里保留 `require('koa-compose')`；新增子路径 entry 只 `require('./index')`，不内联主包代码。`tsdown.config.ts` 的 `onSuccess` 给 `dist/cjs/package.json` 写 `{ type: 'commonjs', main: 'index.js', dependencies: pkg.dependencies }`——`dependencies` 必须透传，否则微信小程序运行时找不到 deps 会拒绝跨包 `require('koa-compose')`（即便它已构建进 `miniprogram_npm`）。新增构建 pass 时同理，不要漏写这步。

**为什么**：消费方通过 `/wx` `/my` `/tt` 子路径选平台，库主包不探测、无默认单例。新增方法若开了新子路径，构建配置与 package exports 必须同步，否则子路径不可消费。`koa-compose` 保持 external 是洋葱引擎复用的前提——内联会让每个子路径产物都带一份 koa-compose 副本、且破坏 `dist/cjs/package.json` 的 `dependencies` 契约，微信运行时跨包 require 直接失败；这种错误构建/类型检查全程不报，只在微信运行时才炸。

### Step 9 — 公开 API 收敛 + 测试同步

`src/index.ts` 只导出公开符号（`createMethod`/`LocationError`/公开中间件工厂如 `permission` + 公开类型），内部实现（`LocationCache`/`createProvider`/`TRANSIENT` 等）不导出。同步 `test/index.test.ts` 里「不导出内部细节」的断言。

**为什么**：公开 API 收敛是该项目约定，`test/index.test.ts` 有断言锁定「不导出内部细节」，加新导出后要同步这条断言否则测试挂。改公开 API 不需考虑向后兼容（v1），但收敛边界要守。

## Validation

落地后按这个清单验证（对应项目的 `npm test` / `npx tsc --noEmit` / `npm run build`）：

1. `npx tsc --noEmit` 通过——新方法签名、Provider 接口、core 分支都类型对齐。
2. `npm test` 通过且覆盖率仍 100——新中间件、新策略、core 新分支都有测试覆盖。
3. `npm run build` 产出 `dist/cjs` + `dist/esm` + per-format `.d.ts`，新子路径在 `dist/cjs/` 下可 `require`。
4. 缺方法的平台：调用应抛 `UNSUPPORTED`（`LocationError`，code 可判），而非静默 undefined 或回退其他方法。
5. 全省略 `ext` 的一次调用：行为等价于直接调原生（纯透传底线）——结果形态、错误形态与原生一致。
6. 回调模式（传 `success`/`fail`/`complete`）返回 `undefined`，回调异步触发；Promise 模式返回 `Promise<原生响应>`。

## 模板与参考

- 完整的可复制骨架（`createMethod` / `core` / 各中间件 / `promisify` / `LocationCache` / `runWithRetry`）与逐行注释，见 [references/wrapping-template.md](references/wrapping-template.md)。第一次落地或记不清实现细节时读它。
- 范式的权威实现是 `@mini-dev/location` 仓库本身（`src/method.ts`、`src/types.ts`、`src/providers/base.ts`、`src/middleware/*.ts`）。本 skill 与该仓库的 CLAUDE.md 一致；若两者冲突，以仓库代码为准。

## 约束

- 只增强，不归一——任何时候都不要在库里 normalize 原生入参/响应/错误。
- 重试必须是外层 runner，不要做成链内中间件。
- core 用回调 `promisify` 调原生，不要用原生 Promise 形式。
- 缺方法抛 `UNSUPPORTED`，不要静默降级或回退。
- 中间件按 `ext` opt-in 激活；全省略 = 纯透传。
