# combo-wechat

演示 `@mini-dev/hook` + `@mini-dev/unipath` + `@mini-dev/router` 三者组合，实现
**自动构建分享链接 / 首页自动分发** 的默认配置。

> 本示例位于 [minidev](https://github.com/xesam/minidev) 仓库的 `examples/combo-wechat/`，
> 三个 `@mini-dev/*` 仍从 npm 发布版安装，不依赖本仓库或其他仓库的本地源码。

## 1. 思路

| 库 | 在组合中的职责 |
|---|---|
| `@mini-dev/hook` | 全局兜底为每个页面注入 `onShareAppMessage`，页面无需自己写分享代码即可被分享 |
| `@mini-dev/unipath` | 生成统一格式的分享链接：固定落首页，把稳定的 `name` 编码进 query（不绑真实 path） |
| `@mini-dev/router` | 首页被分享链接打开时，按 query 中的 `name` 分发到真实页面 |

分享链接形如 `/pages/index/index?to=detail&type=share&id=123`：接收方冷启动落首页，
首页 `onLoad` 识别 `type=share` 后用 `router.navigateTo({name: to})` 跳到目标页。

## 2. 已锁定的默认配置决策

1. `data` 中唯一的分享约定字段是 `$_name`（页面身份，静态，与路由同名空间）；`title` / `imageUrl` / `params` 是运行时动态内容，由页面 `onShareAppMessage` 返回、经 hook 的 `afterReturn(result)` 接收，不再放进 `data`；
2. 落地首页可配，默认 `pages/index/index`；
3. 分发用 `navigateTo`（首页留栈）；
4. 未声明 `$_name` 的页面默认可分享到首页；
5. 保留 `type=share` 作为分发触发标记；
6. 防自跳：`to` 等于首页 name 时停留首页；
7. 仅支持单段 name（多段跨模块跳转不在默认范围）；
8. 分享参数透传：页面 `onShareAppMessage` 返回的 `params` → 分享链接 query → 首页 → router params → 目标页 `onLoad`；
9. 不默认注入平台特有项（如 `onShareTimeline`），由页面自定义补；
10. 不新建包：默认配置即本项目内的 `miniprogram/share.config.ts`。

## 3. 关键文件

- `miniprogram/share.config.ts` —— 默认配置：unipath 实例 + hook 全局分享兜底 + `autoDispatch`。
- `miniprogram/app.router.ts` —— router：注册 `home / logs / detail` 三个 name。
- `miniprogram/app.ts` —— 导入 `share.config`（完成全局注入），挂 `$router`。
- `miniprogram/pages/index/` —— 首页：`onLoad` 调 `autoDispatch`，提供入口按钮。
- `miniprogram/pages/logs/` —— 普通页：`$_name='logs'`，演示被分享后经首页分发回本页。
- `miniprogram/pages/detail/` —— 详情页：`$_name='detail'`，`onShareAppMessage` 返回 `params={id}`（id 取自 `onLoad`），演示动态参数透传。
- `typings/mini-dev.d.ts` —— `@mini-dev/hook`、`@mini-dev/router` 的类型声明（无自带 .d.ts）。

## 4. 运行

```shell
# 仓库根目录下
cd examples/combo-wechat/miniprogram
npm install                 # 从 npm 拉取 @mini-dev/hook@^0.5.3 / unipath@^0.1.0 / router@^0.2.0
# 在微信开发者工具中打开 examples/combo-wechat（含 project.config.json 的那一层），执行「工具 → 构建 npm」
```

> 打开的是 `examples/combo-wechat` 而不是 `miniprogram/`：TypeScript 编译插件等工程配置在示例根目录的
> `project.config.json` 里，打开子目录会丢掉这些配置。
>
> 三个 `@mini-dev/*` 直接以 npm 依赖引入（见 `miniprogram/package.json`），无需本地源码或手动构建；
> `npm install` 后务必在微信开发者工具中「构建 npm」，把 `node_modules/@mini-dev/*` 构建到 `miniprogram_npm/`。

## 5. 演示流程

1. 打开首页 → 点「去详情页」或「去日志页」体验正常 name 路由；
2. 在任一页点「分享本页」（或右上角胶囊菜单）→ 转发给好友；
3. 好友点开链接 → 冷启动落首页 → 首页自动分发到目标页；
   - 分享 `detail`：链接带 `id=123`，详情页 `onLoad` 收到 `id`；
   - 分享 `home`：`to=home` 命中防自跳，停留首页。
4. 未声明 `$_name` 的页面（可自行删除某页 `$_name` 验证）分享后链接无 `to`，落首页不分发。

## 6. 类型检查

类型声明来自示例的 npm 依赖（`@mini-dev/unipath` 自带 `.d.ts`；hook / router 见 `typings/mini-dev.d.ts`），所以要先完成上一节的 `npm install`。

仓库根不维护 `package.json`；本示例的开发工具（pinned TypeScript 5.9.3）放在示例自己的 `package.json`：

```shell
cd examples/combo-wechat
npm install          # 装 typescript（devDependency）
npm run typecheck    # tsc --noEmit
```
