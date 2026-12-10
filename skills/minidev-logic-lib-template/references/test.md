# 测试：jest + esbuild transform

源码是标准 ESM（`import/export`），jest 默认不认。用 esbuild 做轻量 transform 转成 CJS，比 `babel-jest` 依赖少、启动快。这套配方直接来自 `@mini-dev/hook`。

## jest.config.js

```js
module.exports = {
    transform: {
        '^.+\\.js$': '<rootDir>/jest.transform.js'
    }
};
```

## jest.transform.js

```js
const { transformSync } = require('esbuild');

module.exports = {
    process(sourceText, sourcePath) {
        const { code, map } = transformSync(sourceText, {
            loader: 'js',
            format: 'cjs',
            target: 'node16',
            sourcefile: sourcePath,
            sourcemap: true
        });
        return { code, map };
    }
};
```

要点：

- `format: 'cjs'` —— jest 跑在 Node，测试文件需被转成 CJS 才能被 `require`。
- `target: 'node16'` —— 测试运行环境是 Node，不需要降到小程序的 `es2015`；这里目标是 jest/Node 本身。
- 只 transform `.js`；不要给 `node_modules` 也加 transform（jest 默认 `transformIgnorePatterns` 跳过 `node_modules`）。

## 全局构造函数的测试模式

小程序库常需在模块加载时捕获全局 `App`/`Page`/`Component`（如 `@mini-dev/hook` 的 `_App`/`_Page`/`_Component`）。测试这类导出时要在每个用例前 stub 全局并 `jest.resetModules()` 重新加载源码：

```js
function loadLibrary() {
    jest.resetModules();
    global.App = jest.fn((option) => option);
    global.Page = jest.fn((option) => option);
    global.Component = jest.fn((option) => option);
    return require('../src');
}

describe('{{name}}', () => {
    afterEach(() => {
        delete global.App;
        delete global.Page;
        delete global.Component;
        jest.resetModules();
    });

    test('...', () => {
        const { create } = loadLibrary();
        // ...
    });
});
```

这种"加载时捕获全局"的设计必须在 `afterEach` 清掉全局 stub并 `resetModules`，否则用例间互相污染。

## 运行

```bash
npm test                    # 全部
npx jest -t "<test name>"   # 单个
```
