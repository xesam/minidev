// share.config.ts —— 默认配置：把 @mini-dev/hook + unipath + router 接成
// "自动构建分享链接 / 首页自动分发"。导入即完成全局分享兜底注入。
import { _Page, _Component } from '@mini-dev/hook';
import { UniPath } from '@mini-dev/unipath';

// ---- 可配项 ----
// 微信 onShareAppMessage 的 path 必须以 / 开头，否则 query 会被丢掉。
export const HOME = '/pages/index/index';   // 决策2：落地首页（unipath basePath），可配
export const HOME_NAME = 'home';            // 首页分享 name
export const DEFAULT_TITLE = '默认分享标题';

// 1) 分享 URL 构造器：固定落首页，type=share 作为分发触发标记。
//    有 $_name 即编码 to；未声明 $_name 时不编码 to（决策4：回退分享到首页）。
export const shareUrl = new UniPath({
    basePath: HOME,
    type: 'share',
    paramsFn: (name, type) => (name ? { to: name, type } : { type })
});

// 2) hook 全局分享兜底：约定只有 data.$_name 是分享约定字段（页面身份，静态，与路由同名空间）。
//    title / imageUrl / params 都是运行时动态内容，由页面 onShareAppMessage 返回、经 result 传入，
//    hook 不再读任何 data.$_share*。Page 走 onShareAppMessage，Component（作页面用）走
//    methods.onShareAppMessage，两者仅注册路径不同，分享逻辑共用同一个 shareHook。
//    afterReturn 的 this 为运行时页面/组件实例（object-hook 以 .apply(this, ...) 调用），
//    result 为页面自身 onShareAppMessage 的返回值（未定义则为 undefined）。
function shareHook() {
    return {
        afterReturn(this: any, result: any) {
            const { $_name } = this.data || {};
            const r = result || {};
            return {
                title: r.title || DEFAULT_TITLE,
                // r.path 为逃生口：页面可整体覆写 path；否则按 $_name + r.params 由 unipath 拼接，
                // params 经分享链接 query → 首页 autoDispatch → router params → 目标页 onLoad 透传。
                path: r.path || shareUrl.buildUrl($_name || '', r.params || {}),
                imageUrl: r.imageUrl,
            };
        }
    };
}

_Page.use({ onShareAppMessage: shareHook });
_Component.use({ 'methods.onShareAppMessage': shareHook });

// 页面侧按约定 import 被装饰过的构造函数（保留官方 App/Page/Component 调用签名 + .use 装饰）。
export { _Page, _Component };

// 3) 首页自动分发：仅 type=share 且携带 to 时 navigateTo 到目标页（决策3：首页留栈）。
//    to 等于首页 name 时跳过，避免 reLaunch/navigateTo 到自身（决策6：防自跳）。
//    剥离 to 后余下参数作为 router params 透传给目标页 onLoad（决策8）。
export function autoDispatch(options: Record<string, string> | undefined, router: { navigateTo(o: any): any }) {
    if (!options || options.type !== 'share') return;
    const { to, ...params } = options;
    if (to && to !== HOME_NAME) router.navigateTo({ name: to, params });
}
