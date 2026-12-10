// MP-PITFALL-0001 的 A 页：navigateBack 回来后只应触发 onShow
Page({
  onLoad() {
    getApp().globalData.logs.push('A:onLoad')
  },
  onShow() {
    getApp().globalData.logs.push('A:onShow')
  },
  goDetail() {
    wx.navigateTo({ url: '/pages/detail/detail' })
  }
})
