/// <reference types="miniprogram-api-typings" />

export interface {{ComponentPascal}}Properties {
    /** 控制显示与隐藏 */
    visible: boolean;
    /** 是否显示蒙层，默认 true */
    mask: boolean;
}

/** bindtapMask 事件对象 */
export interface {{ComponentPascal}}TapMaskEvent extends WechatMiniprogram.CustomEvent {
    detail: {};
}

/** 共享基座工厂，供 JS 消费者二次封装 */
export function _Component(opts: Record<string, any>): void;
