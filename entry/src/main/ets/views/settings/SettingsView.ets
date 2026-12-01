import { window } from '@kit.ArkUI';
import { AppConstants } from '../../common/constants/AppConstants';
import { AppTheme } from '../../common/theme/AppTheme';
import { AuthService } from '../../service/AuthService';
import { ToastUtil } from '../../common/utils/ToastUtil';

/**
 * 设置页（成员D：个人中心）。
 *
 * 与领券中心一致，用全屏浮层挂在个人中心上，不注册独立路由，
 * 因此无需改动 RouteConstants / main_pages.json 等共享文件。
 * 顶部栏读取系统安全区高度，避免被状态栏遮挡。
 */
@Component
export struct SettingsView {
  onClose: () => void = () => {
  };
  @StorageLink('token') token: string = '';
  @StorageLink('userName') userName: string = '';
  /** 消息推送开关，key 与 AppConstants.PUSH_KEY 一致，随 PersistentStorage 跨重启保留 */
  @StorageLink('pushEnabled') pushEnabled: boolean = true;
  @State topInset: number = 0;
  @State bottomInset: number = 0;

  aboutToAppear(): void {
    // 首次进入时补一个初值，避免 @StorageLink 依赖隐式创建；已有值不覆盖
    if (AppStorage.get<boolean>(AppConstants.PUSH_KEY) === undefined) {
      AppStorage.setOrCreate<boolean>(AppConstants.PUSH_KEY, true);
    }
    this.applySafeArea();
  }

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

  private avatarText(): string {
    if (this.token.length === 0) {
      return 'H';
    }
    return this.userName.length > 0 ? this.userName.substring(0, 1) : 'H';
  }

  /** 清除搜索历史，搜索页下次进入即为空列表 */
  private clearHistory(): void {
    AppStorage.setOrCreate<string>(AppConstants.SEARCH_HISTORY_KEY, '[]');
    ToastUtil.show('已清除搜索历史');
  }

  private confirmLogout(): void {
    this.getUIContext().showAlertDialog({
      title: '退出登录',
      message: '退出后购物车与订单仍保留在本机，可随时重新登录。',
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '退出',
        fontColor: AppTheme.DANGER,
        action: () => {
          AuthService.logout();
          this.onClose();
          ToastUtil.show('已退出登录');
        }
      }
    });
  }

  @Builder
  Header() {
    Stack({ alignContent: Alignment.Center }) {
      Text('设置')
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
  AccountCard() {
    Row() {
      Text(this.avatarText())
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
        .width(48)
        .height(48)
        .textAlign(TextAlign.Center)
        .lineHeight(48)
        .backgroundColor(AppTheme.PRIMARY)
        .borderRadius(24)

      Column() {
        Text(this.token.length > 0 ? this.userName : '未登录')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppTheme.TEXT_PRIMARY)
        Text(this.token.length > 0 ? '鸿蒙优选会员' : '登录后可同步数据')
          .fontSize(11)
          .fontColor(AppTheme.TEXT_SECONDARY)
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 12 })

      Blank()

      Text(this.token.length > 0 ? '已登录' : '')
        .fontSize(11)
        .fontColor(AppTheme.SUCCESS)
    }
    .width('100%')
    .padding(14)
    .backgroundColor(Color.White)
    .borderRadius(AppTheme.RADIUS_CARD)
  }

  @Builder
  GroupTitle(title: string) {
    Text(title)
      .fontSize(11)
      .fontColor(AppTheme.TEXT_SECONDARY)
      .width('100%')
      .margin({ top: 16, bottom: 6, left: 4 })
  }

  @Builder
  RowItem(icon: string, title: string, value: string) {
    Row() {
      Text(icon)
        .fontSize(16)
        .width(26)
      Text(title)
        .fontSize(14)
        .fontColor(AppTheme.TEXT_PRIMARY)
        .layoutWeight(1)
      Text(value)
        .fontSize(12)
        .fontColor(AppTheme.TEXT_TERTIARY)
      Text('›')
        .fontSize(18)
        .fontColor(AppTheme.TEXT_TERTIARY)
        .margin({ left: 4 })
    }
    .width('100%')
    .height(50)
    .padding({ left: 14, right: 14 })
  }

  build() {
    Column() {
      this.Header()

      Scroll() {
        Column() {
          this.AccountCard()

          this.GroupTitle('通用')
          Column() {
            Row() {
              Text('🔔')
                .fontSize(16)
                .width(26)
              Text('消息推送')
                .fontSize(14)
                .fontColor(AppTheme.TEXT_PRIMARY)
                .layoutWeight(1)
              Toggle({ type: ToggleType.Switch, isOn: this.pushEnabled })
                .selectedColor(AppTheme.PRIMARY)
                .onChange((isOn: boolean) => {
                  this.pushEnabled = isOn;
                  ToastUtil.show(isOn ? '已开启消息推送' : '已关闭消息推送');
                })
            }
            .width('100%')
            .height(50)
            .padding({ left: 14, right: 14 })

            Divider().strokeWidth(0.5).color(AppTheme.BORDER).margin({ left: 44, right: 14 })

            Column() {
              this.RowItem('🧹', '清除搜索历史', '')
            }
            .onClick(() => {
              this.clearHistory();
            })
          }
          .width('100%')
          .backgroundColor(Color.White)
          .borderRadius(AppTheme.RADIUS_CARD)

          this.GroupTitle('关于')
          Column() {
            this.RowItem('ℹ️', '版本号', '1.0.0')
            Divider().strokeWidth(0.5).color(AppTheme.BORDER).margin({ left: 44, right: 14 })
            this.RowItem('🧩', '技术栈', 'ArkTS + ArkUI')
            Divider().strokeWidth(0.5).color(AppTheme.BORDER).margin({ left: 44, right: 14 })
            this.RowItem('🏫', '项目类型', '课程大作业')
          }
          .width('100%')
          .backgroundColor(Color.White)
          .borderRadius(AppTheme.RADIUS_CARD)

          if (this.token.length > 0) {
            Button('退出登录')
              .width('100%')
              .height(44)
              .fontSize(14)
              .fontColor(AppTheme.DANGER)
              .backgroundColor(Color.White)
              .borderRadius(AppTheme.RADIUS_CARD)
              .margin({ top: 20 })
              .onClick(() => {
                this.confirmLogout();
              })
          }

          Text('鸿蒙优选 · HarmonyOS 生态好物商城')
            .fontSize(10)
            .fontColor(AppTheme.TEXT_TERTIARY)
            .width('100%')
            .textAlign(TextAlign.Center)
            .margin({ top: 20 })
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
