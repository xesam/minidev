# Templates 使用说明

本目录是可拷贝的文件模板。scaffold 新库时把整个 `templates/` 拷到新仓库根，替换占位符即可。

## 占位符

| 占位符 | 含义 | 示例 |
|---|---|---|
| `{{name}}` | npm 包名（含 scope） | `@mini-dev/hook` |
| `{{description}}` | 一句话描述 | `miniapp framework methods hook` |
| `{{author}}` | 作者 | `xesam` |
| `{{owner}}` | GitHub owner | `xesam` |
| `{{repo}}` | GitHub 仓库名 | `minidev-hook` |
| `{{domain-keyword}}` | 领域关键词（加进 keywords） | `hook`、`lifecycle` |
| `{{year}}` | LICENSE 年份 | `2026` |

替换示例：

```bash
NEW=/path/to/new-lib
mkdir -p "$NEW" && cp -r templates/* "$NEW"/
# 注意 dotfile：cp -r templates/* 不会拷 .eslintrc.cjs 等，单独处理
cp templates/.eslintrc.cjs templates/.prettierrc.json templates/.gitignore "$NEW"/
cd "$NEW"
sed -i '' \
  -e 's/{{name}}/@mini-dev\/xxx/g' \
  -e 's/{{description}}/xxx/g' \
  -e 's/{{author}}/xesam/g' \
  -e 's/{{owner}}/xesam/g' \
  -e 's/{{repo}}/minidev-xxx/g' \
  -e 's/{{domain-keyword}}/xxx/g' \
  -e 's/{{year}}/2026/g' \
  $(find . -type f)
```

## 文件清单

```
package.json              # 双格式字段 + miniprogram + scripts
tsdown.config.js          # 双格式构建 + 依赖内联 + dist 标记
jest.config.js            # jest 入口
jest.transform.js         # esbuild transform（ESM 源码 → CJS 测试）
.eslintrc.cjs             # eslint:recommended
.prettierrc.json          # 4 空格 / 单引号 / printWidth 180
.gitignore
src/index.js              # 最小源码样例
tests/index.test.js       # 最小测试样例
sample-wechat/            # 微信小程序样例工程
├── app.js / app.json / app.wxss / sitemap.json
├── package.json          # { "{{name}}": "file:.." }
├── project.config.json   # 公共配置（appid 占位符 your-appid，进版本库）
└── pages/index/index.{js,json,wxml,wxss}
project.config.json       # 根配置：miniprogramRoot + packNpmManually 指向 sample（appid 占位符 your-appid）
project.private.config.json  # 根私有：真实 appid 覆盖根配置（gitignore，不进库，本地自建）
README.md                 # 含 npm 开局、双格式导入、API、平台差异、构建、样例
LICENSE                   # MIT
CLAUDE.md                 # AI 协作约定（可选）
```

## scaffold 后

```bash
npm install
npm test              # 跑测试
npm run build         # 出 dist/cjs + dist/esm
# 微信开发者工具打开仓库根目录 → 工具 → 构建 npm → 联调 sample
```

详细配方见上一级的 `references/`，对照检查现有项目见 `references/checklist.md`。
