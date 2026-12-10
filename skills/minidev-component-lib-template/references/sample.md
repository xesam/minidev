# 样例与本地联调（自动模式）

提炼自 `@mini-dev/modal` 的 `sample-modal-wechat/`。组件库 UI 行为只能靠真机/模拟器预览，sample 是唯一运行入口。**必须消费本地 `libs/`**，否则改库源码不反映到预览。

## 规范做法：自动模式

`@mini-dev/modal` 的配法（本模板以此为准）：

1. **sample 依赖用 `file:..`** 指向库根：
   ```json
   // sample-{{component}}-wechat/package.json
   {
       "name": "sample-{{component}}-wechat",
       "version": "0.0.0",
       "private": true,
       "dependencies": {
           "@mini-dev/xxx": "file:.."
       }
   }
   ```
2. **sample 自己有 `project.config.json`**，`packNpmManually: false` + `packNpmRelationList: []`（**自动模式**）：
   ```json
   {
       "setting": {
           "es6": true,
           "nodeModules": true,
           "packNpmManually": false,
           "packNpmRelationList": []
       },
       "appid": "your-appid",
       "compileType": "miniprogram"
   }
   ```
3. **用微信开发者工具直接打开 `sample-{{component}}-wechat/` 目录**（不是仓库根）。devtools 自动发现 `sample/node_modules/@mini-dev/xxx`（由 `file:..` 安装）→ 读其 `package.json` 的 `miniprogram: "libs"` → 把 `libs/` 平铺进 `sample/miniprogram_npm/@mini-dev/xxx/`。

**appid 配置**：sample 的 `project.config.json` 留占位符 `your-appid`（进版本库）；真实 appid 写在 gitignore 的 `project.private.config.json`（与 sample 的 `project.config.json` 同目录，覆盖其 `appid` 字段，每人本地各填各的，不进库）。开发者工具打开 sample 目录时读 private 的 appid。

**没有根 `project.config.json`**——sample 自带配置，直接打开 sample 目录。这与 `minidev-logic-lib-template` 的 manual 模式（根 `project.config.json` + `packNpmRelationList`）不同；组件库按本模板用自动模式即可。

## 三件套缺一不可

- 缺 `file:..`（用版本号 pin）→ sample 跑的是 npm 已发布版本，本地改 libs 不生效。**`@mini-dev/chat-views` 的典型问题。**
- 缺直接打开 sample 目录（打开仓库根）→ sample 的 `project.config.json` 不生效，构建 npm 行为不对。
- 改 `packNpmManually: true` 并配 `packNpmRelationList` → 多此一举，自动模式已够用；手动配错反而构建不到。

## sample 结构

```
sample-{{component}}-wechat/
├── app.js / app.json / app.wxss / sitemap.json
├── package.json          # @mini-dev/xxx: file:..
├── project.config.json    # packNpmManually: false（自动模式）
├── project.private.config.json  # 本地私有（git ignore）
└── pages/
    └── index/
        ├── index.js
        ├── index.json     # usingComponents 引组件
        ├── index.wxml
        └── index.wxss
```

sample 页面 `index.json` 引组件（单组件，消费包根）：

```json
{
    "usingComponents": {
        "{{component}}": "@mini-dev/xxx"
    }
}
```

多组件时署名组件仍是 `@mini-dev/xxx`，子组件 `@mini-dev/xxx/<name>`。

## 命名与一平台一仓库

- sample 命名 `sample-{组件名}-{平台}`：`sample-modal-wechat`、`sample-modal-alipay`、`sample-modal-douyin`。
- **组件库不跨平台**：每个平台是独立仓库（从本模板实例化），组件源码按平台写法（支付宝用 `.sjs` 而非 `.wxs` 等）。一个仓库只有一个平台的 sample。

## 验证

```bash
# 安装 sample 依赖（让 file:.. 链接生效）
cd sample-{{component}}-wechat && npm install && cd ..

# 静态校验
npm run lint
npm run typecheck

# 微信开发者工具（手动）
# 1. 打开 sample-{{component}}-wechat/ 目录（不是仓库根）
# 2. 工具 → 构建 npm  → 确认 sample/miniprogram_npm/@mini-dev/xxx/ 出现且含 libs 平铺后的组件
# 3. 预览 sample → 组件渲染、事件、selectComponent 方法调用都正常
# 4. 改 libs/ 某组件 → 重新构建 npm → 改动生效
```

无命令行 UI 验证——组件行为只能人工预览。这是组件库与逻辑库的本质区别。
