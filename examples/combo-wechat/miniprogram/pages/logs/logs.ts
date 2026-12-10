// logs.ts —— 日志页（演示一个被分享后可经首页分发的普通页面）
import { _Component as Component } from '../../share.config';
import { formatTime } from '../../utils/util';

Component({
  data: {
    $_name: 'logs',                              // 约定：本页分享 name（与 router 注册一致）
    logs: [] as Array<{ timeStamp: number; date: string }>,
    receivedQuery: {} as Record<string, string>
  },
  methods: {
    onLoad(options: Record<string, string>) {
      const raw = wx.getStorageSync('logs') || [];
      this.setData({
        logs: raw.map((timeStamp: number) => ({ timeStamp, date: formatTime(new Date(timeStamp)) })),
        receivedQuery: options || {}
      });
    },
    onShareAppMessage() {
      // 日志页分享不带 params：接收方落首页后按 to=logs 分发回本页。
      return { title: 'mini-dev 组合演示 · 日志页' };
    }
  }
})
