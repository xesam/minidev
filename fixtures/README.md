# fixtures · 复测夹具

只给「读文档、读代码判不出来、必须跑一下」的 claim 建夹具。每个平台一个**最小壳**（单页、无业务、无依赖），用例挂在 `cases/<claim-id>`，页面加载时执行并打印：

```
[CLAIM] <id> PASS|FAIL {detail}
```

## 当前夹具

| 平台 | 工程 | 覆盖 claim | 驱动方式 |
|---|---|---|---|
| 抖音 | `fixtures/tt` | `MP-XPLAT-0004` | 页内断言，console 输出 `[CLAIM]` |
| 微信 | `fixtures/wx` | `MP-PITFALL-0001` | 外部驱动：`automation_navigate` 走 A→B→返回，`automation_evaluate` 读日志 |

`MP-OPS-0001`、`MP-COMP-0001` 走 `repro: manual: ...`——它们依赖真实 appid、后台版本列表或「构建 npm」流程，不在壳里跑。

**支付宝（my）夹具延后**（2026-12-10 决定）：支付宝没有可脚本化的官方 CLI，建壳也无法自动执行，当前只保留 `manual:` 复测。恢复条件：① 支付宝提供 CLI/自动化入口；或 ② 出现必须在 my 端自动回归的高价值 claim。

## 怎么跑

一条命令（需要对应 IDE 在线且已登录）：

```bash
bash tools/run-fixture.sh MP-XPLAT-0004   # 抖音
bash tools/run-fixture.sh MP-PITFALL-0001    # 微信
```

- **抖音**：打开 `fixtures/tt` → 取窗口 ID → 重新编译 → 拉 console → 匹配 `[CLAIM] <id>`。
- **微信**：打开 `fixtures/wx` → 重置日志 → 编译并打开 `pages/index/index` → `automation_navigate` 执行用例步骤 → `automation_evaluate` 读 `getApp().globalData.logs` → 与 `cases/<id>.json` 的 `expected_logs` 比对。

## 微信壳的 appid

微信**没有**可用的固定占位符：`touristappid`、空字符串、缺省 appid 都会被开发者工具判为 `APPID_ERROR`（官方 测试号 文档与 wechatide 错误指南均如此）。所以夹具必须拿一个真实有权限的 appid，最省事的来源是**测试号**：

- 申请：<https://mp.weixin.qq.com/wxamp/sandbox?doc=1> —— 微信扫码即得一个小程序测试号（含 appid），不占生产账号，也不影响线上。
- 使用（二选一）：
  ```bash
  # A. 环境变量：脚本自动写 private 配置
  WX_APPID=wx1234567890abcdef bash tools/run-fixture.sh MP-PITFALL-0001
  # B. 手写 gitignore 的 project.private.config.json
  ```
- `fixtures/wx/project.config.json` 里保持占位 `your-appid`；真实 appid 只写进 **gitignore 的** `project.private.config.json`（即 claim `MP-OPS-0002` 描述的机制）。

缺 private 配置时脚本会直接提示申请地址，不会静默失败。

PASS 后把 claim 的 `verified_at` 改成今天；FAIL 则按 `expires_when` 改写或下线该结论。微信 / 支付宝的 CLI 入口尚未接，`run-fixture.sh` 会明确报「暂未接自动执行」。

## 加新夹具的门槛

- 只有「必须跑」的 claim 才加；页面级差异用 `repro: manual: ...`。
- 一个平台一个壳，用例放 `cases/`，并在 `cases/index.js` 注册。
- 壳里不放业务代码、不装依赖、不提交 `node_modules`。
- 夹具与 claim 是双向绑定：`repro: fixtures/...` 指向的路径必须存在，否则 `tools/verify.sh` 报错。
