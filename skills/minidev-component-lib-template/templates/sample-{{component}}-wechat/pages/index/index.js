Page({
    data: {
        visible: false
    },
    handleOpen() {
        this.setData({ visible: true });
    },
    handleClose() {
        this.setData({ visible: false });
    }
});
