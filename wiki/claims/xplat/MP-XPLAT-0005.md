---
id: MP-XPLAT-0005
kind: difference
claim: 三端路由 API 与 Page 生命周期命名一致（只差全局对象前缀）；抖音额外有两个专有钩子 onUploadDouyinVideo / onLiveMount；启动参数 API 微信与抖音都同时有 getLaunchOptionsSync 与 getEnterOptionsSync
platforms: [wx, my, tt]
confidence: official+verified
verified_at: 2026-12-10
env: 支付宝开发者工具 3.x、微信工具 Stable；抖音开放平台 Page 参考页（2026-12-10 抓取）
repro: manual: 三端各建一个 Page，打印生命周期时序；抖音侧查 Page 参考页钩子清单是否含两个专有钩子
expires_when: 任一端改名路由/生命周期，或抖音下线专有钩子
sources:
  - https://developer.open-douyin.com/docs/resource/zh-CN/mini-app/develop/framework/page
  - https://developers.weixin.qq.com/miniprogram/dev/framework/app-service/route.html
---

## 结论

| 项 | 微信 | 支付宝 | 抖音 |
|---|---|---|---|
| 路由 API | navigateTo / redirectTo / switchTab / navigateBack / reLaunch | 同名 | 同名 |
| Page 生命周期 | onLoad / onShow / onReady / onHide / onUnload | 同名 | 同名 |
| 专有生命周期 | — | — | `onUploadDouyinVideo`（发布抖音视频）、`onLiveMount`（直播挂载锚点） |
| 启动参数 | `getLaunchOptionsSync` + `getEnterOptionsSync` | — | 两者都有 |

## 反例 / 症状

- 把 `tt.getEnterOptionsSync` 当成抖音特有 API（实际微信同样有）——这是被证伪过的旧结论，见附录 B。
- 在跨端 Page 基类里声明抖音专有钩子，其它端出现"声明了但永不触发"。

## 迁移影响

- 路由/生命周期可以共用一套抽象；抖音专有钩子只在 tt 子路径里声明。
- 启动参数统一用 `getLaunchOptionsSync`（冷启动），需要"本次进入"语义时再用 `getEnterOptionsSync`。

🔗 相关：[[MP-XPLAT-0004]]
