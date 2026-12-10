# 目录结构与组件源码

提炼自 `@mini-dev/modal`（`minidev-ui-modal`），它是 `@mini-dev` 小程序 UI 组件库的标准模板。

## 顶层布局

```
.
├── libs/                       # 发布的源码（package.json miniprogram:"libs"）
│   ├── _Component.js           # 共享基座工厂（统一 options/externalClasses）
│   ├── index.js                # 首组件注册；兼作包 main 入口
│   ├── index.json              # {"component": true}
│   ├── index.wxml
│   ├── index.wxss
│   ├── i.wxs                   # wxml 内计算助手（可选，模板未预置；见下文）
│   └── index.d.ts              # 首组件类型声明；兼作包 types 入口
├── sample-{{component}}-wechat/  # 微信示例工程（file:.. 依赖本包，自动模式构建 npm）
├── .changeset/ .husky/
├── package.json tsconfig.json .eslintrc.cjs .prettierrc.json .prettierignore commitlint.config.cjs
├── README.md CLAUDE.md
```

根目录是**纯 npm 包**（不自带 demo）。示例在独立 `sample-{组件}-{平台}/` 工程里。

## 单组件 vs 多组件

### 单组件（默认，`minidev-ui-modal` 示范）

组件文件**平铺在 `libs/` 根**：`libs/index.{js,json,wxml,wxss,d.ts}` + `libs/_Component.js`（`i.wxs` 可选，见下文）。消费路径 `@mini-dev/xxx`（包名 = 组件路径，存量依赖方零改动）：

```json
{ "usingComponents": { "{{component}}": "@mini-dev/xxx" } }
```

### 多组件

有两种实证过的组织方式，按库的形态选。

#### 方式 A：署名组件在根 + 其余子目录（`minidev-ui-modal` README 描述，推荐）

适合"一个主打组件 + 若干附属组件"的库。**署名（首）组件平铺在 `libs/` 根**（`libs/index.*`），消费路径 `@mini-dev/xxx`（包名一致，存量依赖方零改动）；**第二个起放 `libs/<name>/`**，消费 `@mini-dev/xxx/<name>`。

```
libs/
├── _Component.js          # 共享基座
├── index.js               # 署名组件注册 + 末尾聚合 JS API
├── index.json / index.wxml / index.wxss / i.wxs / index.d.ts
├── toast/                 # 第二个组件
│   ├── index.js           # const {_Component} = require('../_Component'); _Component({...})
│   ├── index.json / index.wxml / index.wxss
└── ...
```

子目录组件 `index.js`：

```js
const { _Component } = require('../_Component');
_Component({
    properties: { ... },
    methods: { ... }
});
```

如需对外暴露 JS API（如基座、工具），在 `libs/index.js` 末尾 `module.exports = { _Component, ... }` 聚合。

#### 方式 B：全部子目录 + `libs/index.js` 纯 JS 工厂聚合（`minidev-ui-states-view` 实证）

适合"一组带共享行为/relations 的对等组件"的库（如 `state-container` + `state-item` 父子关系）。**没有署名组件在根**——所有组件都在 `libs/<name>/` 子目录，`libs/index.js` 是**纯 JS**（导出工厂/行为，不注册组件），消费全部走子路径 `@mini-dev/xxx/<name>`。

```
libs/
├── _Component.js          # 共享基座
├── StateBehaviors.js      # 共享 Behavior() + relation keys
├── index.js               # 纯 JS：导出 StateContainer(opts) / StateItem(opts) 工厂
├── state-container/
│   ├── index.js           # import 工厂 → 调用注册
│   └── index.json / index.wxml / index.wxss
└── state-item/
    └── ...
```

`libs/index.js`（纯 JS 工厂，包装基座注入 behaviors/relations）：

```js
const ComponentCreator = require('./_Component');
const { StateContainerBehavior, StateItemBehavior, StateContainerKey, StateItemKey } = require('./StateBehaviors');

function StateContainer(opts = {}, factory = ComponentCreator) {
    opts.behaviors = [].concat(opts.behaviors || []);
    opts.behaviors.unshift(StateContainerBehavior);
    opts.relations = Object.assign(opts.relations || {}, {
        [StateItemKey]: { type: 'child', target: StateItemBehavior, linked(child) { child._onParentChanged(this.data.state); } }
    });
    return factory(opts);
}

function StateItem(opts = {}, factory = ComponentCreator) {
    opts.behaviors = [].concat(opts.behaviors || []);
    opts.behaviors.unshift(StateItemBehavior);
    opts.relations = Object.assign(opts.relations || [], { [StateContainerKey]: { type: 'parent', target: StateContainerBehavior } });
    return factory(opts);
}

module.exports = { StateContainer, StateItem };
```

子目录组件 `index.js`（从父 `libs/index.js` 拿工厂调用）：

```js
const { StateContainer } = require('../index');
StateContainer({ properties: { ... } });
```

`libs/StateBehaviors.js` 用 `Behavior({...})` 定义共享行为 + relations key（`Behavior` 是微信组件共享逻辑的官方机制，与 `_Component.js` 基座互补——基座管 options，Behavior 管 components 间逻辑/关系）。

> **`minidev-ui-states-view` 的工程是老风格，别照搬**：它的 demo 在仓库根（`app.js`/`pages/`/根 `project.config.json`）、用 `.npmignore` 排 demo、无 eslint/prettier/changeset/`files` 白名单、源码 ESM。**这些都不是当前模板。** 方式 B 只参考它的 `libs/` 代码结构（子目录 + `index.js` 工厂聚合 + `StateBehaviors.js`），工程层面仍套用本模板（`files:["libs"]`、`sample-{组件}-{平台}` 独立工程、changeset、eslint CJS 等）。源码改写成 **CJS**（`require`/`module.exports`）以与模板一致，不要沿用它的 ESM。

