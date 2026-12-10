---
id: MP-XPLAT-0002
kind: correction
claim: 支付宝并非「无法控制分享」——官方提供 my.hideShareMenu / my.showShareMenu / my.showSharePanel；旧结论「支付宝无 hideShareMenu、页面分享关不掉」已过时
platforms: [wx, my]
confidence: official-quoted
verified_at: 2026-12-10
env: 支付宝官方 API 概览（2026-12-10 抓取，1807 行文本中出现 my.hideShareMenu / my.showShareMenu / my.showSharePanel）
repro: manual: 打开 opendocs.alipay.com/mini/api 搜 hideShareMenu；支付宝开发者工具里调 my.hideShareMenu() 观察右上角分享按钮变化
expires_when: 支付宝移除这些 API，或文档改回「页面分享不可控」
sources:
  - https://opendocs.alipay.com/mini/api
---

## 结论

官方 API 概览里明确列出三个分享控制 API（原文描述）：

| API | 官方描述 |
|---|---|
| `my.hideShareMenu` | 隐藏当前页面分享按钮 |
| `my.showShareMenu` | 显示当前页面的分享按钮，被 `my.hideShareMenu` 置灰的分享按钮变为可点击状态 |
| `my.showSharePanel` | 唤起支付宝分享面板 |

结论修正要点：

1. **支付宝有 hideShareMenu**，与微信同名同义（隐藏当前页分享按钮）；
2. 旧结论（2026-08 实测版）说「支付宝无对应 API、页面默认可分享且关不掉」，按当前文档**已不成立**；
3. `showShareMenu` 的措辞（"被 hideShareMenu 置灰的分享按钮"）说明 hide 的形态可能是**置灰/隐藏**而非删除入口——具体表现仍需在 IDE 里实测，文档没写死。

## 反例 / 症状

按旧结论写跨端代码：给支付宝端加"分享不可关闭"的兜底逻辑、或干脆不做分享开关——用户仍能从置灰按钮之外的入口分享，产品预期落空。

## 迁移影响

- 跨端分享开关现在可以统一走 `hideShareMenu/showShareMenu`（微信、支付宝同名），不需要平台分叉；
- "禁止分享"的强语义（彻底不可分享）文档未承诺，仍要按"隐藏入口"来设计；
- 该条是 `kind: correction` 的典型：**旧结论不是被静默改掉，而是带着"错在哪"保留**。
