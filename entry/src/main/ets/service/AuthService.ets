import { AppConstants } from '../common/constants/AppConstants';

/** 本地注册的账号。字段与 JSON 结构一一对应，便于持久化。 */
class LocalAccount {
  account: string = '';
  password: string = '';

  constructor(account: string, password: string) {
    this.account = account;
    this.password = password;
  }
}

/** 注册账号表持久化在 AppStorage（EntryAbility 中 persistProp），与券包共用持久化策略。 */
const USERS_KEY: string = AppConstants.LOCAL_ACCOUNTS_KEY;

/**
 * 模拟登录 / 注册服务。
 * - 课程演示账号 demo / 123456 恒定可用；
 * - 通过「注册账号」新建的账号会进入本地账号表，可反复登录；
 * - 接入真实后端时，把 login / register 换成对应接口即可，页面无需改动。
 */
export class AuthService {
  private static getAccounts(): LocalAccount[] {
    const raw: string = AppStorage.get<string>(USERS_KEY) ?? '[]';
    try {
      const list: LocalAccount[] = JSON.parse(raw) as LocalAccount[];
      return list === null || list === undefined ? [] : list;
    } catch (err) {
      return [];
    }
  }

  private static saveAccounts(list: LocalAccount[]): void {
    AppStorage.setOrCreate<string>(USERS_KEY, JSON.stringify(list));
  }

  private static findAccount(name: string): LocalAccount | undefined {
    const list: LocalAccount[] = AuthService.getAccounts();
    for (let i = 0; i < list.length; i++) {
      if (list[i].account === name) {
        return list[i];
      }
    }
    return undefined;
  }

  /**
   * 注册账号。
   * @returns 空字符串表示注册成功；非空则为可直接展示给用户的错误提示
   */
  static register(account: string, password: string, confirm: string): string {
    const name: string = account.trim();
    if (name.length < 3) {
      return '账号至少需要 3 个字符';
    }
    if (name.length > 20) {
      return '账号不能超过 20 个字符';
    }
    if (password.length < 6) {
      return '密码至少需要 6 位';
    }
    if (password !== confirm) {
      return '两次输入的密码不一致';
    }
    if (name === AppConstants.DEMO_ACCOUNT) {
      return '该账号已被系统占用，请换一个';
    }
    if (AuthService.findAccount(name) !== undefined) {
      return '该账号已注册，请直接登录';
    }
    const list: LocalAccount[] = AuthService.getAccounts();
    list.push(new LocalAccount(name, password));
    AuthService.saveAccounts(list);
    return '';
  }

  static login(account: string, password: string): boolean {
    const name: string = account.trim();
    if (name.length === 0 || password.length < 6) {
      return false;
    }
    const local: LocalAccount | undefined = AuthService.findAccount(name);
    if (local !== undefined) {
      // 已注册的账号必须密码匹配
      if (local.password !== password) {
        return false;
      }
    } else if (name === AppConstants.DEMO_ACCOUNT) {
      // 演示账号有固定密码
      if (password !== AppConstants.DEMO_PASSWORD) {
        return false;
      }
    } else {
      // 未注册账号一律拒绝，避免“任意账号 + 任意 6 位密码”绕过校验
      return false;
    }
    const token: string = `mock-token-${Date.now()}`;
    const displayName: string = name === AppConstants.DEMO_ACCOUNT ? '鸿蒙体验官' : name;
    AppStorage.setOrCreate<string>(AppConstants.TOKEN_KEY, token);
    AppStorage.setOrCreate<string>(AppConstants.USER_NAME_KEY, displayName);
    return true;
  }

  static logout(): void {
    AppStorage.setOrCreate<string>(AppConstants.TOKEN_KEY, '');
    AppStorage.setOrCreate<string>(AppConstants.USER_NAME_KEY, '');
  }

  static isLoggedIn(): boolean {
    const token: string = AppStorage.get<string>(AppConstants.TOKEN_KEY) ?? '';
    return token.length > 0;
  }

  static getUserName(): string {
    return AppStorage.get<string>(AppConstants.USER_NAME_KEY) ?? '';
  }
}
