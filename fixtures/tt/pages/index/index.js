// 三端最小壳：不写业务，只跑 cases/ 里登记过的 claim 断言。
// 输出格式：[CLAIM] <id> PASS|FAIL {detail}
const CASES = require('../../cases/index')

Page({
  onLoad() {
    Object.keys(CASES).forEach((id) => {
      const c = CASES[id]
      Promise.resolve()
        .then(() => c.run())
        .then((r) => {
          console.log('[CLAIM]', id, r && r.pass ? 'PASS' : 'FAIL', JSON.stringify((r && r.detail) || {}))
        })
        .catch((e) => {
          console.log('[CLAIM]', id, 'ERROR', (e && e.message) || String(e))
        })
    })
  }
})
