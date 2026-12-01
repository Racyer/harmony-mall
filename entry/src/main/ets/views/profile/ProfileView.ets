import { AppTheme } from '../../common/theme/AppTheme';
import { RouteConstants } from '../../common/constants/RouteConstants';
import { RouterUtil } from '../../common/utils/RouterUtil';
import { ToastUtil } from '../../common/utils/ToastUtil';
import { AuthService } from '../../service/AuthService';
import { FavoriteService } from '../../service/FavoriteService';
import { OrderService } from '../../service/OrderService';
import { CouponService } from '../../service/CouponService';
import { CouponView } from '../coupon/CouponView';
import { SettingsView } from '../settings/SettingsView';
import { OrderListParams } from '../../model/Order';

class ProfileMenu {
  icon: string = '';
  title: string = '';
  route: string = '';

  constructor(icon: string, title: string, route: string) {
    this.icon = icon;
    this.title = title;
    this.route = route;
  }
}

@Component
export struct ProfileView {
  @StorageLink('token') token: string = '';
  @StorageLink('userName') userName: string = '';
  @StorageLink('cartCount') cartCount: number = 0;
  /**
   * 收藏、订单、优惠券可能在别的页面被改动。这三个 @StorageLink 不直接参与渲染，
   * 只作为变化信号触发 syncStats()，否则个人中心的分栏数字会停在旧值。
   */
  @StorageLink('favoriteIds') @Watch('syncStats') favoriteIdsJson: string = '[]';
  @StorageLink('orders') @Watch('syncStats') ordersJson: string = '[]';
  @StorageLink('couponIds') @Watch('syncStats') couponIdsJson: string = '[]';
  @State favoriteCount: number = 0;
  @State orderCount: number = 0;
  @State couponCount: number = 0;
  /**
   * 全屏浮层统一由一个状态管理：'' 关闭 / 'coupon' 领券中心 / 'settings' 设置。
   * 两个浮层共用一个 bindContentCover，避免多次挂载互相干扰。
   */
  @State activeSheet: string = '';

  private menus: ProfileMenu[] = [
    new ProfileMenu('❤️', '我的收藏', RouteConstants.FAVORITES),
    new ProfileMenu('📍', '收货地址', RouteConstants.ADDRESS),
    new ProfileMenu('🎟️', '优惠券', ''),
    new ProfileMenu('💬', '帮助与客服', ''),
    new ProfileMenu('ℹ️', '关于鸿蒙优选', '')
  ];

  aboutToAppear(): void {
    this.syncStats();
  }

  syncStats(): void {
    this.favoriteCount = FavoriteService.count();
    this.orderCount = OrderService.getOrders().length;
    this.couponCount = CouponService.count();
  }

  private avatarText(): string {
    if (this.token.length === 0) {
      return 'H';
    }
    return this.userName.length > 0 ? this.userName.substring(0, 1) : 'H';
  }

  private openMenu(menu: ProfileMenu): void {
    if (menu.title === '优惠券') {
      this.activeSheet = 'coupon';
      return;
    }
    if (menu.route.length > 0) {
      RouterUtil.push(menu.route);
      return;
    }
    if (menu.title === '关于鸿蒙优选') {
      // 全局 AlertDialog 已废弃，改用 UIContext 上的实例方法
      this.getUIContext().showAlertDialog({
        title: '关于鸿蒙优选',
        message: 'HarmonyOS 电子商城课程大作业\n版本 1.0.0\n技术栈：ArkTS + ArkUI + Stage 模型',
        confirm: {
          value: '知道了',
          action: () => {
          }
        }
      });
      return;
    }
    ToastUtil.show(`${menu.title}模块正在建设中`);
  }

  @Builder
  StatItem(label: string, value: number, action: string) {
    Column() {
      Text(value.toString())
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
      Text(label)
        .fontSize(11)
        .fontColor(AppTheme.TEXT_ON_PRIMARY_SUB)
        .margin({ top: 2 })
    }
    .layoutWeight(1)
    .onClick(() => {
      if (action === 'favorites') {
        RouterUtil.push(RouteConstants.FAVORITES);
      } else if (action === 'orders') {
        RouterUtil.push(RouteConstants.ORDER_LIST);
      } else {
        ToastUtil.show('请通过底部导航进入购物车');
      }
    })
  }

  @Builder
  TopArea() {
    Column() {
      Row() {
        Text(this.avatarText())
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppTheme.PRIMARY)
          .width(60)
          .height(60)
          .textAlign(TextAlign.Center)
          .lineHeight(60)
          .backgroundColor(Color.White)
          .borderRadius(30)

        Column() {
          if (this.token.length === 0) {
            Text('点击登录')
              .fontSize(19)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
              .onClick(() => {
                RouterUtil.push(RouteConstants.LOGIN);
              })
            Text('登录后同步订单、收藏与优惠券')
              .fontSize(11)
              .fontColor(AppTheme.TEXT_ON_PRIMARY_SUB)
              .margin({ top: 4 })
          } else {
            Text(this.userName)
              .fontSize(19)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
            Text('鸿蒙优选会员 · 尊享生态权益')
              .fontSize(11)
              .fontColor(AppTheme.TEXT_ON_PRIMARY_SUB)
              .margin({ top: 4 })
          }
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 12 })

        Blank()

        Text('设置')
          .fontSize(12)
          .fontColor(AppTheme.TEXT_ON_PRIMARY_SUB)
          .onClick(() => {
            this.activeSheet = 'settings';
          })
      }
      .width('100%')

