# claims 索引

> 由 `tools/verify.sh --index` 生成，**勿手改**；新增 claim 后重跑一次即可。

| ID | 平台 | 结论 | 可信度 | 验证时间 | 文件 |
|---|---|---|---|---|---|
| `MP-COMP-0001` | my/tt/wx | 库的 miniprogram 字段必须写完整文件路径；支付宝/抖音只认文件形式，目录形式会「构建成功 + 产物存在 … | field-verified | 2026-09-16 | [comp/MP-COMP-0001.md](comp/MP-COMP-0001.md) |
| `MP-COMP-0002` | wx/my/tt | 支付宝组件用 props + onXxx 回调传事件、生命周期是 didMount/didUnmount，且支持 r… | official+verified | 2026-08-11 | [comp/MP-COMP-0002.md](comp/MP-COMP-0002.md) |
| `MP-OPS-0001` | wx/tt/my | CI 上传后一律是「开发版本」；微信 robot / 抖音 channel 只是来源槽位，改不了版本类型，体验版只能… | field-verified | 2026-08-21 | [ops/MP-OPS-0001.md](ops/MP-OPS-0001.md) |
| `MP-OPS-0002` | wx/tt/my | 微信/抖音用 project.private.config.json 覆盖 public 配置里的占位 appid；… | field-verified | 2026-09-05 | [ops/MP-OPS-0002.md](ops/MP-OPS-0002.md) |
| `MP-PITFALL-0001` | wx | navigateBack 回退不会重触发 onLoad（onLoad 一个页面只调用一次），返回时只有 onShow… | official+verified | 2026-12-10 | [pitfall/MP-PITFALL-0001.md](pitfall/MP-PITFALL-0001.md) |
| `MP-PITFALL-0002` | wx | 官方明确「不要定义空的 onPageScroll」——只要定义了就会产生不必要的事件派发与渲染层-逻辑层通信开销；在… | official-quoted | 2026-12-10 | [pitfall/MP-PITFALL-0002.md](pitfall/MP-PITFALL-0002.md) |
| `MP-PITFALL-0003` | wx | 5 个限频接口单用户 4 次/秒且日调用 ≤ 当日 PV 的 2 倍；wx.request 收到 4xx/5xx 也… | official-quoted | 2026-07-17 | [pitfall/MP-PITFALL-0003.md](pitfall/MP-PITFALL-0003.md) |
| `MP-PITFALL-0004` | wx | Skyline 下默认 display 是 flex、盒模型是 border-box，且不支持 float / st… | official-quoted | 2026-07-17 | [pitfall/MP-PITFALL-0004.md](pitfall/MP-PITFALL-0004.md) |
| `MP-PITFALL-0005` | wx | 分包之间默认不能互相 require/引用组件，需分包异步化（2.11.2+）且 require.async 返回 … | official-quoted | 2026-07-17 | [pitfall/MP-PITFALL-0005.md](pitfall/MP-PITFALL-0005.md) |
| `MP-PITFALL-0006` | wx/ios/android | onMemoryWarning 在 iOS 与 Android 都会触发，但 level 分级只有 Android … | official-quoted | 2026-12-10 | [pitfall/MP-PITFALL-0006.md](pitfall/MP-PITFALL-0006.md) |
| `MP-PITFALL-0007` | wx | input/textarea 的 value 是「初始内容」而非双向绑定——输入过程中回写 value 会中断输入/… | official-quoted | 2026-12-10 | [pitfall/MP-PITFALL-0007.md](pitfall/MP-PITFALL-0007.md) |
| `MP-PITFALL-0008` | wx | scope 授权被拒后再调用不再弹窗而是静默失败，必须引导用户去设置页；未在 requiredPrivateInfo… | official-quoted | 2026-07-17 | [pitfall/MP-PITFALL-0008.md](pitfall/MP-PITFALL-0008.md) |
| `MP-PITFALL-0009` | wx | 小程序模块系统只支持 js 文件，require('x.json') 运行时抛 module 'x.json.js'… | field-verified | 2026-10-13 | [pitfall/MP-PITFALL-0009.md](pitfall/MP-PITFALL-0009.md) |
| `MP-PITFALL-0010` | wx | WebView 渲染下 view 的 UA 盒模型是 content-box，原生 button 是 border-… | field-verified | 2026-10-13 | [pitfall/MP-PITFALL-0010.md](pitfall/MP-PITFALL-0010.md) |
| `MP-PITFALL-0011` | ios | safeArea.top 与 statusBarHeight 语义不同、值可能不等（灵动岛机型多约 5pt），不能合… | field-verified | 2026-10-13 | [pitfall/MP-PITFALL-0011.md](pitfall/MP-PITFALL-0011.md) |
| `MP-VIEW-0001` | wx/ios/android | video/map/canvas 等原生组件渲染在 WebView 之上，普通组件 z-index 再高也会被遮挡；… | official-quoted | 2026-08-10 | [view/MP-VIEW-0001.md](view/MP-VIEW-0001.md) |
| `MP-VIEW-0002` | ios/android/devtools | 同一份 WXSS 在 iOS(WKWebView) / Android(XWeb) / 工具(Chromium) 上… | official-quoted | 2026-08-10 | [view/MP-VIEW-0002.md](view/MP-VIEW-0002.md) |
| `MP-VIEW-0003` | wx/my | AXML 用 a:if / a:for，事件绑定是 onTap / catchTap（微信 bind:tap / c… | official+verified | 2026-08-11 | [view/MP-VIEW-0003.md](view/MP-VIEW-0003.md) |
| `MP-VIEW-0004` | wx/my | ACSS 不支持属性选择器、本地图片只能绝对路径、行内 style 不支持 !important；rpx 换算与微信… | official+verified | 2026-08-11 | [view/MP-VIEW-0004.md](view/MP-VIEW-0004.md) |
| `MP-XPLAT-0001` | ios/android/devtools | 微信逻辑层各端引擎不同——iOS 是 JSCore 且无 JIT（CPU 密集逻辑明显更慢），Android 是 V… | official-quoted | 2026-08-10 | [xplat/MP-XPLAT-0001.md](xplat/MP-XPLAT-0001.md) |
| `MP-XPLAT-0002` | wx/my | 支付宝并非「无法控制分享」——官方提供 my.hideShareMenu / my.showShareMenu / … | official-quoted | 2026-12-10 | [xplat/MP-XPLAT-0002.md](xplat/MP-XPLAT-0002.md) |
| `MP-XPLAT-0003` | wx/my | 支付宝全局对象是 my 而非 wx；多数 API 只差前缀，但支付完全不同（wx.requestPayment vs… | official+verified | 2026-08-11 | [xplat/MP-XPLAT-0003.md](xplat/MP-XPLAT-0003.md) |
| `MP-XPLAT-0004` | tt | 抖音运行时没有 globalThis / window，读 globalThis.tt 会抛 TypeError；跨… | official+verified | 2026-08-11 | [xplat/MP-XPLAT-0004.md](xplat/MP-XPLAT-0004.md) |
| `MP-XPLAT-0005` | wx/my/tt | 三端路由 API 与 Page 生命周期命名一致（只差全局对象前缀）；抖音额外有两个专有钩子 onUploadDou… | official+verified | 2026-12-10 | [xplat/MP-XPLAT-0005.md](xplat/MP-XPLAT-0005.md) |
| `MP-XPLAT-0006` | wx/my/tt | 抖音没有视图层脚本语言（无 WXS/SJS 对等物）；微信 WXS 是 CommonJS + ES5 子集，支付宝 … | official+verified | 2026-08-11 | [xplat/MP-XPLAT-0006.md](xplat/MP-XPLAT-0006.md) |
