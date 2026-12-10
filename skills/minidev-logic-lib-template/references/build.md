# 构建：tsdown 双格式 + 依赖内联

## 目标产物布局

```
dist/
├── cjs/
│   ├── index.js          # CommonJS（依赖已内联，零外部依赖单文件）
│   ├── index.js.map
│   └── package.json      # {"type":"commonjs"}
└── esm/
    ├── index.js          # ESM（依赖已内联）
    ├── index.js.map
    └── package.json      # {"type":"module"}
```

本模板是 **JS 库**（非 TS）。若要加类型声明（`.d.ts`）、`exports` 的 `types` 条件排序、`attw` 验证，先读 [`npm-publish-config`](../../npm-publish-config/SKILL.md)——那里是 TS 库打包的权威约定，本文件不重复。

## 为何内联依赖

小程序「构建 npm」**不会替库解析 `node_modules` 依赖树**——它只消费 `miniprogram` 入口静态可达的产物文件。若库 `dependencies` 里有别的包且未内联，小程序侧构建会缺文件、运行时 `require` 不到。把运行时依赖打进单文件后：

- 同一份产物既能被 Node/打包器 `require`/`import`，又能被小程序「构建 npm」直接消费。
- 消费者无需为库的内部依赖单独安装。

`peerDependencies`（由宿主提供的依赖）**保持 external**，不要内联——tsdown 默认就是这么做的，不要把它们写进 `external` 的反面。

### 无运行时依赖的纯逻辑库

若库**没有 `dependencies`**（只有 `devDependencies`），内联步骤 **N/A**——产物天然零外部依赖，`miniprogram: "dist/cjs/index.js"` 直接指向一个自包含的 CJS 入口文件即可。不需要为"内联"做任何额外配置，tsdown 默认 bundle 行为对零依赖源码只是把多文件合并成单文件。

这类库（如纯字符串/URL 处理、纯算法）仍建议保留 `platform: 'neutral'`，避免无意中引入 Node 专属全局（`process`/`Buffer` 等）导致小程序侧报错。参考实现：`@mini-dev/unipath`（零运行时依赖，双格式 + dts；其存量 `miniprogram` 仍为目录形式，跨端发版时应改为完整文件路径，见 [[MP-COMP-0001]]）。

## tsdown.config.js（模板）

```js
import { writeFileSync } from 'node:fs';
import { defineConfig } from 'tsdown';

// tsdown 默认 bundle（内联 dependencies），peerDependencies 默认保持 external。
// platform: 'neutral' —— 不引入 Node 专属全局，让产物在小程序与 Node 都能跑。
// target 显式 es2015 —— 不依赖自动推断（见 npm-publish-config「target 被 engines.node 接管」坑）。
export default defineConfig([
    {
        entry: ['src/index.js'],
        format: 'cjs',
        outDir: 'dist/cjs',
        target: 'es2015',
        platform: 'neutral',
        sourcemap: true,
        outExtensions: () => ({ js: '.js' }),
        onSuccess() {
            writeFileSync('dist/cjs/package.json', JSON.stringify({ type: 'commonjs' }, null, 2));
        }
    },
    {
        entry: ['src/index.js'],
        format: 'esm',
        outDir: 'dist/esm',
        target: 'es2015',
        platform: 'neutral',
        sourcemap: true,
        outExtensions: () => ({ js: '.js' }),
        onSuccess() {
            writeFileSync('dist/esm/package.json', JSON.stringify({ type: 'module' }, null, 2));
        }
    }
]);
```

要点：

- **两个 pass**，cjs → `dist/cjs`，esm → `dist/esm`，各自 `format` 单值。
- **`target: 'es2015'`** 每个 pass 都显式写，三个相关问题（tsdown 不读 tsconfig、`engines.node` 反推、小程序引擎偏老）见 `npm-publish-config` Baseline，这里只强调：漏设会静默不降级，全程无报错。
- **`platform: 'neutral'`** 对应 `@mini-dev/hook` 旧 tsup 配方里的 `esbuildOptions.platform = 'neutral'`，避免产物引用 Node 专属 API。
- **`outExtensions: () => ({ js: '.js' })`** 让两种格式都用 `.js` 后缀（tsdown 默认按格式产 `.cjs`/`.mjs`），靠目录级 `package.json` 的 `type` 区分模块语义。
- **`onSuccess` 写目录级 `package.json`** 是「两种格式都用 `.js`」能成立的关键：Node 按最近的 `package.json` 的 `type` 解释同名 `.js`。缺这层标记，CJS 的 `.js` 会被当 ESM 加载崩溃。
- **依赖内联**走 tsdown 默认 bundle 行为；若某依赖必须保持 external（如体积过大或宿主已提供），在该 pass 加 `external: ['pkg-name']`。

## 从 tsup 迁移

`@mini-dev/hook` 现用的是 tsup，差异对照：

| tsup（旧） | tsdown（新） |
|---|---|
| `bundle: true` + `noExternal: ['object-hook']` | 默认 bundle，无需 `noExternal`（deps 默认内联） |
| `esbuildOptions.platform = 'neutral'` | 顶层 `platform: 'neutral'` |
| `format: ['esm']` / `format: ['cjs']` | `format: 'esm'` / `format: 'cjs'`（单值） |
| `build:markers` 脚本单独写 dist 标记 | `onSuccess` 直接写（也可保留脚本写法） |
| `dist/` + `dist/esm/` 布局 | `dist/cjs/` + `dist/esm/` 布局（与 npm-publish-config 对齐） |

迁移时一并改 `package.json` 的 `main`/`module`/`exports`/`miniprogram` 路径（见 [package-fields.md](package-fields.md)）。

## 验证

```bash
npm run build
# 1. 产物树
find dist -type f

# 2. CJS 可被 require（含内联依赖，无需 node_modules）
node -e "const m = require('./dist/cjs/index.js'); console.log(Object.keys(m))"

# 3. ESM 可被 import
node --input-type=module -e "import('./dist/esm/index.js').then(m => console.log(Object.keys(m)))"

# 4. 无 ESM-only 顶层语法泄漏到 CJS（小程序构建会失败）
grep -RnE '^\s*(import |export )' dist/cjs/ || echo "CJS 干净"

# 5. 产物语法版本不超 es2015（可选，需 es-check）
npx es-check es2015 "dist/cjs/**/*.js" "dist/esm/**/*.js" --not node_modules
```
