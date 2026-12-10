import { writeFileSync } from 'node:fs';
import { defineConfig } from 'tsdown';

// tsdown 默认 bundle（内联 dependencies），peerDependencies 默认保持 external。
// platform: 'neutral' —— 不引入 Node 专属全局，让产物在小程序与 Node 都能跑。
// target 显式 es2015 —— 不依赖自动推断（见 npm-publish-config「target 被 engines.node 接管」坑）。
// 详见 references/build.md
export default defineConfig([
    {
        entry: ['src/index.js'],
        format: 'cjs',
        outDir: 'dist/cjs',
        target: 'es2015',
        platform: 'neutral',
        sourcemap: true,
        outExtensions: () => ({ js: '.js' }),
        onSuccess() {
            writeFileSync('dist/cjs/package.json', JSON.stringify({ type: 'commonjs' }, null, 2));
        }
    },
    {
        entry: ['src/index.js'],
        format: 'esm',
        outDir: 'dist/esm',
        target: 'es2015',
        platform: 'neutral',
        sourcemap: true,
        outExtensions: () => ({ js: '.js' }),
        onSuccess() {
            writeFileSync('dist/esm/package.json', JSON.stringify({ type: 'module' }, null, 2));
        }
    }
]);
