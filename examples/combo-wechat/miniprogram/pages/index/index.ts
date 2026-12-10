// index.ts —— 首页（落地页）
// 职责：① 自身可分享（$_name: 'home'，分享链接不携带 to，落地后停留首页）；
//       ② 被分享链接打开时，按 query.to 自动分发到目标页（首页自动分发）；
//       ③ 提供入口按钮，演示正常 name 路由跳转。
import { _Component as Component, autoDispatch } from '../../share.config';
import { appRouter } from '../../app.router';

Component({
  data: {
    $_name: 'home',                              // 约定：本页分享 name（唯一 data 分享约定字段）
    motto: '@mini-dev/hook + unipath + router 组合演示',
    receivedQuery: {} as Record<string, string>  // onLoad 实际收到的参数（展示用）
  },
  methods: {
    onLoad(options: Record<string, string>) {
      this.setData({ receivedQuery: options || {} });
      // 首页自动分发：type=share 且携带 to 时 navigateTo 到目标页。
      autoDispatch(options, appRouter);
    },
    onShareAppMessage() {
      // 首页分享不带 params：$_name='home' 经 unipath 编码出 to=home，落地后命中防自跳停留首页。
      return { title: 'mini-dev 组合演示 · 首页' };
    },
    onTapLogs() {
      appRouter.navigateTo({ name: 'logs' });
    },
    onTapDetail() {
      // 演示带 params 的 name 跳转（与 detail 页被分享后收到的参数一致）
      appRouter.navigateTo({ name: 'detail', params: { id: 123 } });
    }
  }
})
