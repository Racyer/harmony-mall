import { AppConstants } from '../common/constants/AppConstants';
import { Coupon } from '../model/Coupon';

/**
 * 优惠券服务（成员D：优惠券入口）。
 *
 * 存储约定：AppStorage 里只保存“已领取的券 id 数组”的 JSON 字符串，
 * 券面信息仍然来自本文件的静态列表，避免把展示字段重复落盘。
 * 存储 key 统一取自 AppConstants.COUPON_KEY，与 CouponView 中 @StorageLink 的字面量保持一致。
 */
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

  static getById(couponId: number): Coupon | undefined {
    const all: Coupon[] = CouponService.getAll();
    for (let i = 0; i < all.length; i++) {
      if (all[i].id === couponId) {
        return all[i];
      }
    }
    return undefined;
  }

  /** 当天日期（YYYY-MM-DD），用于券有效期判断 */
  private static todayYmd(): string {
    const now: Date = new Date();
    const month: string = (now.getMonth() + 1).toString().padStart(2, '0');
    const day: string = now.getDate().toString().padStart(2, '0');
    return `${now.getFullYear()}-${month}-${day}`;
  }

  /** 券面有效期只精确到天，过期券不再展示、领取与抵扣 */
  static isExpired(coupon: Coupon): boolean {
    if (coupon.validUntil.length < 10) {
      return false;
    }
    return coupon.validUntil.substring(0, 10) < CouponService.todayYmd();
  }

  static getClaimedIds(): number[] {
    const raw: string = AppStorage.get<string>(AppConstants.COUPON_KEY) ?? '[]';
    try {
      return JSON.parse(raw) as number[];
    } catch (error) {
      return [];
    }
  }

  static isClaimed(couponId: number): boolean {
    return CouponService.getClaimedIds().indexOf(couponId) >= 0;
  }

  /** 领券。已领过、券不存在或已过期返回 false，便于页面提示 */
  static claim(couponId: number): boolean {
    const target: Coupon | undefined = CouponService.getById(couponId);
    if (target === undefined || CouponService.isExpired(target)) {
      return false;
    }
    const ids: number[] = CouponService.getClaimedIds();
    if (ids.indexOf(couponId) >= 0) {
      return false;
    }
    ids.push(couponId);
    AppStorage.setOrCreate<string>(AppConstants.COUPON_KEY, JSON.stringify(ids));
    return true;
  }

  /** 我的券包（仅未过期），按领取顺序倒序展示 */
  static getMyCoupons(): Coupon[] {
    const ids: number[] = CouponService.getClaimedIds();
    const result: Coupon[] = [];
    for (let i = ids.length - 1; i >= 0; i--) {
      const found: Coupon | undefined = CouponService.getById(ids[i]);
      if (found !== undefined && !CouponService.isExpired(found)) {
        result.push(found);
      }
    }
    return result;
  }

  /** 可用券数量（已过期的不计入，避免“N 张可用”虚高） */
  static count(): number {
    return CouponService.getMyCoupons().length;
  }

  /** 选中当前订单可用、面额最大的一张券 */
  static bestCoupon(total: number): Coupon | undefined {
    const coupons: Coupon[] = CouponService.getMyCoupons();
    let best: Coupon | undefined = undefined;
    for (let i = 0; i < coupons.length; i++) {
      if (total >= coupons[i].threshold) {
        if (best === undefined || coupons[i].amount > best.amount) {
          best = coupons[i];
        }
      }
    }
    return best;
  }

  /**
   * 计算订单可用抵扣金额，供结算页调用：
   * 先筛掉未达门槛的券，再取面额最大的一张，且不超过订单金额。
   */
  static bestDiscount(total: number): number {
    const coupon: Coupon | undefined = CouponService.bestCoupon(total);
    if (coupon === undefined) {
      return 0;
    }
    return Math.min(coupon.amount, total);
  }
}
