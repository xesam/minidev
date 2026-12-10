// detail/index.ts —— 详情页
// 演示：① 动态分享载荷——onShareAppMessage 返回 params = { id }，id 来自 onLoad（真实页面状态），
//          不再放 data 的 $_share* 约定字段；
//       ② 被分享打开后经首页 autoDispatch 用 router.navigateTo({name:'detail', params:{id}})
//          跳转，本页 onLoad 收到 query.id 并展示。
import { _Component as Component } from '../../share.config';

Component({
  data: {
    $_name: 'detail',                            // 约定：本页分享 name（唯一 data 分享约定字段）
    id: 0,                                       // 真实页面状态：当前展示的 id
    receivedQuery: {} as Record<string, string>
  },
  methods: {
    onLoad(options: Record<string, string>) {
      this.setData({
        id: Number(options && options.id) || 0,
        receivedQuery: options || {}
      });
    },
    onShareAppMessage() {
      // 分享内容是运行时行为：title 与 params 都从这里返回，经 hook 的 afterReturn(result) 接收。
      return { title: 'mini-dev 组合演示 · 详情页', params: { id: this.data.id } };
    },
    onTapBack() {
      wx.navigateBack();
    }
  }
})
