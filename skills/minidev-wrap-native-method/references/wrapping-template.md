# 包装模板（可复制骨架）

本文件是 `createMethod` 范式的完整骨架，带逐行「为什么」注释。第一次落地或记不清实现细节时读它。代码来自 `@mini-dev/location`，已脱去定位专属逻辑、保留通用结构。

## 目录

1. [types.ts — 类型骨架](#typests--类型骨架)
2. [errors.ts — 库源错误](#errorsts--库源错误)
3. [util.ts — promisify 与稳定键](#utilts--promisify-与稳定键)
4. [providers/base.ts — Provider 构造器](#providersbasetts--provider-构造器)
5. [providers/strategies.ts — per-platform 瞬态判定](#providersstrategiestts--per-platform-瞬态判定)
6. [method.ts — createMethod 与 core](#methodts--createmethod-与-core)
7. [middleware/*.ts — 各中间件](#middlewarets--各中间件)
8. [platform/*.ts — 平台单例](#platformts--平台单例)

---

## types.ts — 类型骨架

```ts
/** 平台标识 = 原生全局名 = 子路径名。消费方显式选定，库不探测。 */
export type Platform = 'wx' | 'my' | 'tt';

/** 库源错误码（仅库自身动作）。原生错误不归一、原样透传。 */
export type LocationErrorCode =
    | 'TIMEOUT'
    | 'CANCELLED'
    | 'UNSUPPORTED'
    | 'PERMISSION_DENIED'
    | 'PERMISSION_BLOCKED';

/**
 * 库控制，装在调用选项的保留字段 `ext` 里，与原生参数命名空间隔离。
 * 原生参数直接平铺在调用选项顶层，库只剥掉 `ext` 与 `success`/`fail`/`complete`，
 * 其余原样透传——这样未来原生新增参数也不会与库控制撞名。
 */
export interface ExtControls {
    timeout?: number;      // >0 启用 Promise.race 计时
    maxAge?: number;       // >0 启用缓存
    retry?: number;        // 仅对瞬态错误的重试次数
    signal?: AbortSignal;  // 触发即抛 CANCELLED
    interceptors?: Interceptor[];  // 单次追加拦截器
}

/** 调用选项 = 原生参数平铺 + 保留字段 ext + 原生回调。 */
export type LocationOptions = Record<string, unknown> & { ext?: ExtControls };

/** 贯穿中间件的上下文。 */
export interface LocationContext {
    method: 'getLocation' | 'getFuzzyLocation';  // 新方法在这里扩字面量
    options: LocationOptions;       // 调用者传入的完整入参
    nativeArgs: Record<string, unknown>;  // 剥掉 4 键后喂给原生的
    ext: ExtControls;
    provider: Provider;
    result?: unknown;               // 原生响应原样存放
    state: Record<string, unknown>; // 中间件之间自由传值的口袋
}

/** 洋葱中间件签名（koa-compose 风格）。 */
export interface Interceptor {
    (ctx: LocationContext, next: () => Promise<void>): Promise<void>;
}

/**
 * Provider：唯一知道平台的地方。按统一方法签名封装 wx/my/tt。
 * 缺失方法置 undefined，core 按 UNSUPPORTED 处理。
 */
export interface Provider {
    platform: Platform;
    getLocation(args: Record<string, unknown>): void;
    getFuzzyLocation?(args: Record<string, unknown>): void;
    // 权限相关方法供可选 permission 中间件使用，core 不依赖
    getSetting?(args: { success: (res: { authSetting: Record<string, boolean> }) => void; fail?: (e: { errMsg: string }) => void; }): void;
    authorize?(args: { scope: string; success?: () => void; fail?: (e: { errMsg: string }) => void; }): void;
    openSetting?(args: { success?: (res: { authSetting: Record<string, boolean> }) => void; fail?: (e: { errMsg: string }) => void; }): void;
    /** 判定一个原生错误是否值得重试。由 createProvider 按平台注入默认实现。 */
    isTransientError?(err: unknown): boolean;
}
```

**为什么**：`LocationContext` 是中间件链的共享黑板——`nativeArgs`/`ext`/`result`/`state` 把「透传什么」「控制什么」「中间件传什么」分得很清。`Provider` 接口把平台差异封在一处，core 只面向 `Provider` 不面向 `wx/my/tt`。

---

## errors.ts — 库源错误

```ts
import type { LocationErrorCode, Platform } from './types';

/**
 * 库源错误类型。code 是调用方判断分支的稳定依据。
 * 仅用于库自身动作（超时、取消、方法缺失、权限预判）；原生错误不归一、原样透传。
 */
export class LocationError extends Error {
    code: LocationErrorCode;
    platform: Platform;
    raw?: unknown;

    constructor(code: LocationErrorCode, message: string, platform: Platform, raw?: unknown) {
        super(message);
        this.name = 'LocationError';
        this.code = code;
        this.platform = platform;
        this.raw = raw;
        // 恢复原型链（ts 编译到 ES5 target 时子类化 Error 会丢链）
        Object.setPrototypeOf(this, LocationError.prototype);
    }
}
```

**为什么**：`code` 是稳定契约，调用方用它分支，不依赖 message 文本。`Object.setPrototypeOf` 是 TS 编到 ES5 时子类化 Error 的必修课（项目 `target: es2015`，但保险起见保留）。`raw` 装原始对象供调试，但不参与归一。

---

## util.ts — promisify 与稳定键

```ts
/**
 * 把原生 { success, fail } 回调式 API 转成 Promise。
 * 统一 core 与 permission 中间件对原生回调的处理。
 * 必须用回调形式——微信缺权限时 Promise 形式会返 undefined 而非 reject。
 */
export function promisify<R>(fn: (opts: any) => void, args: Record<string, unknown>): Promise<R> {
    return new Promise<R>((resolve, reject) => {
        fn({ ...args, success: resolve, fail: reject });
    });
}

/**
 * 稳定序列化一个对象为字符串：按 key 排序，使等价对象产出相同串。
 * 用作缓存键，避免对象 key 顺序差异导致 miss。
 */
export function stableKey(obj: Record<string, unknown>): string {
    return JSON.stringify(obj, Object.keys(obj).sort());
}
```

**为什么**：`promisify` 是 core 调原生的唯一通道——回调形式规避微信坑。`stableKey` 保证 `{a:1,b:2}` 和 `{b:2,a:1}` 命中同一缓存槽。

---

## providers/base.ts — Provider 构造器

```ts
import type { Platform, Provider } from '../types';
import { TRANSIENT } from './strategies';

/**
 * 通用 Provider 构造器：把一个原生全局（wx/my/tt）按方法名转发成 Provider。
 * 三平台方法名一致就共用一个 pick；缺失的方法置 undefined，调用方按 UNSUPPORTED 处理。
 * platform 与原生全局名一致，并由 createProvider 注入该平台的 isTransientError。
 */
export function createProvider(native: any, platform: Platform): Provider {
    const pick = (name: string) => {
        const fn = native ? native[name] : undefined;
        return typeof fn === 'function' ? fn.bind(native) : undefined;
    };

    const getLocation = pick('getLocation');
    if (typeof getLocation !== 'function') {
        // 没有 getLocation 的运行时算不上可用的定位平台
        throw new Error(`[@mini-dev/location] ${platform}: getLocation not found`);
    }

    return {
        platform,
        getLocation,
        getFuzzyLocation: pick('getFuzzyLocation'),
        getSetting: pick('getSetting'),
        authorize: pick('authorize'),
        openSetting: pick('openSetting'),
        isTransientError: TRANSIENT[platform]
    };
}
```

**为什么**：`fn.bind(native)` 保证原生方法拿到正确的 `this`（`wx.getLocation` 裸用会丢 `this`）。`getLocation` 是硬门槛（没有就不算定位平台），其余方法缺失置 `undefined`，由 core 在调用时抛 `UNSUPPORTED`——这样 import 不会抛，调用方按需触发错误。

---

## providers/strategies.ts — per-platform 瞬态判定

```ts
import type { Platform } from '../types';

/**
 * 各平台「原生错误是否值得重试」的默认判定。retry runner 在错误非 LocationError 时调用它。
 *
 * 平台错误形态不同：微信/抖音是 { errMsg } 文本，支付宝是 { error, errorMessage } 数字码。
 * 权限类、不支持、取消、超时均属终态不重试；其余（网络/定位瞬时失败）可重试。
 */
export const TRANSIENT: Record<Platform, (err: unknown) => boolean> = {
    wx: (err) => !/auth|deny|permission|not\s*support|cancel|timeout/i.test(String((err as any)?.errMsg ?? '')),
    tt: (err) => !/auth|deny|permission|not\s*support|cancel|timeout/i.test(String((err as any)?.errMsg ?? '')),
    // 支付宝 error 数字码：11=定位权限未开启, 2001=拒绝授权, 2002/2003=总是拒绝, 2004=不再询问；均终态。
    // 12=网络定位失败、13=定位失败、14=基站/WiFi 空 → 可重试。
    my: (err) => ![11, 2001, 2002, 2003, 2004].includes((err as any)?.error),
};
```

**为什么**：策略单点收敛、按平台分别写。终态识别是重试正确性的关键——把权限拒绝当瞬态会无限重试卡死用户。

---

## method.ts — createMethod 与 core

```ts
import { LocationError } from './errors';
// koa-compose 是普通 dependencies，构建时保持 external——产物里保留 require('koa-compose')，
// 不要被任何 bundler 内联。子路径同样只 require('./index')，不内联主包。
// dist/cjs/package.json 必须透传 dependencies，否则微信运行时拒绝跨包 require('koa-compose')。
import compose from 'koa-compose';
import { createProvider } from './providers/base';
import { LocationCache, createCacheInterceptor } from './middleware/cache';
import { createTimeoutInterceptor } from './middleware/timeout';
import { createAbortInterceptor } from './middleware/abort';
import { defaultDelay, runWithRetry } from './middleware/retry';
import { promisify } from './util';
import type { ExtControls, Interceptor, LocationContext, LocationOptions, Platform, Provider } from './types';

/** 库保留键：剥掉这 4 个，其余原样作为原生参数透传。 */
const LIB_KEYS = new Set(['ext', 'success', 'fail', 'complete']);

export interface CreateMethodOptions {
    platform: Platform;            // = 原生全局名。首次调用懒绑 globalThis[platform]，库不探测。
    native?: any;                 // 可选注入原生对象（测试用）；缺省则首次调用读 globalThis[platform]。
    interceptors?: Interceptor[]; // 该方法实例的默认拦截器（链中位于内置拦截器之后、单次拦截器之前）。
    cacheSize?: number;            // 该方法独享的缓存容量，默认 3。
    retryDelay?: (ms: number) => Promise<void>;  // 可注入的重试退避函数，便于测试。
}

export type AugmentedMethod = (opts?: LocationOptions) => Promise<unknown> | undefined;

/**
 * 把一个原生方法包成一个增强方法实例：
 * 自带拦截器链（abort/cache/timeout/用户/单次/core）+ 独享缓存 + retry 外层。
 * 原生参数与响应原样透传；库控制走 ext；回调模式与原生一致（返回 undefined）。
 */
export function createMethod(name: 'getLocation' | 'getFuzzyLocation', opts: CreateMethodOptions): AugmentedMethod {
    const { platform, native: nativeOpt, interceptors = [], cacheSize = 3, retryDelay = defaultDelay } = opts;
    let provider: Provider | null = null;
    const cache = new LocationCache(cacheSize);

    function ensureProvider(): Provider {
        if (provider) return provider;
        const native = nativeOpt ?? (globalThis as Record<string, unknown>)[platform];
        if (!native || typeof (native as any).getLocation !== 'function') {
            throw new LocationError('UNSUPPORTED', `[@mini-dev/location] ${platform}: getLocation not found`, platform);
        }
        provider = createProvider(native as any, platform);
        return provider;
    }

    return function method(callOpts: LocationOptions = {}): Promise<unknown> | undefined {
        const ext: ExtControls = callOpts.ext ?? {};
        const nativeArgs: Record<string, unknown> = {};
        for (const k in callOpts) {
            if (!LIB_KEYS.has(k)) nativeArgs[k] = callOpts[k];  // 只剥 4 键，其余原样
        }
        const success = callOpts.success as ((r: unknown) => void) | undefined;
        const fail = callOpts.fail as ((e: unknown) => void) | undefined;
        const complete = callOpts.complete as ((r: unknown) => void) | undefined;
        const hasCallback = !!success || !!fail || !!complete;

        const run = async (): Promise<unknown> => {
            const p = ensureProvider();
            const ctx: LocationContext = {
                method: name, options: callOpts, nativeArgs, ext,
                provider: p, result: undefined, state: {}
            };
            const chain: Interceptor[] = [
                createAbortInterceptor(),
                createCacheInterceptor({ cache }),
                createTimeoutInterceptor(),
                ...interceptors,           // 方法默认
                ...(ext.interceptors ?? []), // 单次追加
                core
            ];
            // retry 在 compose 外层包裹：koa-compose 的 next() 只能调一次，无法在链内循环重试
            await runWithRetry(ctx, () => compose(chain)(ctx), { retry: ext.retry, delay: retryDelay });
            return ctx.result;
        };

        if (hasCallback) {
            // 回调模式：返回 undefined（与原生一致），异步触发 success/fail/complete
            run().then(
                (res) => { if (success) success(res); if (complete) complete(res); },
                (err) => { if (fail) fail(err); if (complete) complete(err); }
            );
            return undefined;
        }
        return run();
    };
}

/** 链尾：纯透传调原生，不 normalize。用回调 promisify 规避微信 Promise 缺权限返 undefined。 */
const core: Interceptor = async function core(ctx) {
    const fn = ctx.method === 'getLocation' ? ctx.provider.getLocation : ctx.provider.getFuzzyLocation;
    if (typeof fn !== 'function') {
        throw new LocationError('UNSUPPORTED', `${ctx.method}:fail not supported on ${ctx.provider.platform}`, ctx.provider.platform);
    }
    ctx.result = await promisify<unknown>(fn, ctx.nativeArgs);
};
```

**为什么（关键点）**：
- `LIB_KEYS` 只剥 4 键——原生参数命名空间与库控制隔离。
- `ensureProvider` 懒绑 + 缓存：import 不抛，首次调用才接触 `globalThis`。
- 链数组顺序 = `abort → cache → timeout → 默认 → 单次 → core`，retry 外层。
- `hasCallback` 分支：回调模式返回 `undefined` 是与原生一致的契约。
- `core` 用 `promisify`（回调形式）调原生，结果写 `ctx.result`，失败 `throw` 原生 err（不归一）。

---

## middleware/*.ts — 各中间件

### abort.ts

```ts
import { LocationError } from '../errors';
import type { Interceptor, LocationContext } from '../types';

/** 取消中间件：ext.signal 已 abort 或在请求中 abort 时抛 CANCELLED。原生调用无法取消，abort 后迟到的 success 被忽略。 */
export function createAbortInterceptor(): Interceptor {
    return async function abort(ctx: LocationContext, next) {
        const signal = ctx.ext.signal;
        if (!signal) return next();          // opt-in：没 signal 就纯透传
        if (signal.aborted) throw new LocationError('CANCELLED', 'getLocation:fail aborted', ctx.provider.platform);
        return new Promise<void>((resolve, reject) => {
            const onAbort = () => reject(new LocationError('CANCELLED', 'getLocation:fail aborted', ctx.provider.platform));
            signal.addEventListener('abort', onAbort);
            next().then(
                () => { signal.removeEventListener('abort', onAbort); resolve(); },
                (err) => { signal.removeEventListener('abort', onAbort); reject(err); }
            );
        });
    };
}
```

### cache.ts

```ts
import { stableKey } from '../util';
import type { Interceptor, LocationContext } from '../types';

interface CacheEntry { method: string; key: string; timestamp: number; data: unknown; }

/** 位置缓存：固定容量环形 + TTL。键为 (method, nativeArgs 的稳定串)。 */
export class LocationCache {
    private entries: CacheEntry[] = [];
    private readonly maxSize: number;
    constructor(maxSize = 3) { this.maxSize = maxSize; }

    get(method: string, key: string, maxAge: number, now: number): unknown {
        for (let i = this.entries.length - 1; i >= 0; i--) {
            const e = this.entries[i];
            if (e.method !== method || e.key !== key) continue;
            if (now - e.timestamp <= maxAge) return e.data;
            return undefined;  // 命中键但已过期：判 miss
        }
        return undefined;
    }
    set(method: string, key: string, data: unknown, now: number): void {
        this.entries.push({ method, key, timestamp: now, data });
        if (this.entries.length > this.maxSize) this.entries.shift();
    }
    clear(): void { this.entries = []; }
    get size(): number { return this.entries.length; }
}

export interface CacheInterceptorOptions { cache: LocationCache; now?: () => number; }

/** 缓存中间件：ext.maxAge > 0 时启用，命中短路、不调原生；未命中则下游取数后写入。 */
export function createCacheInterceptor(opts: CacheInterceptorOptions): Interceptor {
    const now = opts.now ?? Date.now;
    return async function cache(ctx: LocationContext, next) {
        const maxAge = ctx.ext.maxAge;
        const enabled = typeof maxAge === 'number' && maxAge > 0;
        const key = ctx.method + ':' + stableKey(ctx.nativeArgs);
        if (enabled) {
            const hit = opts.cache.get(ctx.method, key, maxAge, now());
            if (hit !== undefined) { ctx.result = hit; return; }  // 短路
        }
        await next();
        if (enabled && ctx.result !== undefined) opts.cache.set(ctx.method, key, ctx.result, now());
    };
}
```

### timeout.ts

```ts
import { LocationError } from '../errors';
import type { Interceptor, LocationContext } from '../types';

/** 超时中间件：ext.timeout > 0 时用 Promise.race 计时。原生调用无法取消，超时后迟到的 success 被 done 标记忽略。 */
export function createTimeoutInterceptor(): Interceptor {
    return async function timeout(ctx: LocationContext, next) {
        const t = ctx.ext.timeout;
        if (typeof t !== 'number' || t <= 0) return next();  // opt-in
        let done = false;  // 防 double-settle
        return new Promise<void>((resolve, reject) => {
            const timer = setTimeout(() => {
                done = true;
                reject(new LocationError('TIMEOUT', `getLocation:fail timeout ${t}`, ctx.provider.platform));
            }, t);
            next().then(
                () => { if (done) return; done = true; clearTimeout(timer); resolve(); },
                (err) => { if (done) return; done = true; clearTimeout(timer); reject(err); }
            );
        });
    };
}
```

### retry.ts（外层 runner，不是中间件）

```ts
import { LocationError } from '../errors';
import type { LocationContext } from '../types';

export interface RetryOptions { retry?: number; delay?: (ms: number) => Promise<void>; }
export function defaultDelay(ms: number): Promise<void> { return new Promise((r) => setTimeout(r, ms)); }

/**
 * 重试 runner。重试不能是 koa 中间件——koa-compose 的 next() 只能调一次（内部 index 守卫）。
 * 这里把重试做成包裹整条 compose 链的外层 runner：exec() 执行整条链，失败时按策略重跑。
 *
 * 终态判定：LocationError 一律不重试（超时/取消/不支持/权限都是终态）；
 * 原生错误交 provider.isTransientError 决定（缺省默认可重试）。
 */
export async function runWithRetry(ctx: LocationContext, exec: () => Promise<void>, opts: RetryOptions = {}): Promise<void> {
    const max = opts.retry ?? 0;
    const delay = opts.delay ?? defaultDelay;
    for (let attempt = 0; ; attempt++) {
        try { await exec(); return; }
        catch (err) {
            if (err instanceof LocationError) throw err;       // 库源错误：终态
            const isTransient = typeof ctx.provider.isTransientError === 'function'
                ? ctx.provider.isTransientError(err) : true;
            if (!isTransient) throw err;                         // 原生终态
            if (attempt >= max) throw err;                      // 重试耗尽
            ctx.result = undefined;                             // 清掉上一次残留
            await delay(Math.pow(2, attempt) * 100);             // 指数退避
        }
    }
}
```

### permission.ts（可选，不进默认链）

```ts
import { LocationError } from '../errors';
import type { Interceptor, LocationContext, Provider } from '../types';
import { promisify } from '../util';

export interface PermissionInterceptorOptions {
    scope?: string;                                     // 显式 scope；不传则按 method 选默认
    onBlocked?: (e: LocationError) => void;            // blocked 时回调，弹窗/openSetting 交给 app
}

function defaultScope(method: 'getLocation' | 'getFuzzyLocation'): string {
    return method === 'getFuzzyLocation' ? 'scope.userFuzzyLocation' : 'scope.userLocation';
}

/**
 * 可选权限中间件（不进默认链）。契约基于 authSetting 三态：
 *   true → 已授权放行；false → 曾被拒绝（blocked）抛 PERMISSION_BLOCKED + onBlocked；
 *   undefined → 未问过，调 authorize 弹窗；成功放行，失败抛 PERMISSION_DENIED。
 * 平台无 getSetting/authorize 时直接放行，交由原生自己处理。
 */
export function permission(opts: PermissionInterceptorOptions = {}): Interceptor {
    return async function permissionInterceptor(ctx: LocationContext, next) {
        const provider = ctx.provider;
        if (!provider.getSetting || !provider.authorize) return next();
        const scope = opts.scope || defaultScope(ctx.method);

        let setting: Record<string, boolean>;
        try { setting = await promisify<{ authSetting: Record<string, boolean> }>(provider.getSetting!, {}).then((r) => r.authSetting || {}); }
        catch { return next(); }  // 读不到设置不阻塞，交原生处理

        const status = setting[scope];
        if (status === true) return next();
        if (status === false) {
            const err = new LocationError('PERMISSION_BLOCKED', `authorize:fail ${scope} blocked`, provider.platform, { errMsg: `authorize:fail ${scope} blocked` });
            if (opts.onBlocked) opts.onBlocked(err);
            throw err;
        }
        try { await promisify<void>(provider.authorize!, { scope }); return next(); }
        catch (e) {
            throw new LocationError('PERMISSION_DENIED', String((e as { errMsg?: string })?.errMsg ?? 'authorize:fail auth deny'), provider.platform, e);
        }
    };
}
```

**为什么这些中间件都长一样**：
- 头部 `if (!ext.xxx) return next()` —— opt-in 激活，全省略 = 纯透传。
- `done` 标记（timeout/abort）—— 防 double-settle，迟到 success 不覆盖已 reject 状态。
- `next().then(...)` 而非 `await next()` —— 需要在 next 完成前注册副作用（timer/listener）时用 Promise 构造。
- permission 不进默认链 —— 弹窗 UX 强相关，由调用方按需 `createMethod({ interceptors: [permission(...)] })` 装入。

---

## platform/*.ts — 平台单例

```ts
// src/platform/wx.ts
import { createMethod } from '../index';

/** 微信默认单例：getLocation + getFuzzyLocation。不探测；首次调用懒绑 globalThis.wx。 */
export const getLocation = createMethod('getLocation', { platform: 'wx' });
export const getFuzzyLocation = createMethod('getFuzzyLocation', { platform: 'wx' });
```

```ts
// src/platform/my.ts
import { createMethod } from '../index';

/** 支付宝默认单例：仅 getLocation（支付宝无 getFuzzyLocation）。不探测；首次调用懒绑 globalThis.my。 */
export const getLocation = createMethod('getLocation', { platform: 'my' });
```

```ts
// src/platform/tt.ts
import { createMethod } from '../index';

/** 抖音默认单例：getLocation + getFuzzyLocation。不探测；首次调用懒绑 globalThis.tt。 */
export const getLocation = createMethod('getLocation', { platform: 'tt' });
export const getFuzzyLocation = createMethod('getFuzzyLocation', { platform: 'tt' });
```

**为什么**：消费方通过 `/wx` `/my` `/tt` 子路径选平台。各平台只导出它支持的方法（支付宝无 fuzzy 就不导出 `getFuzzyLocation`），import 不抛——懒绑在首次调用时才接触 `globalThis`。主包 `src/index.ts` 导出 `createMethod`/`LocationError`/`permission` + 公开类型，不导出平台单例、不探测。

---

## 新增一个方法的落地清单（对照 SKILL.md 9 步）

- [ ] Step 1：横向勘测 wx/my/tt 的方法名/参数/回调/错误形态
- [ ] Step 2：核对 `LIB_KEYS` 不与该方法的原生参数撞名
- [ ] Step 3：`providers/base.ts` 加 `pick`；`types.ts` 的 `Provider` 接口加签名
- [ ] Step 4：`providers/strategies.ts` 加瞬态判定；同步 `test/strategies.test.ts`
- [ ] Step 5：`method.ts` 的 `core` 加 `ctx.method` 分支；`method` 联合类型扩字面量
- [ ] Step 6：`method.ts` 的 `chain` 数组按位置挂新中间件；中间件放 `src/middleware/`，`ext` opt-in
- [ ] Step 7：`test/<name>.test.ts`，覆盖率 100；`done` 标记 / 可注入 `now`/`delay`/`native`
- [ ] Step 8：`platform/{wx,my,tt}.ts` 导出单例；`tsdown.config.ts` entry；`package.json` exports；**保持 `koa-compose` external**，`dist/cjs/package.json` 透传 `dependencies`
- [ ] Step 9：`src/index.ts` 收敛公开导出；同步 `test/index.test.ts` 的「不导出内部」断言
- [ ] Validation：`npx tsc --noEmit` / `npm test`（覆盖率 100）/ `npm run build`；缺方法抛 `UNSUPPORTED`；全省略 `ext` = 纯透传；回调模式返 `undefined`；产物里 `require('koa-compose')` 保持 external（未内联）
