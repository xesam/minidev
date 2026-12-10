#!/usr/bin/env bash
# claim 工具：字段校验 / 过期检查 / 夹具存在性 / 生成 wiki/claims/README.md / 打印复测计划
#
# 用法：
#   bash tools/verify.sh            # 校验全部 claim（结构错误 exit 1，过期只告警）
#   bash tools/verify.sh --strict   # 过期也算失败
#   bash tools/verify.sh --index    # 重新生成 wiki/claims/README.md
#   bash tools/verify.sh --run      # 打印每条 claim 的复测方式（不执行）
set -uo pipefail
ROOT=$(cd -P "$(dirname "$0")/.." && pwd)
cd "$ROOT" || exit 1

exec python3 - "$ROOT" "$@" <<'PY'
import datetime, glob, os, re, sys

root, *args = sys.argv[1:]
strict = '--strict' in args
want_index = '--index' in args
want_run = '--run' in args

REQUIRED = ['id', 'kind', 'claim', 'platforms', 'confidence',
            'verified_at', 'repro', 'expires_when']
KINDS = {'difference', 'pitfall', 'constraint', 'correction'}
CONFS = {'official-quoted', 'official+verified', 'field-verified', 'inferred'}
PLATFORMS = {'wx', 'my', 'tt', 'ios', 'android', 'devtools'}
THRESHOLD = {'official-quoted': 180, 'official+verified': 180,
             'field-verified': 120, 'inferred': 90}
TODAY = datetime.date.today()

os.chdir(root)
claims, errors = [], []

for path in sorted(glob.glob('wiki/claims/*/*.md')):
    text = open(path, encoding='utf-8').read()
    m = re.match(r'^---\n(.*?)\n---\n', text, re.S)
    if not m:
        errors.append(f'{path}: 缺少 front-matter')
        continue
    fm = {}
    for line in m.group(1).splitlines():
        if not line.strip() or line[0].isspace():
            continue
        if ':' not in line:
            continue
        k, v = line.split(':', 1)
        fm[k.strip()] = v.split(' #')[0].strip()

    missing = [f for f in REQUIRED if not fm.get(f)]
    if missing:
        errors.append(f'{path}: 缺字段 {", ".join(missing)}')
    if fm.get('kind') and fm['kind'] not in KINDS:
        errors.append(f"{path}: kind 非法（{fm['kind']}）")
    if fm.get('confidence') and fm['confidence'] not in CONFS:
        errors.append(f"{path}: confidence 非法（{fm['confidence']}）")

    plats = [p.strip() for p in fm.get('platforms', '').strip('[]').split(',') if p.strip()]
    for p in plats:
        if p not in PLATFORMS:
            errors.append(f'{path}: platforms 含未知平台 {p}')

    stem = os.path.splitext(os.path.basename(path))[0]
    if fm.get('id') and fm['id'] != stem:
        errors.append(f'{path}: 文件名必须等于 id（{fm["id"]}）')

    repro = fm.get('repro', '')
    mode = 'manual'
    if repro.startswith('fixtures/'):
        mode = 'fixture'
        target = repro.split()[0]
        def exists(t):
            if os.path.isdir(t) or os.path.isfile(t):
                return True
            return any(os.path.isfile(t + ext) for ext in ('.js', '.json', '.ts', '.ttml', '.wxml', '.axml'))
        if not exists(target):
            errors.append(f'{path}: repro 指向的夹具不存在（{target}）')
    elif not repro.startswith('manual:'):
        errors.append(f'{path}: repro 必须是 fixtures/... 或 manual: ...')

    age, stale = None, False
    try:
        verified = datetime.date.fromisoformat(fm.get('verified_at', ''))
        age = (TODAY - verified).days
        limit = THRESHOLD.get(fm.get('confidence'), 180)
        stale = age > limit
    except ValueError:
        errors.append(f'{path}: verified_at 不是 YYYY-MM-DD')

    claims.append(dict(path=path, fm=fm, plats=plats, mode=mode, age=age, stale=stale))

claims.sort(key=lambda c: c['fm'].get('id', ''))

if want_index:
    rows = ['# claims 索引', '',
            '> 由 `tools/verify.sh --index` 生成，**勿手改**；新增 claim 后重跑一次即可。', '',
            '| ID | 平台 | 结论 | 可信度 | 验证时间 | 文件 |',
            '|---|---|---|---|---|---|']
    for c in claims:
        fm = c['fm']
        one = (fm.get('claim') or '').replace('|', '\\|')
        if len(one) > 60:
            one = one[:58] + '…'
        rows.append('| `{id}` | {p} | {c} | {conf} | {v} | [{f}]({f}) |'.format(
            id=fm.get('id', ''), p='/'.join(c['plats']), c=one,
            conf=fm.get('confidence', ''), v=fm.get('verified_at', ''),
            f=c['path'][len('wiki/claims/'):] if c['path'].startswith('wiki/claims/') else c['path']))
    open('wiki/claims/README.md', 'w', encoding='utf-8').write('\n'.join(rows) + '\n')
    print(f'✓ 已生成 wiki/claims/README.md（{len(claims)} 条）\n')

if claims:
    print(f"{'ID':<16}{'平台':<10}{'可信度':<20}{'验证时间':<12}{'天数':>5}  {'复测':<10}状态")
    for c in claims:
        fm = c['fm']
        status = '⚠ 过期' if c['stale'] else 'ok'
        print(f"{fm.get('id',''):<16}{'/'.join(c['plats']):<10}{fm.get('confidence',''):<20}"
              f"{fm.get('verified_at',''):<12}{(c['age'] if c['age'] is not None else 0):>5}  "
              f"{c['mode']:<10}{status}")
else:
    print('（wiki/claims/ 下还没有 claim）')

if want_run:
    print('\n复测计划：')
    for c in claims:
        fm = c['fm']
        repro = fm.get('repro', '')
        if c['mode'] == 'fixture':
            print(f"  {fm.get('id')}: 打开 fixtures/{fm.get('platforms','')[1:-1].split(',')[0].strip()} "
                  f"→ 控制台看 [CLAIM] {fm.get('id')} PASS/FAIL（{repro}）")
        else:
            print(f"  {fm.get('id')}: 手动 —— {repro[len('manual:'):].strip()}")

stale_n = sum(1 for c in claims if c['stale'])
if errors:
    print('\n结构错误：')
    for e in errors:
        print(f'  ✗ {e}')
if stale_n:
    print(f'\n⚠ {stale_n} 条超过软过期阈值（official 180 天 / field 120 天 / inferred 90 天）')

if errors or (strict and stale_n):
    sys.exit(1)
print('\n✅ claim 校验通过' if claims else '\n（无 claim 可校验）')
PY
