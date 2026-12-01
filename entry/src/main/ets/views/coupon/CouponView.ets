import { window } from '@kit.ArkUI';
import { Coupon } from '../../model/Coupon';
import { CouponService } from '../../service/CouponService';
import { AppTheme } from '../../common/theme/AppTheme';
import { ToastUtil } from '../../common/utils/ToastUtil';

/**
 * 领券中心（成员D：优惠券入口）。
 *
 * 不注册独立路由，而是以全屏浮层（bindContentCover）的形式挂在首页和个人中心上，
 * 这样新增本模块不需要改动 RouteConstants / main_pages.json 等共享文件。
 * 上区是「我的券包」，下区是可领取的全部券；领取状态存在 AppStorage，
 * 由 @Watch 驱动重绘，关闭浮层回到个人中心时券包数量同步更新。
 */
@Component
export struct CouponView {
  /** 关闭回调，由宿主（首页 / 个人中心）负责把自己置为 false */
  onClose: () => void = () => {
  };
  /** 与 AppConstants.COUPON_KEY 保持一致；@StorageLink 只接受字面量 key */
  @StorageLink('couponIds') @Watch('syncCoupons') claimedJson: string = '[]';
  @State all: Coupon[] = [];
  @State myCoupons: Coupon[] = [];
  /** bindContentCover 是覆盖整个窗口的浮层，内容从 y=0 起绘，需自行避让状态栏与底部手势条 */
  @State topInset: number = 0;
  @State bottomInset: number = 0;

  aboutToAppear(): void {
    this.all = CouponService.getAll();
    this.syncCoupons();
    this.applySafeArea();
  }

  /**
   * 读取系统状态栏与底部导航条高度。
   * 取不到时保持 0，退化为原来的全屏铺满，不影响功能。
   */
  private applySafeArea(): void {
    try {
      const ctx: UIContext = this.getUIContext();
      window.getLastWindow(ctx.getHostContext()).then((win: window.Window) => {
        const statusArea: window.AvoidArea = win.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM);
        this.topInset = ctx.px2vp(statusArea.topRect.height);
        const indicatorArea: window.AvoidArea =
          win.getWindowAvoidArea(window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR);
        this.bottomInset = ctx.px2vp(indicatorArea.bottomRect.height);
      }).catch(() => {
        this.topInset = 0;
        this.bottomInset = 0;
      });
    } catch (err) {
      this.topInset = 0;
      this.bottomInset = 0;
    }
  }

  syncCoupons(): void {
    this.myCoupons = CouponService.getMyCoupons();
  }

  private isClaimed(couponId: number): boolean {
    return CouponService.isClaimed(couponId);
  }

  private onClaim(coupon: Coupon): void {
    if (CouponService.isExpired(coupon)) {
      ToastUtil.show('这张券已过期');
      return;
    }
    if (!CouponService.claim(coupon.id)) {
      ToastUtil.show('这张券已经在你的券包里了');
      return;
    }
    ToastUtil.show(`已领取「${coupon.title}」`);
  }

  @Builder
  Header() {
    Stack({ alignContent: Alignment.Center }) {
      Text('领券中心')
        .fontSize(17)
        .fontWeight(FontWeight.Medium)
        .fontColor(AppTheme.TEXT_PRIMARY)

      Row() {
        Text('‹')
          .fontSize(34)
          .fontColor(AppTheme.TEXT_PRIMARY)
          .width(48)
          .height(48)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            this.onClose();
          })

        Blank()
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height(52 + this.topInset)
    .padding({ top: this.topInset })
    .backgroundColor(Color.White)
  }

  @Builder
  Summary() {
    Row() {
      Column() {
        Text(`已领 ${this.myCoupons.length} 张`)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppTheme.PRIMARY_DARK)
        Text('优惠券可在结算时抵扣，单笔订单限用一张')
          .fontSize(10)
          .fontColor(AppTheme.TEXT_SECONDARY)
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)

      Blank()

      Text('🎟️')
        .fontSize(30)
    }
    .width('100%')
    .padding(14)
    .backgroundColor(AppTheme.PRIMARY_LIGHT)
    .borderRadius(AppTheme.RADIUS_CARD)
  }

  @Builder
  CouponCard(coupon: Coupon, claimed: boolean, expired: boolean) {
    Row() {
      Column() {
        Row() {
          Text('¥')
            .fontSize(12)
            .fontColor((claimed || expired) ? AppTheme.TEXT_TERTIARY : AppTheme.DANGER)
            .margin({ top: 6 })
          Text(coupon.amount.toString())
            .fontSize(26)
            .fontWeight(FontWeight.Bold)
            .fontColor((claimed || expired) ? AppTheme.TEXT_TERTIARY : AppTheme.DANGER)
        }
        .alignItems(VerticalAlign.Top)

        Text(coupon.threshold > 0 ? `满${coupon.threshold}可用` : '无门槛')
          .fontSize(9)
          .fontColor(AppTheme.TEXT_TERTIARY)
      }
      .width(92)
      .height('100%')
      .justifyContent(FlexAlign.Center)

      Column() {
        Text(coupon.title)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppTheme.TEXT_PRIMARY)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text(coupon.scope)
          .fontSize(10)
          .fontColor(AppTheme.TEXT_SECONDARY)
          .margin({ top: 4 })

        Text(`有效期至 ${coupon.validUntil}`)
          .fontSize(9)
          .fontColor(AppTheme.TEXT_TERTIARY)
          .margin({ top: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 12, right: 8 })

      Button(expired ? '已过期' : (claimed ? '已领取' : '立即领取'))
        .height(30)
        .fontSize(12)
        .fontColor((claimed || expired) ? AppTheme.TEXT_TERTIARY : Color.White)
        .backgroundColor((claimed || expired) ? AppTheme.BG_PAGE : AppTheme.PRIMARY)
        .borderRadius(AppTheme.RADIUS_PILL)
        .padding({ left: 14, right: 14 })
        .margin({ right: 12 })
        .onClick(() => {
          if (!claimed && !expired) {
            this.onClaim(coupon);
          }
        })
    }
    .width('100%')
    .height(92)
    .backgroundColor(Color.White)
    .borderRadius(AppTheme.RADIUS_CARD)
  }

  @Builder
  SectionTitle(title: string) {
    Text(title)
      .fontSize(13)
      .fontWeight(FontWeight.Medium)
      .fontColor(AppTheme.TEXT_PRIMARY)
      .width('100%')
      .margin({ top: 16, bottom: 8 })
  }

  build() {
    Column() {
      this.Header()

      Scroll() {
        Column() {
          this.Summary()

          if (this.myCoupons.length > 0) {
            this.SectionTitle('我的券包')

            ForEach(this.myCoupons, (coupon: Coupon) => {
              Column() {
                this.CouponCard(coupon, true, false)
              }
              .margin({ bottom: 10 })
            }, (coupon: Coupon) => `mine_${coupon.id}`)
          }

          this.SectionTitle('可领取优惠券')

          ForEach(this.all, (coupon: Coupon) => {
            Column() {
              this.CouponCard(coupon, this.isClaimed(coupon.id), CouponService.isExpired(coupon))
            }
            .margin({ bottom: 10 })
          }, (coupon: Coupon) => `${coupon.id}_${this.isClaimed(coupon.id)}_${CouponService.isExpired(coupon)}`)
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 16 + this.bottomInset })
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppTheme.BG_PAGE)
  }
}
