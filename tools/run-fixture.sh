#!/usr/bin/env bash
# 跑一条夹具 claim：读 claim 的 repro → 打开对应平台 IDE → 执行用例 → 判 PASS/FAIL
# 用法：bash tools/run-fixture.sh <claim-id>
# 已接平台：tt（douyinide，页内断言）、wx（wechatide，外部驱动导航 + evaluate）
set -uo pipefail
ROOT=$(cd -P "$(dirname "$0")/.." && pwd)
cd "$ROOT" || exit 1

id="${1:-}"
[ -z "$id" ] && { echo "用法：bash tools/run-fixture.sh <claim-id>"; exit 2; }

claim=$(ls wiki/claims/*/"$id".md 2>/dev/null | head -1)
[ -z "$claim" ] && { echo "✗ 找不到 claim：$id"; exit 2; }

repro=$(grep -m1 '^repro:' "$claim" | sed 's/^repro:[[:space:]]*//')
case "$repro" in
  fixtures/*) ;;
  *) echo "✗ $id 不是夹具 claim（repro: ${repro}）"; exit 2 ;;
esac

platform=$(echo "$repro" | cut -d/ -f2)
project="$ROOT/fixtures/$platform"
[ -d "$project" ] || { echo "✗ 夹具目录不存在：$project"; exit 2; }

# ---------- 抖音：页内断言 ----------
run_tt() {
  local cli=douyinide client=DeepSeekHarness win line
  command -v "$cli" >/dev/null || { echo "✗ 找不到 $cli"; return 2; }
  "$cli" check-ide-status -c "$client" 2>/dev/null | grep -q '"ideOnline": true' || {
    echo "✗ 抖音开发者工具未在线（先 douyinide start-ide）"; return 2; }
  "$cli" open-project-window -c "$client" --path "$project" --type app >/dev/null || {
    echo "✗ 打开项目失败"; return 2; }
  win=$(python3 - "$project" <<'PY'
import json, subprocess, sys
out = subprocess.run(['douyinide', 'get-project-windows-info', '-c', 'DeepSeekHarness'],
                     capture_output=True, text=True).stdout
try:
    data = json.loads(out)
except Exception:
    sys.exit(0)
for w in data.get('codeWindows', []):
    if w.get('project', {}).get('uri', {}).get('fsPath') == sys.argv[1]:
        print(w.get('id')); break
PY
)
  [ -z "$win" ] && { echo "✗ 找不到项目窗口 ID"; return 2; }
  "$cli" simulator-compile -c "$client" --window-id "$win" >/dev/null || { echo "✗ 编译失败"; return 2; }
  sleep 4
  line=$("$cli" miniapp-get-console-messages -c "$client" --window-id "$win" 2>/dev/null | python3 -c '
import json, sys
raw = sys.stdin.read()
try: data = json.loads(raw)
except Exception: sys.exit(1)
last = ""
for m in data.get("result", []):
    t = m.get("messageText", "")
    if "[CLAIM]" in t and sys.argv[1] in t: last = t
print(last)
' "$id")
  [ -z "$line" ] && { echo "✗ 控制台没抓到 [CLAIM] ${id}（窗口 ${win}）"; return 1; }
  echo "$line"
  printf '%s' "$line" | grep -q ' PASS' && { echo "✅ $id PASS（抖音窗口 ${win}）"; return 0; }
  echo "❌ $id FAIL（抖音窗口 ${win}）"; return 1
}

# ---------- 微信：外部驱动导航 + evaluate 读取日志 ----------
run_wx() {
  local client=DeepSeekHarness case_json="$project/cases/$id.json"
  local status page out logs steps
  [ -f "$case_json" ] || { echo "✗ 缺少用例文件：$case_json"; return 2; }
  command -v wechatide >/dev/null || { echo "✗ 找不到 wechatide"; return 2; }
  status=$(wechatide -c "$client" check_wechatide_status --skill-version 0.4.2 2>/dev/null)
  echo "$status" | grep -q '"loginExpired": false' || {
    echo "✗ 微信开发者工具未登录或未启动（先在工具里登录）"; return 2; }

  # appid 来源优先级：WX_APPID 环境变量 > 本地 project.private.config.json
  if [ -n "${WX_APPID:-}" ]; then
    printf '{\n  "projectname": "minidev-claims-wx",\n  "appid": "%s",\n  "setting": { "urlCheck": false }\n}\n' "$WX_APPID" \
      > "$project/project.private.config.json"
    echo "· 已用 WX_APPID 写入 fixtures/wx/project.private.config.json"
  fi
  [ -f "$project/project.private.config.json" ] || {
    echo "✗ 缺少 fixtures/wx/project.private.config.json"
    echo "  → 设 WX_APPID=<你的小程序 appid> 重跑；没有 appid 可申请测试号："
    echo "    https://mp.weixin.qq.com/wxamp/sandbox?doc=1 （扫码即得，不碰生产账号）"
    return 2; }

  wechatide -c "$client" open_project_window --project "$project" >/dev/null 2>&1 || {
    echo "✗ 打开项目失败（检查 fixtures/wx/project.private.config.json 的 appid）"; return 2; }

  # 预热：新开的窗口需要先有一页在跑，evaluate 才有上下文
  wechatide -c "$client" simulator_open_page --project "$project" --page "$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["open_page"])' "$case_json")" >/dev/null 2>&1
  sleep 3

  # 清空日志 → 打开首页（触发 onLoad/onShow）
  wechatide -c "$client" automation_evaluate --project "$project" \
    --fn-source "function () { getApp().globalData.logs = []; return 'reset'; }" >/dev/null 2>&1 || {
    echo "✗ 重置日志失败"; return 2; }
  page=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["open_page"])' "$case_json")
  wechatide -c "$client" simulator_open_page --project "$project" --page "$page" >/dev/null 2>&1 || {
    echo "✗ 打开页面失败：$page"; return 2; }
  sleep 2

  # 逐步执行用例
  while IFS=$'\t' read -r action arg; do
    case "$action" in
      navigateTo)
        wechatide -c "$client" automation_navigate --project "$project" \
          --action navigateTo --url "$arg" >/dev/null 2>&1 || { echo "✗ navigateTo $arg 失败"; return 2; } ;;
      navigateBack)
        wechatide -c "$client" automation_navigate --project "$project" \
          --action navigateBack --delta "${arg:-1}" >/dev/null 2>&1 || { echo "✗ navigateBack 失败"; return 2; } ;;
      *) echo "✗ 未知步骤：$action"; return 2 ;;
    esac
    sleep 2
  done < <(python3 -c '
import json, sys
for s in json.load(open(sys.argv[1]))["steps"]:
    print(s["action"], s.get("url") or s.get("delta") or "", sep="\t")
' "$case_json")

  logs=$(wechatide -c "$client" automation_evaluate --project "$project" \
    --fn-source "function () { return getApp().globalData.logs; }" 2>/dev/null)
  out=$(python3 - "$case_json" "$logs" <<'PY'
import json, sys
case = json.load(open(sys.argv[1]))
raw = sys.argv[2]
try:
    data = json.loads(raw)
    logs = data["result"]["result"]["result"]
except Exception as e:
    print(f"✗ 解析日志失败：{e}"); sys.exit(2)
expected = case["expected_logs"]
actual = {}
for name in logs:
    actual[name] = actual.get(name, 0) + 1
ok = all(actual.get(k, 0) == v for k, v in expected.items())
print(json.dumps({"logs": logs, "expected": expected, "actual": actual}, ensure_ascii=False))
print("PASS" if ok else "FAIL")
sys.exit(0 if ok else 1)
PY
)
  rc=$?
  printf "%s\n" "$out" | sed '$d'
  if [ "$rc" -eq 0 ]; then echo "✅ $id PASS（微信）"; return 0; fi
  echo "❌ $id FAIL（微信）"; return 1
}

case "$platform" in
  tt) run_tt ;;
  wx) run_wx ;;
  *) echo "✗ 平台 $platform 暂未接自动执行（已接 tt / wx）"; exit 2 ;;
esac
