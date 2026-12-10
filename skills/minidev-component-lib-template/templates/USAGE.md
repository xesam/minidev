# Templates 使用说明

本目录是可拷贝的文件模板，以 `@mini-dev/modal`（`minidev-ui-modal`）为基准。scaffold 新组件库时把整个 `templates/` 拷到新仓库根，替换占位符即可。

## 占位符

| 占位符 | 含义 | 示例 |
|---|---|---|
| `{{name}}` | npm 包名（含 scope） | `@mini-dev/modal` |
| `{{component}}` | 组件短名（用于 sample 目录名、usingComponents 标签、wxml 类名） | `modal` |
| `{{ComponentPascal}}` | 组件名 PascalCase（用于 .d.ts 类型名） | `Modal` |
| `{{description}}` | 一句话描述 | `miniapp modal component` |
| `{{author}}` | 作者 | `xesam` |
| `{{owner}}` | GitHub owner | `miniapp-develop` |
| `{{repo}}` | GitHub 仓库名 | `modal` |
| `{{domain-keyword}}` | 领域关键词（加进 keywords） | `modal` |
| `{{year}}` | LICENSE 年份 | `2026` |

`{{ComponentPascal}}` 由 `{{component}}` 转 PascalCase：`modal` → `Modal`，`state-container` → `StateContainer`。

## 替换示例

```bash
NEW=/path/to/new-component-lib
mkdir -p "$NEW"
cp -r templates/* "$NEW"/
cp -r templates/.changeset templates/.husky "$NEW"/   # dotfile 目录
cp templates/.eslintrc.cjs templates/.prettierrc.json templates/.prettierignore templates/.gitignore templates/commitlint.config.cjs "$NEW"/
# 重命名 sample 目录占位符
mv "$NEW/sample-{{component}}-wechat" "$NEW/sample-modal-wechat"
cd "$NEW"
sed -i '' \
  -e 's/{{name}}/@mini-dev\/modal/g' \
  -e 's/{{component}}/modal/g' \
  -e 's/{{ComponentPascal}}/Modal/g' \
  -e 's/{{description}}/miniapp modal component/g' \
  -e 's/{{author}}/xesam/g' \
  -e 's/{{owner}}/miniapp-develop/g' \
  -e 's/{{repo}}/modal/g' \
  -e 's/{{domain-keyword}}/modal/g' \
  -e 's/{{year}}/2026/g' \
  $(find . -type f -not -path '*/.git/*')
npm install                  # 装 devDeps + 触发 husky prepare
npm run lint && npm run typecheck
# 微信开发者工具打开 sample-modal-wechat/ → 工具 → 构建 npm → 预览
```

## 文件清单

```
package.json              # miniprogram:libs + files:["libs"] + changeset/husky 脚本
tsconfig.json             # tsc --noEmit 校验 .d.ts（miniprogram-api-typings）
commitlint.config.cjs     # 约定式提交
.eslintrc.cjs             # eslint:recommended + commonjs + 小程序 globals（真启用）
.prettierrc.json          # 4 空格 / 单引号 / semi / printWidth 120
.prettierignore           # *.wxml 必须忽略
.gitignore
.changeset/               # config.json(access:public) + README.md
.husky/                   # pre-commit(lint-staged) + commit-msg(commitlint)
libs/
├── _Component.js         # 共享基座工厂
├── index.js              # 首组件注册（CJS）+ module.exports 基座
├── index.json / index.wxml / index.wxss
└── index.d.ts            # 首组件类型声明
sample-{{component}}-wechat/   # 微信示例（file:.. + 自动模式 packNpmManually:false）
├── app.js / app.json / app.wxss / sitemap.json
├── package.json          # {{name}}: file:..
├── project.config.json   # packNpmManually: false（自动模式，appid 占位符 your-appid）
├── project.private.config.json  # 本地私有：真实 appid 覆盖上一行（gitignore，不进库，本地自建）
└── pages/index/index.{js,json,wxml,wxss}   # usingComponents 引 {{component}}
README.md / CLAUDE.md / LICENSE
```

## scaffold 后

```bash
npm install
npm run lint
npm run typecheck
cd sample-{{component}}-wechat && npm install && cd ..
# 微信开发者工具打开 sample-{{component}}-wechat/ → 工具 → 构建 npm → 预览
# 改 libs/ 后重新「构建 npm」才生效
```

## 注意

- **sample 目录名含占位符** `{{component}}`，scaffold 时要 `mv` 成实际名（如 `sample-modal-wechat`），再用 sed 替换文件内容。
- **husky 钩子文件**（`.husky/pre-commit`、`.husky/commit-msg`）需有可执行权限：`chmod +x .husky/pre-commit .husky/commit-msg`。
- **appid 不进版本库**：sample 的 `project.config.json` 已留占位符 `your-appid`；在 `sample-{{component}}-wechat/` 下本地建 `project.private.config.json` 填真实 appid（已被 `.gitignore` 排除），开发者工具会读它覆盖占位符。
- 详细配方见上一级 `references/`，对照检查现有项目见 `references/checklist.md`。
