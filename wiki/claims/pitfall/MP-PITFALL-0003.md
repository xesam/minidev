---
id: MP-PITFALL-0003
kind: pitfall
claim: 5 个限频接口单用户 4 次/秒且日调用 ≤ 当日 PV 的 2 倍；wx.request 收到 4xx/5xx 也进 success；切后台 5 秒未完成请求会 fail interrupted；referer 固定不可改
platforms: [wx]
confidence: official-quoted
verified_at: 2026-07-17
env: 迁自旧笔记 08/03，未重新实测
repro: manual: 1 秒内连调 5 次 wx.login 看是否被限；请求一个返回 500 的接口看进 success 还是 fail；切后台发起长请求观察 interrupted
expires_when: 官方限频清单/数值变化，或 request 回调语义改变
sources:
  - https://developers.weixin.qq.com/miniprogram/dev/api/network/request/wx.request.html
---

## 结论

- 限频接口（官方明确 5 个）：`wx.login` / `wx.checkSession` / `wx.getSetting` / `wx.getUserInfo` / `wx.getUserProfile`；单用户 ≤ **4 次/秒**，日调用 ≤ 当日 PV 的 **2 倍**。
- `wx.request`：**只要拿到 HTTP 响应就进 `success`**（含 4xx/5xx），`fail` 只覆盖网络层失败。
- 切后台后 5 秒内未完成的请求 → `fail interrupted`。
- `referer` 固定为 `https://servicewechat.com/{appid}/{version}/page-frame.html`，不可自定义。

## 反例 / 症状

- 把 401/500 当网络错误在 `fail` 里处理：永远不触发，错误被吞。
- 服务端校验自定义 referer：小程序侧请求全被拒。
- 启动时并发多次 `wx.login`：被限频降级，登录偶发失败。

## 迁移影响

- 统一封装 request：在 `success` 里按 `statusCode` 判业务成败。
- 登录只调一次并缓存，失败靠 token 续期而不是反复 login。
