// app.ts
// 导入 share.config 即完成全局分享兜底注入（_Page / _Component .use 副作用）。
import './share.config';
import { appRouter } from './app.router';

App({
  globalData: {},
  $router: appRouter,
  onLaunch() {
    // 展示本地存储能力
    const logs = wx.getStorageSync('logs') || []
    logs.unshift(Date.now())
    wx.setStorageSync('logs', logs)

    // 登录
    wx.login({
      success: res => {
        console.log(res.code)
        // 发送 res.code 到后台换取 openId, sessionKey, unionId
      },
    })
  },
})
