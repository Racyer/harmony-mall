import { AppTheme } from '../common/theme/AppTheme';
import { AuthService } from '../service/AuthService';
import { AppConstants } from '../common/constants/AppConstants';
import { RouterUtil } from '../common/utils/RouterUtil';
import { ToastUtil } from '../common/utils/ToastUtil';
import { PageHeader } from '../components/PageHeader';

/**
 * 登录 / 注册页。
 * 两个模式共用同一页面，通过 isRegister 切换，不新增路由，
 * 因此不需要改动 main_pages.json 与 RouteConstants 等共享文件。
 */
@Entry
@Component
struct LoginPage {
  @State account: string = AppConstants.DEMO_ACCOUNT;
  @State password: string = AppConstants.DEMO_PASSWORD;
  @State confirmPassword: string = '';
  @State errorMessage: string = '';
  @State isRegister: boolean = false;

  /** 登录与注册共用一个提交入口 */
  private doSubmit(): void {
    if (this.isRegister) {
      const error: string = AuthService.register(this.account, this.password, this.confirmPassword);
      if (error.length > 0) {
        this.errorMessage = error;
        return;
      }
      // 注册成功后直接登录，少一次操作
      AuthService.login(this.account, this.password);
      this.errorMessage = '';
      ToastUtil.show('注册成功，已自动登录');
      RouterUtil.back();
      return;
    }

    if (AuthService.login(this.account, this.password)) {
      this.errorMessage = '';
      ToastUtil.show('登录成功');
      RouterUtil.back();
    } else {
      this.errorMessage = this.account.trim() === AppConstants.DEMO_ACCOUNT
        ? '密码不正确（演示账号为 123456）'
        : '账号或密码不正确（密码至少 6 位）';
    }
  }

  /** 切换模式时清空输入，避免带着上一模式的账号去注册 */
  private switchMode(register: boolean): void {
    this.isRegister = register;
    this.errorMessage = '';
    this.confirmPassword = '';
    if (register) {
      this.account = '';
      this.password = '';
    } else {
      this.account = AppConstants.DEMO_ACCOUNT;
      this.password = AppConstants.DEMO_PASSWORD;
    }
  }

  build() {
    Column() {
      PageHeader({ title: this.isRegister ? '注册账号' : '登录' })

      Column() {
        Text(this.isRegister ? '创建新账号' : '欢迎回来')
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppTheme.TEXT_PRIMARY)
          .width('100%')

        Text(this.isRegister ? '注册后即可同步购物车、订单与收藏' : '登录后即可同步购物车、订单与收藏')
          .fontSize(12)
          .fontColor(AppTheme.TEXT_SECONDARY)
          .width('100%')
          .margin({ top: 6, bottom: 28 })

        Text('账号')
          .fontSize(12)
          .fontColor(AppTheme.TEXT_SECONDARY)
          .width('100%')
          .margin({ bottom: 6 })

        TextInput({
          text: $$this.account,
          placeholder: this.isRegister ? '3-20 个字符，可用手机号' : '手机号 / 用户名'
        })
          .width('100%')
          .height(48)
          .backgroundColor(AppTheme.BG_PAGE)
          .borderRadius(12)
          .padding({ left: 14, right: 14 })
          .maxLength(20)
          .onChange((value: string) => {
            this.account = value;
          })

        Text('密码')
          .fontSize(12)
          .fontColor(AppTheme.TEXT_SECONDARY)
          .width('100%')
          .margin({ top: 16, bottom: 6 })

        TextInput({ text: $$this.password, placeholder: this.isRegister ? '至少 6 位' : '请输入密码' })
          .type(InputType.Password)
          .width('100%')
          .height(48)
          .backgroundColor(AppTheme.BG_PAGE)
          .borderRadius(12)
          .padding({ left: 14, right: 14 })
          .onChange((value: string) => {
            this.password = value;
          })

        if (this.isRegister) {
          Text('确认密码')
            .fontSize(12)
            .fontColor(AppTheme.TEXT_SECONDARY)
            .width('100%')
            .margin({ top: 16, bottom: 6 })

          TextInput({ text: $$this.confirmPassword, placeholder: '再输入一次密码' })
            .type(InputType.Password)
            .width('100%')
            .height(48)
            .backgroundColor(AppTheme.BG_PAGE)
            .borderRadius(12)
            .padding({ left: 14, right: 14 })
            .onChange((value: string) => {
              this.confirmPassword = value;
            })
        }

        if (this.errorMessage.length > 0) {
          Text(this.errorMessage)
            .fontSize(11)
            .fontColor(AppTheme.DANGER)
            .width('100%')
            .margin({ top: 8 })
        }

        Button(this.isRegister ? '注册并登录' : '登录')
          .width('100%')
          .height(46)
          .fontSize(15)
          .fontColor(Color.White)
          .backgroundColor(AppTheme.PRIMARY)
          .borderRadius(AppTheme.RADIUS_PILL)
          .margin({ top: 24 })
          .onClick(() => {
            this.doSubmit();
          })

        Row() {
          Text(this.isRegister ? '注册即代表同意《用户协议》' : '演示账号：demo / 123456')
            .fontSize(11)
            .fontColor(AppTheme.TEXT_TERTIARY)
          Blank()
          Text(this.isRegister ? '已有账号？去登录' : '注册账号')
            .fontSize(11)
            .fontColor(AppTheme.PRIMARY)
            .onClick(() => {
              this.switchMode(!this.isRegister);
            })
        }
        .width('100%')
        .margin({ top: 14 })

        Blank()

        Text('登录即代表同意《用户协议》与《隐私政策》')
          .fontSize(10)
          .fontColor(AppTheme.TEXT_TERTIARY)
          .margin({ bottom: 16 })
      }
      .width('100%')
      .layoutWeight(1)
      .padding({ left: 24, right: 24, top: 20 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.White)
  }
}
