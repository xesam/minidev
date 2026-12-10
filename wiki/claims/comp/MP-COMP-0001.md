---
id: MP-COMP-0001
kind: constraint
claim: 库的 miniprogram 字段必须写完整文件路径；支付宝/抖音只认文件形式，目录形式会「构建成功 + 产物存在 + require 才炸」
platforms: [my, tt, wx]
confidence: field-verified
verified_at: 2026-09-16
env: 微信开发者工具 36.6.0、抖音开发者工具 4.5.6、支付宝开发者工具 3.10.10（macOS），各自默认「构建 npm」流程
repro: manual: 装一个 dist/cjs 布局的库，把 miniprogram 分别设为 "dist/cjs" 与 "dist/cjs/index.js"，三端各构建 npm 后 require 冒烟
expires_when: 抖音/支付宝能构建出可用产物（目录形式可 require），或微信取消文件形式回退路径
sources:
  - 微信侧另有开发者工具 / miniprogram-ci 内置 packnpm.js 的 checkIsMiniprogramPack 逻辑佐证（只认目录）
---

## 结论

| `miniprogram` 值 | 微信 | 支付宝 | 抖音 |
|---|---|---|---|
| `"dist/cjs"`（目录） | ✅ 整目录原样拷到 `miniprogram_npm/` | ❌ 不可用 | ❌ 不可用 |
| `"dist/cjs/index.js"`（完整文件路径） | ✅ 等价于不写该字段，从 `main` 走通用打包 | ✅ | ✅ |

**唯一跨端安全写法是完整文件路径**（与 `main` 指向同一份 CJS 入口）。微信是三端里唯一接受目录形式的。

## 反例 / 症状

抖音侧目录形式的失败形态最隐蔽：

- 构建 npm **不报错**（没有"字段不识别"之类的提示）；
- `miniprogram_npm/` 下**确实生成了产物**；
- 直到 `require` 该包时才炸。

所以"构建成功"不能当作"配置正确"的证据；只测微信（两种都行）永远发现不了。

## 迁移影响

- 跨端库统一写 `"miniprogram": "dist/cjs/index.js"`，并保证文件真实存在：

```bash
node -e "const p=require('./package.json'); console.log(require('fs').statSync(p.miniprogram).isFile())"
```

- 不要照抄微信生态组件库惯例（`"miniprogram": "lib"`）：那些库只面向微信。
- 组件库（走 `usingComponents` 按路径引用）不适用本条，支付宝/抖音侧需单独实测。
