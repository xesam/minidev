# 样例工程与本地 devtools 联调

每个平台一个 `sample-*` 全量小程序工程，通过 `file:..` 依赖本库，在平台开发者工具里手测。根目录的 `project.config.json` 把微信开发者工具的 npm 构建产物投到 sample 目录，使本库能被 sample 工程 `require` 进来。

本模板默认只放微信一个平台样例；支付宝/抖音按需复制并改平台专属字段。

## 目录结构

```
{{name}}/
├── src/index.js
├── sample-wechat/          # 微信小程序样例工程
│   ├── app.js
│   ├── app.json
│   ├── app.wxss
│   ├── sitemap.json
│   ├── package.json        # { "dependencies": { "{{name}}": "file:.." } }
│   ├── pages/
│   │   └── index/
│   │       ├── index.js
│   │       ├── index.json
│   │       ├── index.wxml
│   │       └── index.wxss
│   ├── project.config.json    # 公共配置（appid 占位符 your-appid，进版本库）
│   └── pages/
├── project.config.json     # 根配置：miniprogramRoot + packNpmManually 指向 sample（appid 占位符 your-appid）
├── project.private.config.json  # 根私有：真实 appid 覆盖根 project.config.json（gitignore，不进库）
└── ...
```

## 根 project.config.json（联调关键）

```jsonc
{
    "description": "项目配置文件",
    "setting": {
        "es6": true,
        "enhance": true,
        "postcss": true,
        "minified": true,
        "nodeModules": true,
        "packNpmManually": true,
        "packNpmRelationList": [
            {
                "packageJsonPath": "./sample-wechat/package.json",
                "miniprogramNpmDistDir": "./sample-wechat"
            }
        ],
        "minifyWXSS": true,
        "minifyWXML": true,
        "urlCheck": true,
        "checkInvalidKey": true,
        "checkSiteMap": true
    },
    "miniprogramRoot": "sample-wechat/",
    "srcMiniprogramRoot": "sample-wechat/",
    "compileType": "miniprogram",
    "libVersion": "2.12.3",
    "appid": "your-appid",
    "projectname": "{{name}}",
    "simulatorType": "wechat",
    "editorSetting": {
        "tabIndent": "insertSpaces",
        "tabSize": 2
    },
    "condition": {
        "miniprogram": {
            "list": []
        }
    }
}
```

要点：

- **`miniprogramRoot: "sample-wechat/"`** —— 开发者工具把 sample 目录当小程序根，预览/真机调试都基于它。
- **`packNpmManually: true` + `packNpmRelationList`** —— 手动指定 npm 构建关系：从 `./sample-wechat/package.json` 解析依赖，把构建产物投到 `./sample-wechat` 下的 `miniprogram_npm/`。这是本库能被 sample 工程 `require` 的关键。
- **`appid`** —— 公共 `project.config.json` 留占位符 `your-appid`（进版本库）；真实 appid 写在 gitignore 的 `project.private.config.json`（覆盖 public 同名字段，每人本地各填各的，不进库）。开发者工具打开工程时会读 private 的 appid。

## sample-wechat/package.json

```json
{
    "name": "sample-{{name}}",
    "version": "0.0.0",
    "main": "app.js",
    "private": true,
    "dependencies": {
        "{{name}}": "file:.."
    }
}
```

`file:..` 指向库根（即本仓库根目录）。开发者工具「构建 npm」时，会读库根的 `package.json` 的 `miniprogram` 字段（完整文件路径 `dist/cjs/index.js`，与 `main` 同一入口），按该入口把 CJS 产物构建到 sample 的 `miniprogram_npm/{{name}}/`。所以本地联调前必须先 `npm run build` 出 `dist/cjs`。

> **新增依赖须两分类**：npm 依赖分「小程序运行时依赖」与「项目开发依赖」——sample 应用运行时要 `require` 的包，装进 `sample-wechat/package.json`（「构建 npm」只读它，且须进 `dependencies`，`devDependencies` 不参与构建）；构建器/lint/测试/类型包才装根 `package.json`（对构建 npm 不可见）。库自身的运行时依赖声明在库根 `package.json` `dependencies`，由 tsdown 内联进产物（见 [build.md](build.md)），不装 sample。

## sample-wechat/app.js（最小样例）

```js
const Lib = require('{{name}}');

App({
    onLaunch() {
        console.log('[sample] onLaunch', Lib);
    }
});
```

## 联调流程

1. 库根 `npm run build` 出 `dist/cjs` + `dist/esm`。
2. `cd sample-wechat && npm install`（让 `file:..` 链接生效）。
3. 微信开发者工具打开仓库根目录（不是 sample 目录）。
4. 工具菜单「工具 → 构建 npm」。成功后 sample 下出现 `miniprogram_npm/`。
5. 预览/真机调试 sample 里的页面，验证库被正确 `require`。

## 跨平台

- **支付宝**：sample 目录用 `.axml`/`.acss`/`.json`，依赖管理见 [支付宝 npm 文档](https://opendocs.alipay.com/mini/ide/npm-manage)；根配置对应 `mini.project.json`。
- **抖音**：见 [抖音 npm 文档](https://developer.open-douyin.com/docs/resource/zh-CN/mini-app/develop/framework/npm)。

各平台 sample 的 `package.json` 都用 `"{{name}}": "file:.."`，差异只在平台专属文件后缀与构建配置。模板默认不预置支付宝/抖音 sample，按需从微信样例复制改造。

## 注意

- sample 工程不进 npm 包（`files: ["dist","README.md"]` 白名单已排除），只用于本地手测，**无自动化测试**——它们没有自己的真实 test 脚本。
- 根 `project.config.json`、`project.private.config.json` 也不进 npm 包（`files` 白名单已排除，见 [docs-and-meta.md](docs-and-meta.md)）。
