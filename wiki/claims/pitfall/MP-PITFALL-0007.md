---
id: MP-PITFALL-0007
kind: pitfall
claim: input/textarea 的 value 是「初始内容」而非双向绑定——输入过程中回写 value 会中断输入/重置光标；要双向请用 model:value
platforms: [wx]
confidence: official-quoted
verified_at: 2026-12-10
env: 微信官方 input 组件文档（2026-12-10 抓取）；光标跳动为 2026-07 实测
repro: manual: 输入框每次 bindinput 都 setData 回写 value，观察中文输入法下光标跳到末尾；改成 model:value 后对比
expires_when: 微信为 input 默认提供双向绑定，或 value 语义改为受控
sources:
  - https://developers.weixin.qq.com/miniprogram/dev/component/input.html
---

## 结论

官方对 `value` 的说明是「输入框的**初始内容**」，不是受控值：

- 每次 setData 回写 `value` 都相当于重置输入框 → 光标跳到末尾、中文拼音被打断。
- 需要双向绑定用 `model:value`（简易双向绑定），而不是手动回写。
- `bindinput` 的 `event.detail` 带 `cursor`，可用于精确恢复光标，但那是补救不是正解。

🟡 同族的实测结论：`textarea` 为原生组件，浮层会被穿透；键盘遮挡用 `cursor-spacing` / `adjust-position` 处理。

## 反例 / 症状

"实时过滤非法字符"的输入框：每次回写 → 光标乱跳、输入断字，用户以为卡了。

## 迁移影响

- 输入期间不回写 `value`，校验放到 `bindblur` / `bindconfirm`。
- 需要格式化就在 `bindinput` 里返回替换字符串（处理函数可 return），不要 setData 回写。
