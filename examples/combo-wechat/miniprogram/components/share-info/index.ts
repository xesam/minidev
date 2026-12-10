// share-info 组件：在页面上直观展示
//   1) 当前页分享约定（$_name）—— 唯一的 data 分享约定字段
//   2) 该页面 onLoad 实际接收到的参数
// 分享的动态内容（title / params）由页面 onShareAppMessage 返回、经 hook 处理，
// 不在 data 中，故本组件不再展示"配置字段 / 生成的链接"——那是运行时行为，不是 data 配置。
//
// 这是一个普通自定义组件（非页面），不需要分享兜底，故用全局 Component。
type Entry = { k: string; v: string };

function toEntries(obj: Record<string, any> | undefined): Entry[] {
    return Object.keys(obj || {}).map((k) => ({ k, v: String(obj && obj[k]) }));
}

Component({
    properties: {
        name: { type: String, value: '' },       // data.$_name
        query: { type: Object, value: {} }        // onLoad options
    },
    data: {
        queryEntries: [] as Entry[]
    },
    observers: {
        'query'(query: Record<string, any>) {
            this.setData({ queryEntries: toEntries(query) });
        }
    },
    methods: {}
});
