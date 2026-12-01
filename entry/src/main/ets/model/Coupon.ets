/**
 * 优惠券模型（成员D：优惠券入口）。
 * 只描述券面信息，不涉及结算金额计算；抵扣规则见 CouponService.bestDiscount。
 */
export class Coupon {
  id: number = 0;
  /** 券名称，如“新人专享券” */
  title: string = '';
  /** 面额（元） */
  amount: number = 0;
  /** 使用门槛（元），0 表示无门槛 */
  threshold: number = 0;
  /** 适用范围说明 */
  scope: string = '';
  /** 有效期截止日，展示用字符串 */
  validUntil: string = '';

  constructor(id: number, title: string, amount: number, threshold: number, scope: string, validUntil: string) {
    this.id = id;
    this.title = title;
    this.amount = amount;
    this.threshold = threshold;
    this.scope = scope;
    this.validUntil = validUntil;
  }
}