      Row() {
        this.StatItem('收藏', this.favoriteCount, 'favorites')
        this.StatItem('订单', this.orderCount, 'orders')
        this.StatItem('购物车', this.cartCount, 'cart')
      }
      .width('100%')
      .margin({ top: 18 })
    }
    .width('100%')
    .height(178)
    .padding({ left: 20, right: 20, top: 18 })
    .linearGradient({
      angle: 135,
      colors: [[AppTheme.PRIMARY, 0.0], [AppTheme.GRADIENT_END, 1.0]]
    })
  }

  @Builder
  OrderCard() {
    Column() {
      Row() {
        Text('我的订单')
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppTheme.TEXT_PRIMARY)
        Blank()
        Text('全部订单 ›')
          .fontSize(11)
          .fontColor(AppTheme.TEXT_TERTIARY)
          .onClick(() => {
            RouterUtil.push(RouteConstants.ORDER_LIST);
          })
      }
      .width('100%')

      Row() {
        this.OrderStatus('📦', '待发货', '待发货')
        this.OrderStatus('🚚', '待收货', '待收货')
        this.OrderStatus('✅', '已完成', '已完成')
      }
      .width('100%')
      .margin({ top: 16 })
    }
    .width('100%')
    .padding(14)
    .backgroundColor(Color.White)
    .borderRadius(AppTheme.RADIUS_CARD)
  }

  @Builder
  OrderStatus(icon: string, title: string, status: string) {
    Column() {
      Text(icon)
        .fontSize(20)
      Text(title)
        .fontSize(11)
        .fontColor(AppTheme.TEXT_SECONDARY)
        .margin({ top: 4 })
    }
    .layoutWeight(1)
    .onClick(() => {
      RouterUtil.push(RouteConstants.ORDER_LIST, new OrderListParams(status));
    })
  }

  @Builder
  MenuCard() {
    Column() {
      ForEach(this.menus, (menu: ProfileMenu, index: number) => {
        Row() {
          Text(menu.icon)
            .fontSize(17)
            .width(28)
          Text(menu.title)
            .fontSize(14)
            .fontColor(AppTheme.TEXT_PRIMARY)
            .layoutWeight(1)
          if (menu.title === '优惠券' && this.couponCount > 0) {
            Text(`${this.couponCount} 张可用`)
              .fontSize(11)
              .fontColor(AppTheme.DANGER)
              .margin({ right: 4 })
          }
          Text('›')
            .fontSize(20)
            .fontColor(AppTheme.TEXT_TERTIARY)
        }
        .width('100%')
        .height(50)
        .padding({ left: 14, right: 14 })
        .onClick(() => {
          this.openMenu(menu);
        })

        if (index < this.menus.length - 1) {
          Divider()
            .strokeWidth(0.5)
            .color(AppTheme.BORDER)
            .margin({ left: 42, right: 14 })
        }
      }, (menu: ProfileMenu) => menu.title)
    }
    .width('100%')
    .backgroundColor(Color.White)
    .borderRadius(AppTheme.RADIUS_CARD)
  }

  @Builder
  OverlaySheet() {
    if (this.activeSheet === 'coupon') {
      CouponView({
        onClose: () => {
          this.activeSheet = '';
        }
      })
    } else {
      SettingsView({
        onClose: () => {
          this.activeSheet = '';
        }
      })
    }
  }

  build() {
    Column() {
      this.TopArea()

      Column() {
        this.OrderCard()

        Column() {
          this.MenuCard()
        }
        .margin({ top: 12 })

        if (this.token.length > 0) {
          Button('退出登录')
            .width('100%')
            .height(44)
            .fontSize(14)
            .fontColor(AppTheme.DANGER)
            .backgroundColor(Color.White)
            .borderRadius(AppTheme.RADIUS_CARD)
            .margin({ top: 12 })
            .onClick(() => {
              AuthService.logout();
              ToastUtil.show('已退出登录');
            })
        }
      }
      .width('100%')
      .layoutWeight(1)
      .padding({ left: 16, right: 16, top: 12 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppTheme.BG_PAGE)
    .bindContentCover(this.activeSheet.length > 0, this.OverlaySheet(), {
      modalTransition: ModalTransition.DEFAULT,
      onDisappear: () => {
        this.activeSheet = '';
      }
    })
  }
}
