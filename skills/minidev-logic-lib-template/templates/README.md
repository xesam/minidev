# {{name}}

{{description}}

不局限于微信小程序：同一套 API 可以在微信、支付宝、抖音小程序中使用（见 `sample-wechat/`，其他平台按需复制改造），发布产物同时提供 CJS 与 ESM 两份构建（详见[开发 / 构建](#开发--构建)），也可以直接在标准 Node.js / 打包器环境下使用。

## 1. Usage

先给项目开启 npm 支持（各小程序平台的开发者工具都需要单独开启/构建一次）：

- 微信小程序：https://developers.weixin.qq.com/miniprogram/dev/devtools/npm.html
- 支付宝小程序：https://opendocs.alipay.com/mini/ide/npm-manage
- 抖音小程序：https://developer.open-douyin.com/docs/resource/zh-CN/mini-app/develop/framework/npm

```shell
    npm install {{name}}
```

### 1.1 基本用法

发布产物同时支持 CommonJS 与 ES Module，按项目的构建方式任选一种写法即可：

```javascript
// CommonJS
const { hello } = require('{{name}}');
```

```javascript
// ES Module（具名导入）
import { hello } from '{{name}}';
```

```javascript
// ES Module（默认导入，等价于上面具名导入的集合）
import Lib from '{{name}}';
const { hello } = Lib;
```

## 2. API

### hello(name: string): string

返回 `hello, ${name}`。

（按实际导出补充）

## 3. 平台差异

（各平台在使用上的细微差别，如某些 API 字段名不同、分享配置差异等。按实际填写。）

## 4. 开发 / 构建

```shell
    npm install
    npm run build    # 产出 dist/cjs + dist/esm（双格式，依赖已内联）
    npm test
```

发布产物同时提供 CJS 与 ESM 两份构建，运行时依赖已内联进产物单文件，消费者无需为库的内部依赖单独安装。也可直接在标准 Node.js / 打包器环境下使用。

## 5. 样例

见 `sample-wechat/`（微信），在各平台开发者工具里打开**仓库根目录**（不是 sample 目录）即可联调。详见 [sample 联调说明](#)。

## License

MIT
