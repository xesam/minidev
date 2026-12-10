// {{name}}
//
// 最小源码样例：标准 ESM（import/export），由 tsdown 构建成双格式产物。
// 详见 references/build.md。
//
// 运行时依赖（package.json 的 dependencies）会被 tsdown 内联进产物，
// 所以这里可以 import 第三方包而无需让小程序消费者自行安装。

export function hello(name) {
    return `hello, ${name}`;
}

export default {
    hello
};
