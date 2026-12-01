import { Coupon } from '../model/Coupon';

/**
 * 优惠券服务（成员D：优惠券入口）。
 *
 * 存储约定：AppStorage 里只保存“已领取的券 id 数组”的 JSON 字符串，
 * 券面信息仍然来自本文件的静态列表，避免把展示字段重复落盘。
 *
 * 注：COUPON_KEY 暂未放进 AppConstants，因为该文件由组长维护；
 * 与 CouponView 中 @StorageLink('couponIds') 的字符串必须保持一致。
 */
export const COUPON_KEY: string = 'couponIds';

export class CouponService {
  /** 可领取的券列表（Mock），后续接后端时只替换本方法 */
  static getAll(): Coupon[] {
    return [
      new Coupon(1, '新人专享券', 50, 499, '全场通用', '2026-12-31'),
      new Coupon(2, '数码专享券', 100, 1999, '手机 / 电脑 / 平板', '2026-12-31'),
      new Coupon(3, '穿戴配件券', 30, 299, '穿戴 / 配件品类', '2027-01-31'),
      new Coupon(4, '无门槛体验券', 10, 0, '全场通用', '2026-12-15')
    ];
  }

  static getClaimedIds(): number[] {
    const raw: string = AppStorage.get<string>(COUPON_KEY) ?? '[]';
    try {
      return JSON.parse(raw) as number[];
    } catch (error) {
      return [];
    }
  }

  static isClaimed(couponId: number): boolean {
    return CouponService.getClaimedIds().indexOf(couponId) >= 0;
  }

  /** 领券。已领过返回 false，便于页面提示 */
  static claim(couponId: number): boolean {
    const ids: number[] = CouponService.getClaimedIds();
    if (ids.indexOf(couponId) >= 0) {
      return false;
    }
    ids.push(couponId);
    AppStorage.setOrCreate<string>(COUPON_KEY, JSON.stringify(ids));
    return true;
  }

  /** 我的券包，按领取顺序倒序展示 */
  static getMyCoupons(): Coupon[] {
    const ids: number[] = CouponService.getClaimedIds();
    const all: Coupon[] = CouponService.getAll();
    const result: Coupon[] = [];
    for (let i = ids.length - 1; i >= 0; i--) {
      const found: Coupon | undefined = all.find((item: Coupon) => item.id === ids[i]);
      if (found !== undefined) {
        result.push(found);
      }
    }
    return result;
  }

  static count(): number {
    return CouponService.getClaimedIds().length;
  }

  /**
   * 计算订单可用的最大抵扣金额，供结算页（成员C）调用：
   * 先筛掉未达门槛的券，再取面额最大的一张。
   * 结算页只需展示 bestDiscount(合计)，不影响当前主流程。
   */
  static bestDiscount(total: number): number {
    const coupons: Coupon[] = CouponService.getMyCoupons();
    let best: number = 0;
    for (let i = 0; i < coupons.length; i++) {
      if (total >= coupons[i].threshold && coupons[i].amount > best) {
        best = coupons[i].amount;
      }
    }
    return Math.min(best, total);
  }
}
