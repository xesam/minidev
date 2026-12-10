// 最小测试样例：直接测 ESM 源码（jest 经 esbuild transform 转 CJS）。
// 若库在模块加载时捕获全局 App/Page/Component，改用 test.md 里的 stub + resetModules 模式。

import { hello } from '../src';

describe('{{name}}', () => {
    test('hello returns a greeting', () => {
        expect(hello('world')).toBe('hello, world');
    });
});
