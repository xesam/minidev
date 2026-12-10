// MP-PITFALL-0001 的 B 页：返回时走 navigateBack
Page({
  onLoad() {
    getApp().globalData.logs.push('B:onLoad')
  },
  onShow() {
    getApp().globalData.logs.push('B:onShow')
  },
  back() {
    wx.navigateBack()
  }
})
