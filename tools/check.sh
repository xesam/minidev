#!/usr/bin/env bash
# 取证库自检：claims 在 wiki/claims/
# 六项：verify.sh 全过 / 索引与 claim 一致 / [[...]] 可解析 /
#       README 与索引的 md 链接可解析 / 无硬编码本机路径 / docs/superpowers 未入库
set -uo pipefail
ROOT=$(cd -P "$(dirname "$0")/.." && pwd)
cd "$ROOT" || exit 1
fail=0

echo "== claim 校验（tools/verify.sh）=="
if bash tools/verify.sh >"${TMPDIR:-/tmp}/claim-verify.log" 2>&1; then
  echo "  ✓ 字段 / 夹具 / 过期检查通过"
else
  echo "  ✗ tools/verify.sh 未通过："
  sed 's/^/     /' "${TMPDIR:-/tmp}/claim-verify.log"
  fail=1
fi

python3 - "$ROOT" <<'PY'
import glob, os, re, sys

os.chdir(sys.argv[1])
bad = 0
claims = sorted(glob.glob('wiki/claims/*/*.md'))
ids = {os.path.splitext(os.path.basename(p))[0] for p in claims}

# 1) 索引与 claim 一致
idx = open('wiki/claims/README.md', encoding='utf-8').read() if os.path.exists('wiki/claims/README.md') else ''
missing = [i for i in sorted(ids) if f'`{i}`' not in idx]
if missing:
    print(f"  ✗ wiki/claims/README.md 缺少 {len(missing)} 条：{', '.join(missing[:5])}（重跑 tools/verify.sh --index）")
    bad = 1
else:
    print(f"  ✓ 索引与 claim 一致（{len(ids)} 条）")

# 2) claim 内 [[...]] 可解析
link_bad = 0
for p in claims:
    body = re.sub(r'^---\n.*?\n---\n', '', open(p, encoding='utf-8').read(), flags=re.S)
    for name in re.findall(r'\[\[([^\]|#]+)', body):
        if name.strip() not in ids:
            print(f"  ✗ {p} -> [[{name}]]")
            link_bad += 1
if link_bad == 0:
    print("  ✓ claim 内交叉链接均可解析")
else:
    bad = 1

# 3) 文档内 md 链接
dead = 0
for f in ['README.md', 'AGENTS.md', 'wiki/README.md', 'wiki/AGENTS.md', 'wiki/claims/README.md']:
    if not os.path.exists(f):
        continue
    base = os.path.dirname(f)
    for link in re.findall(r'\]\(([^)#]+\.md)\)', open(f, encoding='utf-8').read()):
        if not os.path.exists(os.path.normpath(os.path.join(base, link))):
            print(f"  ✗ {f} -> {link}")
            dead += 1
if dead == 0:
    print("  ✓ 文档内 md 链接均可解析")
else:
    bad = 1

# 4) 硬编码本机路径
hits = 0
for p in claims + ['README.md', 'AGENTS.md', 'wiki/README.md', 'wiki/AGENTS.md']:
    for i, line in enumerate(open(p, encoding='utf-8'), 1):
        if re.search(r'/Users/[A-Za-z]|/home/[a-z][A-Za-z0-9_-]*/[A-Z]', line):
            print(f"  ✗ {p}:{i}: {line.strip()}")
            hits += 1
if hits == 0:
    print("  ✓ 无硬编码本机路径")
else:
    bad = 1

sys.exit(1 if bad else 0)
PY
[ $? -ne 0 ] && fail=1

echo "== 过程产物 =="
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  # 用仓库 toplevel 而不是当前目录：合并进 monorepo 后本目录变成子目录，
  # 从子目录跑 git ls-files 会漏掉根级 docs/superpowers（可用性回归）。
  top=$(git rev-parse --show-toplevel)
  tracked=$(git -C "$top" ls-files --full-name -- 'docs/superpowers' ':(glob)**/docs/superpowers')
  if [ -n "$tracked" ]; then
    echo "  ✗ docs/superpowers/ 又进了版本控制："
    printf '%s\n' "$tracked" | sed 's/^/     /'
    fail=1
  else
    echo "  ✓ docs/superpowers/ 未入版本控制"
  fi
else
  echo "  - 非 Git 仓库，跳过"
fi

echo
if [ "$fail" -eq 0 ]; then echo "✅ 自检通过"; else echo "❌ 自检未通过，见上方 ✗ 项"; fi
exit "$fail"
