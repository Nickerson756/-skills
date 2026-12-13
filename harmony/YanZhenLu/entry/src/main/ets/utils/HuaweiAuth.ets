// 华为账号登录实名认证（Account Kit）
// 依据《生成式人工智能服务管理暂行办法》，在使用 AI 生成能力前完成账号身份认证。
// 认证状态仅记录在本机；authorizationCode / idToken 不落盘、不随应用上传。
import { authentication } from '@kit.AccountKit';
import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';

export class HuaweiAuth {
  private pref: preferences.Preferences | null = null;
  private readonly K_VERIFIED: string = 'hw_auth_verified_v1';

  async init(ctx: common.Context): Promise<void> {
    this.pref = await preferences.getPreferences(ctx, 'absolutevalue_auth');
  }

  async isVerified(): Promise<boolean> {
    if (this.pref === null) { return false; }
    const value: string = await this.pref.get(this.K_VERIFIED, '0') as string;
    return value === '1';
  }

  async signIn(ctx: common.UIAbilityContext): Promise<boolean> {
    try {
      const provider = new authentication.HuaweiIDProvider();
      const request = provider.createAuthorizationWithHuaweiIDRequest();
      request.scopes = ['openid'];
      request.permissions = ['serviceauthcode', 'idtoken'];
      request.forceAuthorization = true;
      const controller = new authentication.AuthenticationController(ctx);
      const response = await controller.executeRequest(request) as authentication.AuthorizationWithHuaweiIDResponse;
      const credential = response.data;
      if (credential === undefined) { return false; }
      const code = credential.authorizationCode;
      if (code === undefined || code.length === 0) { return false; }
      await this.markVerified();
      return true;
    } catch (e) {
      return false;
    }
  }

  async markVerified(): Promise<void> {
    if (this.pref === null) { return; }
    await this.pref.put(this.K_VERIFIED, '1');
    await this.pref.flush();
  }
}
