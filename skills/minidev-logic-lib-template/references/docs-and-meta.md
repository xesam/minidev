# 文档与元信息

## README.md 骨架

小程序库的 README 比普通 Node 库多两块内容：**平台差异说明**（各平台 npm 构建的开局方式不同）和**双格式导入写法**（CJS/ESM 两种）。建议章节：

```markdown
# {{name}}

{{一句话描述：这个库在小程序里做什么}}

## 1. Usage

先给项目开启 npm 支持（各小程序平台的开发者工具都需要单独开启/构建一次）：

- 微信小程序：https://developers.weixin.qq.com/miniprogram/dev/devtools/npm.html
- 支付宝小程序：https://opendocs.alipay.com/mini/ide/npm-manage
- 抖音小程序：https://developer.open-douyin.com/docs/resource/zh-CN/mini-app/develop/framework/npm

    npm install {{name}}

### 1.1 基本用法

发布产物同时支持 CommonJS 与 ES Module，按项目的构建方式任选一种写法即可：

// CommonJS
const { foo } = require('{{name}}');

// ES Module（具名导入）
import { foo } from '{{name}}';

// ES Module（默认导入）
import Lib from '{{name}}';

一个示例如下：

（最小可运行示例）

## 2. API

（逐个列导出的函数/对象，签名 + 说明）

## 3. 平台差异

（各平台在使用上的细微差别，如分享配置字段名不同等）

## 4. 开发 / 构建

    npm install
    npm run build    # 产出 dist/cjs + dist/esm（双格式，依赖已内联）
    npm test

产物布局见 [构建说明](#)，发布产物同时提供 CJS 与 ESM 两份构建，也可直接在标准 Node.js / 打包器环境下使用。

## 5. 样例

见 `sample-wechat/`（微信）、`sample-alipay/`、`sample-douyin`，在各平台开发者工具里打开仓库根目录即可联调。
```

要点：

- **npm 支持开局**这一段是小程序库特有——消费者容易忘记自己需要在开发者工具里手动「构建 npm」。
- **双格式导入**列出三种写法（CJS / ESM 具名 / ESM 默认），与 `exports` 字段对应。
- **开发/构建**说明产物是双格式且依赖已内联，避免使用者疑惑"为什么不装它的依赖也能跑"。

## LICENSE

MIT（与 `@mini-dev/hook` 一致）。模板见 [templates/LICENSE](../templates/LICENSE)。

## CLAUDE.md（可选，AI 协作约定）

mini-dev 系列仓库的可选约定文件，告诉 Claude Code 这个仓库是什么、怎么跑、怎么测。骨架：

```markdown
# CLAUDE.md

## What this is

{{一句话：库的职责，建立在什么之上}}

整个库的核心是 `src/index.js`（约 N 行）。直接读它，没有别的实现面。

## Commands

- 测试：`npm test`（jest）
- 单测：`npx jest -t "<test name>"`
- 构建：`npm run build`
- 无 lint/format script——直接 `npx eslint .` / `npx prettier --check .`

## Architecture

（简述核心模块、导出、与底层依赖的关系）

## Testing conventions

（如：stub 全局 App/Page/Component 的模式、jest.resetModules 的用法——见 test.md）
```

## .gitignore

模板（与 `templates/.gitignore` 一致）：

```
.idea
*.iml
node_modules
miniprogram_npm
project.private.config.json
dist
.DS_Store
```

## 无需 .npmignore

`files: ["dist", "README.md"]` 已是发布白名单——只发 `dist` + `README.md`（npm 另自动包含 `package.json`/`LICENSE`/`CHANGELOG`）。sample、src、tests、配置、dotfile、lockfile 均不在白名单，自然不进包。不需要再维护 `.npmignore`。

## package-lock.json

- 进 git（锁定依赖版本）。
- **不**进 npm 包（npm 默认不发布 lockfile，`files` 白名单亦不含它）——库的 lockfile 不该强加给消费者。
