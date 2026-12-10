# package.json 字段

提炼自 `@mini-dev/modal`。组件库无构建，直发源码，`package.json` 围绕"源码即产物 + changeset 发布工具链"。

## 模板

```json
{
    "name": "@mini-dev/xxx",
    "version": "0.0.1",
    "description": "{{一句话描述组件}}",
    "miniprogram": "libs",
    "main": "libs/index.js",
    "types": "libs/index.d.ts",
    "files": ["libs"],
    "scripts": {
        "lint": "eslint libs",
        "format": "prettier --write .",
        "format:check": "prettier --check .",
        "typecheck": "tsc --noEmit",
        "changeset": "changeset",
        "version": "changeset version",
        "release": "changeset publish",
        "prepare": "husky"
    },
    "lint-staged": {
        "*.{js,json,wxss,md}": "prettier --write",
        "*.js": "eslint --fix"
    },
    "repository": {
        "type": "git",
        "url": "git+https://github.com/{{owner}}/{{repo}}.git"
    },
    "bugs": { "url": "https://github.com/{{owner}}/{{repo}}" },
    "homepage": "https://github.com/{{owner}}/{{repo}}",
    "keywords": ["miniapp", "miniprogram", "wechat", "component", "{{领域词}}"],
    "author": "{{author}}",
    "license": "MIT",
    "devDependencies": {
        "@changesets/cli": "^2.27.11",
        "@commitlint/cli": "^19.6.0",
        "@commitlint/config-conventional": "^19.6.0",
        "eslint": "^8.57.1",
        "husky": "^9.1.7",
        "lint-staged": "^15.2.10",
        "miniprogram-api-typings": "^2.8.3-1",
        "prettier": "^3.3.3",
        "typescript": "^5.6.3"
    }
}
```

## 字段说明

- **`miniprogram: "libs"`** —— 微信「构建 npm」从这里取组件源码。指向源码目录，不是 `dist`。
- **`main: "libs/index.js"`** —— JS 入口。组件被 `usingComponents` 加载时不走 `main`（走 `miniprogram`），但 JS 消费者 `require('@mini-dev/xxx')` 用它（拿到 `_Component` 基座）。
- **`types: "libs/index.d.ts"`** —— 类型入口，配 `miniprogram-api-typings`。
- **`files: ["libs"]`** —— 发布白名单，**只发 `libs/`**。无需 `.npmignore`（白名单已排除 sample/配置）。npm 会自动附带 `package.json`/`README`/`LICENSE`/`CHANGELOG`。
- **`scripts`** —— `lint`/`format`/`format:check`/`typecheck`/`changeset`/`version`/`release`/`prepare`。`prepare: "husky"` 装 husky 钩子。
- **`lint-staged`** —— pre-commit 时 prettier + eslint --fix。
- **无 `publishConfig`** —— scoped 包的 `access: public` 写在 `.changeset/config.json`（changeset 发布时读它），不写 `package.json`。

## 不要出现的字段

组件库**不需要**这些逻辑库字段（出现即说明混淆了模板）：

- `module` / `exports` / `sideEffects` / `engines` —— 无双格式入口。
- `build`/`dev`/`test` 等 tsdown/jest 脚本 —— 无构建无单测。
- `publishConfig.access` —— 在 changeset 配置里。

## 与 lib-template 差异

| 字段 | lib-template | 本 skill |
|---|---|---|
| `main` | `./dist/cjs/index.js` | `libs/index.js` |
| `types` | `./dist/cjs/index.d.ts` | `libs/index.d.ts` |
| `miniprogram` | `dist/cjs` | `libs` |
| `files` | `["dist"]` | `["libs"]` |
| `scripts.build` | `rimraf dist && tsdown` | 无 |
| `scripts.test` | `jest` | 无（靠 sample） |
| `scripts.changeset/release` | 无 | 有 |
| `publishConfig.access` | `public`（在 package.json） | 无（在 .changeset/config.json） |
