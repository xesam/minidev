/// <reference path="./types/index.d.ts" />

// 本演示项目通过 npm 依赖消费三个 @mini-dev/* 包。
// - @mini-dev/unipath 自带 dist/cjs/index.d.ts，无需 shim；
// - @mini-dev/hook 与 @mini-dev/router 不发布类型声明，这里给出宽松但可用的类型：
//   * hook 的 _App/_Page/_Component 保留各框架构造函数的原始调用签名（typeof App/Page/Component），
//     这样页面侧 import 后 onShareAppMessage、methods 等仍按官方类型检查、`this` 有类型；
//     额外叠加 .use / .create / .mount 的签名供 share.config 装饰使用。
//   * router 的 Router 只声明演示中用到的方法。
interface HookCtor<F> {
    // 保留原始构造函数（App/Page/Component）的调用签名，页面侧 import 后仍按官方类型检查；
    // 额外叠加 .use / .create / .mount 供 share.config 装饰使用。
    use(decoration: any): HookCtor<F>;
    create(constructor: any): HookCtor<F>;
    mount(name: string, host?: any): void;
}
type Hooked<F> = F & HookCtor<F>;

declare module '@mini-dev/hook' {
    export const _App: Hooked<typeof App>;
    export const _Page: Hooked<typeof Page>;
    export const _Component: Hooked<typeof Component>;
    const _default: { _App: Hooked<typeof App>; _Page: Hooked<typeof Page>; _Component: Hooked<typeof Component> };
    export default _default;
}

declare module '@mini-dev/router' {
    export class Router {
        constructor(options?: any);
        use(name: string | any, handler?: any): this;
        before(h: (data: any) => any | Promise<any>): this;
        navigateTo(opt: any): any;
        redirectTo(opt: any): any;
        reLaunch(opt: any): any;
        switchTab(opt: any): any;
        navigateBack(opt: any): any;
        name(): string;
        basePath(p?: string): string | this;
    }
}
