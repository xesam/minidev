# package.json 字段

## 模板（JS 库，单入口）

```jsonc
{
    "name": "{{name}}",
    "version": "0.1.0",
    "description": "{{description}}",
    "publishConfig": {
        "access": "public"
    },
    "main": "./dist/cjs/index.js",
    "module": "./dist/esm/index.js",
    "exports": {
        ".": {
            "import": "./dist/esm/index.js",
            "require": "./dist/cjs/index.js"
        }
    },
    "miniprogram": "dist/cjs/index.js",
    "directories": {
        "src": "src",
        "test": "tests"
    },
    "files": [
        "dist",
        "README.md"
    ],
    "scripts": {
        "build": "rimraf dist && tsdown",
        "dev": "tsdown --watch",
        "clean": "rimraf dist",
        "prepublishOnly": "npm run build",
        "test": "jest"
    },
    "repository": {
        "type": "git",
        "url": "git+https://github.com/{{owner}}/{{repo}}.git"
    },
    "bugs": {
        "url": "https://github.com/{{owner}}/{{repo}}/issues"
    },
    "homepage": "https://github.com/{{owner}}/{{repo}}",
    "dependencies": {
        // 运行时依赖：会被 tsdown 内联进产物，消费者无需自行安装
    },
    "peerDependencies": {
        // 由宿主提供的依赖：保持 external，不内联
    },
    "devDependencies": {
        "tsdown": "^x",
        "jest": "29.7.0",
        "esbuild": "^0.x",
        "rimraf": "^x"
    },
    "keywords": [
        "miniprogram",
        "小程序",
        "wechat",
        "{{domain-keyword}}"
    ],
    "author": "{{author}}",
    "license": "MIT"
}
```

## 字段说明

- **`main` / `module`** —— 兼容非 `exports`-aware 的老解析器；分别指向 CJS / ESM。
- **`exports`** —— 双格式条件导出。本模板是 JS 库无 `.d.ts`；若加类型声明，按 [`npm-publish-config`](../../npm-publish-config/SKILL.md) 给每个分支补 `types`（排第一，指向各自格式的 `.d.ts`）。
- **`miniprogram: "dist/cjs/index.js"`** —— 小程序开发者工具（微信 / 支付宝 / 抖音）「构建 npm」的入口，**必须是完整文件路径**（目录形式只有微信认，支付宝 / 抖音构建静默通过、`require` 时才报错）。这是小程序适配的唯一新增字段，指向与 `main` 同一份 CJS 入口；指向 CJS 是因为小程序不支持 ESM。详见 [`minidev-npm-publish-config`](../../minidev-npm-publish-config/SKILL.md)。
- **`files`** —— 发布白名单，只发 `dist` 和 `README.md`。sample 工程、配置、测试、lockfile 都不发；无需 `.npmignore`（见 [docs-and-meta.md](docs-and-meta.md)）。
- **`scripts.build`** —— `rimraf dist && tsdown`，先清后建，避免残留旧布局文件（从 `dist/`+`dist/esm/` 迁到 `dist/cjs`+`dist/esm` 时尤其重要）。
- **`scripts.prepublishOnly`** —— 防止发布陈旧产物。
- **`keywords`** —— 合并 `miniprogram`、`小程序` 等小程序生态关键词，便于检索；不要覆盖现有 keywords。

## 与 @mini-dev/hook 现状的差异

| 字段 | @mini-dev/hook 现状 | 本模板 |
|---|---|---|
| `main` | `dist/index.js` | `./dist/cjs/index.js` |
| `module` | `dist/esm/index.js` | `./dist/esm/index.js` |
| `exports` | import→`dist/esm`、require→`dist` | import→`dist/esm`、require→`dist/cjs` |
| `miniprogram` | 无 | `dist/cjs/index.js` |
| `build` | `tsup` + `build:markers` | `tsdown`（marker 由 `onSuccess` 写） |

audit 现有项目时按上表对照迁移（见 [checklist.md](checklist.md)）。

## 不要做的事

- 不要为小程序单独建第三种产物目录或第三套打包配置——复用 `dist/cjs` 即可。
- 不要把 `peerDependencies` 也内联（默认就不会，别手动改 external）。
- 不要在 `engines.node` 写 tsdown 自身运行所需的高版本却不在意——它会干扰 `target` 推断（见 `npm-publish-config` 坑）。
