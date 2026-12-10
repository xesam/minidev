// MP-XPLAT-0004：抖音运行时没有 globalThis / window，读 globalThis.tt 抛 TypeError
// 期望：[CLAIM] MP-XPLAT-0004 PASS {"globalThis":"undefined","window":"undefined","global":"object"}
module.exports = {
  run() {
    const detail = {
      globalThis: typeof globalThis,
      window: typeof window,
      self: typeof self,
      global: typeof global,
      tt: typeof tt
    }

    let propertyReadThrows = false
    try {
      // eslint-disable-next-line no-unused-expressions
      globalThis.tt
    } catch (e) {
      propertyReadThrows = e instanceof TypeError
    }

    const pass =
      detail.globalThis === 'undefined' &&
      detail.window === 'undefined' &&
      detail.tt === 'object' &&
      propertyReadThrows

    return { pass, detail }
  }
}
