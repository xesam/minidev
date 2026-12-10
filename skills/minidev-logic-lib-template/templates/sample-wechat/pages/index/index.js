const Lib = require('{{name}}');

Page({
    data: {
        msg: ''
    },
    onLoad() {
        this.setData({ msg: Lib.hello('wechat') });
    }
});
