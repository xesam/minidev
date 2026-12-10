---
id: MP-PITFALL-0009
kind: pitfall
claim: 小程序模块系统只支持 js 文件，require('x.json') 运行时抛 module 'x.json.js' is not defined；把 json 改成 js 后原 json 仍计入包体积
platforms: [wx]
confidence: field-verified
verified_at: 2026-10-13
env: 迁自旧笔记 08/11（2026-10-13 记录）
repro: manual: 工程里 require 一个 .json 静态词库，看控制台报错；改 js 后对比包体积是否双份
expires_when: 小程序模块系统支持 json，或未引用 json 不再计入体积
sources:
  - https://developers.weixin.qq.com/miniprogram/dev/framework/app-service/module.html
---

## 结论

- 模块系统是 CommonJS 的**子集，只认 `.js`**。`require('./dict.json')` 在运行时报 `module 'dict.json.js' is not defined`（页面整体挂掉）。
- 构建期把 json 生成为 `module.exports = {...}` 的 js 是可行解法；但**原 json 若仍在小程序目录里，会被打包计体积**（例如 627KB 词库双份 ≈1.25MB，占主包 2MB 上限的四成）。
- `ignoreUploadUnusedFiles` 只在真上传时兜底，开发期体积告警照样触发。

## 反例 / 症状

- 从 node/web 迁来直接 `import dict from './dict.json'`：工具可能不报，真机运行炸。
- 开启 `lazyCodeLoading` 后把 json 报错误诊成"按需注入配置问题"。

## 迁移影响

- 静态数据统一转 js 模块，构建产物放构建目录，**别把 json 原件留在小程序根目录**。
- 包体积告警时先查"同名 js + json 双份"。
