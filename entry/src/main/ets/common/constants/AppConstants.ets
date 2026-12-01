/**
 * 全局常量。页面、服务、组件统一从这里取值，避免魔法字符串。
 */
export class AppConstants {
  static readonly APP_NAME: string = '鸿蒙优选';
  static readonly APP_SLOGAN: string = 'HarmonyOS 生态好物商城';
  static readonly PAGE_SIZE: number = 6;

  static readonly CART_KEY: string = 'cartItems';
  static readonly CART_COUNT_KEY: string = 'cartCount';
  static readonly TOKEN_KEY: string = 'token';
  static readonly USER_NAME_KEY: string = 'userName';
  static readonly FAVORITES_KEY: string = 'favoriteIds';
  static readonly ORDERS_KEY: string = 'orders';
  static readonly ADDRESS_KEY: string = 'address';
  static readonly SEARCH_HISTORY_KEY: string = 'searchHistory';
  static readonly COUPON_KEY: string = 'couponIds';
  static readonly PUSH_KEY: string = 'pushEnabled';
  static readonly LOCAL_ACCOUNTS_KEY: string = 'localAccounts';

  static readonly DEMO_ACCOUNT: string = 'demo';
  static readonly DEMO_PASSWORD: string = '123456';
  /** 默认地址留空：没有收货人/手机号的地址不允许直接下单，必须走一次地址页 */
  static readonly DEFAULT_ADDRESS: string = '';
}
