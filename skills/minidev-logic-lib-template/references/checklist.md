# 现有项目对照检查清单

拿这张表逐项对照一个现有小程序库项目，标出"缺了/错了"并按指引修复。前 6 节对应模板的 6 个配方文件，第 7 节是端到端验证。

## 1. 构建（对照 [build.md](build.md)）

- [ ] 用 tsdown（非 tsup/microbundle/tsc-only）。若仍用 tsup，按 build.md「从 tsup 迁移」升级。
- [ ] 双格式产物：`dist/cjs` + `dist/esm`（不是 `dist/` + `dist/esm/`，也不是单目录 `.cjs`/`.mjs`）。
- [ ] 每个 pass 显式 `target: 'es2015'`（或按小程序引擎实际能力）。**常见错**：漏设，被 `engines.node` 静默接管降级目标。
- [ ] `platform: 'neutral'`（不引入 Node 专属全局）。
- [ ] `outExtensions` 把两格式都产出 `.js`。
- [ ] `dist/cjs/package.json` = `{"type":"commonjs"}`、`dist/esm/package.json` = `{"type":"module"}`。**常见错**：缺这层标记，CJS `.js` 被 Node 当 ESM 加载崩溃。
- [ ] 运行时 `dependencies` 已内联进产物（默认 bundle）。**常见错**：依赖未内联，小程序「构建 npm」解析不到库的依赖、运行时 `require` 不到。
- [ ] `peerDependencies` 保持 external（默认如此，别手动改）。
- [ ] sourcemap 开启。

## 2. package.json 字段（对照 [package-fields.md](package-fields.md)）

- [ ] `main` → `./dist/cjs/index.js`。
- [ ] `module` → `./dist/esm/index.js`。
- [ ] `exports` 双条件 import/require，指向各自格式。**常见错**：仍指向旧的 `dist/`（CJS 落在 `dist/index.js`）。
- [ ] `miniprogram: "dist/cjs/index.js"`（完整文件路径）。**常见错**：写成目录 `"dist/cjs"`（只有微信认；支付宝 / 抖音构建静默通过、`require` 时才报错）；缺该字段（微信开发者工具「构建 npm」找不到落点）；或指向了 ESM 入口。
- [ ] `files: ["dist", "README.md"]`。
- [ ] `scripts.build` = `rimraf dist && tsdown`（先清后建）。
- [ ] `prepublishOnly` 钩子存在。
- [ ] `keywords` 含 `miniprogram` / `小程序`（合并，不覆盖）。
- [ ] `publishConfig.access` 按需设（scoped 包要 `"public"`）。
- [ ] （TS 库）`exports` 每分支 `types` 排第一，指向各自 `.d.ts`——见 `npm-publish-config`。

## 3. 测试（对照 [test.md](test.md)）

- [ ] jest 用 esbuild transform（`jest.config.js` + `jest.transform.js`），不是 `babel-jest`。
- [ ] transform `format: 'cjs'`、`target: 'node16'`。
- [ ] 若库在模块加载时捕获全局 `App`/`Page`/`Component`：测试用 `jest.resetModules()` + 全局 stub 模式，`afterEach` 清理。
- [ ] `npm test` 通过。

## 4. 代码风格（对照 [lint.md](lint.md)）

- [ ] `.eslintrc.cjs`（`eslint:recommended`，`sourceType: module`）存在。
- [ ] `.prettierrc.json` 存在（风格值按团队约定）。
- [ ] 不往 `package.json` 接 lint/format script（dotfile 仅编辑器用）。

## 5. 样例与联调（对照 [sample.md](sample.md)）

- [ ] 至少一个 `sample-*` 工程，`package.json` 用 `"{{name}}": "file:.."` 依赖本库。
- [ ] 根 `project.config.json`：`miniprogramRoot` 指向 sample 目录。
- [ ] `packNpmManually: true` + `packNpmRelationList` 指向 sample 的 `package.json` 与 `miniprogramNpmDistDir`。
- [ ] sample 的 `project.config.json` `appid` 留占位符 `your-appid`；真实 appid 放 gitignore 的 `project.private.config.json`（不进版本库）。
- [ ] sample 不进 npm 包（`files: ["dist","README.md"]` 白名单已排除）。

## 6. 文档与元信息（对照 [docs-and-meta.md](docs-and-meta.md)）

- [ ] README 含：npm 支持开局、双格式导入写法、API、平台差异、构建、样例。
- [ ] LICENSE 存在（MIT 或按需）。
- [ ] `.gitignore` 排除 `node_modules`/`dist`/`miniprogram_npm`/`project.private.config.json`。
- [ ] 无 `.npmignore`——`files: ["dist","README.md"]` 白名单已确保只发 `dist`+`README.md`（npm 另自动包含 `package.json`/`LICENSE`/`CHANGELOG`）；sample/src/tests/配置/lockfile/dotfile 均不进包。
- [ ] `package-lock.json` 进 git，不进 npm 包（npm 默认不发布 lockfile）。
- [ ] （可选）`CLAUDE.md` 存在并描述了库职责与命令。

## 7. 端到端验证

构建产物的双格式冒烟 + CJS 纯度 + 语法版本检查见 [build.md「验证」](build.md#验证)。在此基础上补：

```bash
# 测试
npm test

# 小程序联调（手动，在微信开发者工具里）
cd sample-wechat && npm install && cd ..
# 工具 → 构建 npm → 预览 sample
```

## 常见历史偏差速查

| 现象 | 可能原因 | 修复 |
|---|---|---|
| 小程序构建 npm 报"找不到依赖" | 运行时依赖未内联 | 确认 tsdown 默认 bundle，别把 deps 写进 `external` |
| Node 加载 CJS 报 `ESM` 语法错 | `dist/cjs` 缺 `package.json` type 标记 | `onSuccess` 写 `{"type":"commonjs"}` |
| 产物含 `?.`/`??` 但小程序引擎不认 | `target` 漏设被 `engines.node` 接管 | 每 pass 显式 `target: 'es2015'` |
| 微信开发者工具构建 npm 取到 ESM | `miniprogram` 指向 esm 或缺失 | `miniprogram: "dist/cjs/index.js"` |
| 旧 `dist/`+`dist/esm/` 布局 | 历史遗留（@mini-dev/hook 现状） | 迁到 `dist/cjs`+`dist/esm`，改 `main`/`exports`/`miniprogram` 路径 |
| 发布包里混进 sample/tests | `files` 白名单不全或缺 | 补 `files: ["dist","README.md"]` |
