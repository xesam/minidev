# 代码风格：eslint + prettier + husky + commitlint

组件库无单测，lint 是唯一能命令行跑的代码质量把关。**必须真启用**——别像 `@mini-dev/chat-views` 那样 `extends` 注释掉、`rules: {}` 假启用。提炼自 `@mini-dev/modal`。

## .eslintrc.cjs（模板）

```js
module.exports = {
    root: true,
    extends: ['eslint:recommended'],
    env: {
        es2022: true,
        browser: true,
        node: true
    },
    globals: {
        // 小程序平台全局，声明后 eslint 不报 no-undef
        wx: true,
        App: true,
        Page: true,
        Component: true,
        Behavior: true,
        getCurrentPages: true,
        getApp: true,
        requirePlugin: true,
        requireMiniProgram: true
    },
    parserOptions: {
        ecmaVersion: 'latest',
        sourceType: 'commonjs' // 组件源码是 CJS（require/module.exports）
    },
    rules: {
        'no-unused-vars': ['warn', { args: 'none' }],
        'no-empty': 'off'
    },
    ignorePatterns: ['node_modules', 'miniprogram_npm', 'sample-*/node_modules', 'sample-*/miniprogram_npm']
};
```

要点：

- **`extends: ['eslint:recommended']`** 真启用。假启用（`extends` 注释掉 + `rules: {}`）会让 `npx eslint .` 永远通过，等于没配。
- **`sourceType: 'commonjs'`** —— 组件源码是 CJS。这是与 lib-template（ESM）的关键差异。
- **`globals` 声明小程序全局** —— 否则 `no-undef` 误报 `wx`/`Component` 等。
- **`ignorePatterns`** —— 排除 sample 的 `node_modules`/`miniprogram_npm`（构建产物）。

## .prettierrc.json（模板）

```json
{
    "$schema": "https://json.schemastore.org/prettierrc",
    "tabWidth": 4,
    "singleQuote": true,
    "semi": true,
    "printWidth": 120,
    "trailingComma": "none"
}
```

`@mini-dev/modal` 用 `printWidth: 120`、`semi: true`。（`@mini-dev/chat-views` 用 `semi: false`——团队偏好差异，以 `minidev-ui-modal` 为准。）

## .prettierignore（模板）

```
node_modules
sample-*/node_modules
sample-*/miniprogram_npm
miniprogram_npm
*.lock
*.wxml
```

**`*.wxml`** 必须忽略——prettier 不格式化 wxml，否则报错。`*.lock` 忽略 lockfile。

## husky + lint-staged + commitlint

`@mini-dev/modal` 的工具链：husky 装两个钩子，`pre-commit` 跑 lint-staged（prettier + eslint --fix 暂存区文件），`commit-msg` 跑 commitlint 强制约定式提交。

### `commitlint.config.cjs`

```js
module.exports = {
    extends: ['@commitlint/config-conventional']
};
```

提交信息格式 `type(scope): subject`，如 `feat(modal): ...`、`fix(modal): ...`、`docs(readme): ...`、`chore(tooling): ...`。

### `.husky/pre-commit`

```
npx lint-staged
```

### `.husky/commit-msg`

```
npx commitlint --edit "$1"
```

### `package.json` 里的 `lint-staged`

```json
"lint-staged": {
    "*.{js,json,wxss,md}": "prettier --write",
    "*.js": "eslint --fix"
}
```

### 安装

`package.json` 的 `scripts.prepare: "husky"` 在 `npm install` 后自动装钩子。新克隆仓库后首次 `npm install` 即生效。

## 跑 lint

```bash
npm run lint          # eslint libs
npm run format:check  # prettier --check .
npm run typecheck     # tsc --noEmit（校验 .d.ts）
```

`prepublishOnly` 不需要——changeset `release` 流程会跑 lint-staged 兜底。
