#!/usr/bin/env bash
# 覆盖矩阵：域 × 平台 的 claim 数，并标出空缺（用于决定"该不该补"，而不是拍脑袋）
# 用法：bash tools/coverage.sh
set -uo pipefail
ROOT=$(cd -P "$(dirname "$0")/.." && pwd)
cd "$ROOT" || exit 1

exec python3 - <<'PY'
import datetime, glob, os, re

DOMAINS = ['xplat', 'view', 'comp', 'ops', 'pitfall']
PLATFORMS = ['wx', 'my', 'tt', 'ios', 'android', 'devtools']
CONF = ['official-quoted', 'official+verified', 'field-verified', 'inferred']
THRESHOLD = {'official-quoted': 180, 'official+verified': 180, 'field-verified': 120, 'inferred': 90}
TODAY = datetime.date.today()

claims = []
for p in sorted(glob.glob('wiki/claims/*/*.md')):
    t = open(p, encoding='utf-8').read()
    m = re.match(r'^---\n(.*?)\n---\n', t, re.S)
    if not m:
        continue
    fm = {}
    for line in m.group(1).splitlines():
        if line[:1].isspace() or ':' not in line:
            continue
        k, v = line.split(':', 1)
        fm[k.strip()] = v.split(' #')[0].strip()
    plats = [x.strip() for x in fm.get('platforms', '').strip('[]').split(',') if x.strip()]
    domain = p.split('/')[1]
    claims.append(dict(domain=domain, plats=plats, fm=fm, path=p))

count = {(d, p): 0 for d in DOMAINS for p in PLATFORMS}
for c in claims:
    for p in c['plats']:
        if p in PLATFORMS and c['domain'] in DOMAINS:
            count[(c['domain'], p)] += 1

w = max(len(d) for d in DOMAINS) + 2
print(f"{'域':<{w}}" + ''.join(f'{p:>10}' for p in PLATFORMS) + f"{'合计':>8}")
for d in DOMAINS:
    row = sum(1 for c in claims if c['domain'] == d)
    cells = ''.join(f'{count[(d, p)] or "·":>10}' for p in PLATFORMS)
    print(f"{d:<{w}}{cells}{row:>8}")
tot = {p: sum(1 for c in claims if p in c['plats']) for p in PLATFORMS}
print(f"{'合计':<{w}}" + ''.join(f'{tot[p]:>10}' for p in PLATFORMS) + f"{len(claims):>8}")
print("（行尾 = 该域 claim 数；列底 = 覆盖该端的 claim 数；格子 = 域×端命中次数）")

print("\n空缺（三端 × 域，仅列主平台 wx/my/tt）：")
gaps = [(d, p) for d in DOMAINS for p in ['wx', 'my', 'tt'] if count[(d, p)] == 0]
if gaps:
    for d, p in gaps:
        print(f"  · {d} × {p}")
else:
    print("  （无）")

conf = {k: 0 for k in CONF}
stale = 0
for c in claims:
    f = c['fm']
    if f.get('confidence') in conf:
        conf[f['confidence']] += 1
    try:
        age = (TODAY - datetime.date.fromisoformat(f.get('verified_at', ''))).days
        if age > THRESHOLD.get(f.get('confidence'), 180):
            stale += 1
    except ValueError:
        pass

fixture = sum(1 for c in claims if c['fm'].get('repro', '').startswith('fixtures/'))
manual = len(claims) - fixture

print("\n可信度：" + " · ".join(f"{k} {v}" for k, v in conf.items()))
print(f"复测方式：fixture {fixture} · manual {manual}")
print(f"过期：{stale} 条（阈值 official 180 / field 120 / inferred 90）")
PY