#### 选哪种

- 一个主打组件 + 附属 → **方式 A**（署名在根，消费 `@mini-dev/xxx` 零改动）。
- 一组对等组件 + 共享 behavior/relations → **方式 B**（全子目录，`index.js` 工厂聚合）。
- 单组件 → 用前文单组件平铺布局，不套多组件结构。

## 构建 npm 平铺机制（关键）

微信「构建 npm」把 `miniprogram` 字段目录（`libs/`）的**内容平铺**到 `miniprogram_npm/<pkg>/` 根，**`libs/` 这层目录被剥离**：

- `libs/index.*` → `miniprogram_npm/@mini-dev/xxx/index.*`（首组件在包根）
- `libs/_Component.js` → `miniprogram_npm/@mini-dev/xxx/_Component.js`
- `libs/<name>/` → `miniprogram_npm/@mini-dev/xxx/<name>/`
- `libs/index.js` 里的 `require('./_Component')` 平铺后仍成立（两者都在包根）
- 子路径消费**无 `libs/` 前缀**：`@mini-dev/xxx/<name>`，不是 `@mini-dev/xxx/libs/<name>`

## 共享基座 `libs/_Component.js`

包装全局 `Component()`，为所有组件注入统一默认。**组件的 `options` 与 `externalClasses` 都在这里管，组件 `index.js` 不重复声明**。模板（CJS 版，取自 `minidev-ui-modal`）：

```js
function _Component(opts = {}) {
    opts.externalClasses = ['mini-class', 'ui-class'].concat(opts.externalClasses || []);
    opts.behaviors = [].concat(opts.behaviors || []);
    opts.options = Object.assign(
        {
            virtualHost: true,
            styleIsolation: 'isolated',
            multipleSlots: true,
            pureDataPattern: /^\$_/
        },
        opts.options || {}
    );
    return Component(opts);
}

module.exports = { _Component };
```

要点：

- **`externalClasses: ['mini-class', 'ui-class']`** —— 统一的外部样式类名，宿主用 `mini-class="..."` 覆盖组件内部样式。
- **`virtualHost: true`** —— 不渲染 host 节点，`mini-class` 直接落到组件根 view 上。
- **`styleIsolation: 'isolated'`** —— 样式隔离。
- **`multipleSlots: true`** —— 多插槽。
- **`pureDataPattern: /^\$_/`** —— `$_` 前缀的 `data` 键为纯数据（命令式句柄/缓存引用，如 `this.data.$_scroller`），不进 `setData` 视图。注意是 `$_` 前缀，不是 `_`。
- **`module.exports = { _Component }`** —— 供 JS 消费者基于同一基座二次封装。

## 组件 `index.js`（CJS）

```js
const { _Component } = require('./_Component');

_Component({
    properties: {
        visible: { type: Boolean, value: false }
    },
    methods: {
        onTapMask(e) {
            this.triggerEvent('tapMask', {});
        }
    }
});

// 包 JS 入口（package.json main）：导出共享基座，供 JS 消费者二次封装。
// 作为组件被 usingComponents 加载时，微信组件系统忽略 module.exports，只消费上面的 _Component({...}) 注册。
module.exports = { _Component };
```

要点：

- **CJS**：`require`/`module.exports`，不是 `import`/`export`。eslint 配 `sourceType: 'commonjs'`。
- 子目录组件写 `const { _Component } = require('../_Component');`。
- `Component(opts)`（经 `_Component`）的注册才是 `usingComponents` 消费的实体；`module.exports` 仅供 JS 消费者用。

## `i.wxs`（wxml 内计算助手，可选）

WXS 是 wxml 内的脚本，用于计算。`minidev-ui-modal` 用它算动画 inline style：

```js
var anim = function (gravity, duration) {
    if (gravity === 'center') {
        return 'animation-duration:' + duration;
    } else {
        return 'transition-duration:' + duration;
    }
};
module.exports = { anim: anim };
```

wxml 里 `<wxs src="./i.wxs" module="i"/>` 引入，`{{i.anim(gravity, animDuration)}}` 调用。

## 类型声明 `libs/index.d.ts`

源码是 JS，但手写 `.d.ts` 给 JS 消费者类型提示，依赖 `miniprogram-api-typings` 提供 `WechatMiniprogram.*` 命名空间。模板：

```ts
/// <reference types="miniprogram-api-typings" />

export interface ModalProperties {
    visible: boolean;
    mask: boolean;
    gravity: 'center' | 'left' | 'top' | 'right' | 'bottom';
    zIndex: number;
    animDuration: string;
}

export interface ModalTapMaskEvent extends WechatMiniprogram.CustomEvent {
    detail: {};
}
```

`package.json` 的 `types: "libs/index.d.ts"`。`tsconfig.json` 做 `tsc --noEmit` 校验（见下）。

## `tsconfig.json`

只校验 `.d.ts`，不编译源码：

```json
{
    "compilerOptions": {
        "target": "ES2020",
        "module": "CommonJS",
        "allowJs": true,
        "checkJs": false,
        "strict": true,
        "esModuleInterop": true,
        "moduleResolution": "node",
        "noEmit": true,
        "types": ["miniprogram-api-typings"],
        "lib": ["ES2020"],
        "skipLibCheck": true
    },
    "include": ["libs/**/*.d.ts"],
    "exclude": ["node_modules", "sample-*", "miniprogram_npm"]
}
```

`npm run typecheck` = `tsc --noEmit`。
