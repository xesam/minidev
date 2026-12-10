// app.router.ts
// 路由注册仍是 @mini-dev/router 的既有职责，默认配置不替代。
// 这里集中维护 name -> path 映射；share.config 的 $_name 必须与这里的 name 同名空间。
import { Router } from '@mini-dev/router';

// basePath '/pages/' + 各 route 的 path 拼出绝对路径，如 /pages/detail/index。
export const appRouter = new Router({
    name: 'AppRouter',
    basePath: '/pages/',
    routes: [
        { name: 'home', path: 'index/index' },   // 首页自身（分享防自跳目标）
        { name: 'logs', path: 'logs/logs' },
        { name: 'detail', path: 'detail/index' }
    ]
});

export default appRouter;
