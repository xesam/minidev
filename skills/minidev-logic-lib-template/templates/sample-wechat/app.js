const Lib = require('{{name}}');

App({
    onLaunch() {
        console.log('[sample] onLaunch', Lib.hello('wechat'));
    }
});
