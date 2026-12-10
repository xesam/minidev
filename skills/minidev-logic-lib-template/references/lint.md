# 代码风格：eslint + prettier（仅编辑器集成）

不往 `package.json` 里接 lint/format script——保持 `scripts` 精简，dotfile 只为编辑器实时提示用。直接命令行跑时手动 `npx eslint .` / `npx prettier --check .`。这套配置直接来自 `@mini-dev/hook`。

## .eslintrc.cjs

```js
module.exports = {
    root: true,
    extends: ['eslint:recommended'],
    parserOptions: {
        ecmaVersion: 'latest',
        sourceType: 'module'
    }
};
```

## .prettierrc.json

```json
{
    "$schema": "https://json.schemastore.org/prettierrc",
    "semi": true,
    "tabWidth": 4,
    "singleQuote": true,
    "printWidth": 180,
    "trailingComma": "none"
}
```

`printWidth: 180` + `trailingComma: 'none'` 是 `@mini-dev/hook` 的既定风格（宽屏单行、不留尾逗号）。若新项目想用更主流的 `printWidth: 100` + `trailingComma: 'es5'`，自行调整即可——这是风格选择，不影响产物。

## devDependencies

`eslint`、`pretttier` 各自装 dev 即可：

```bash
npm install -D eslint prettier
```
