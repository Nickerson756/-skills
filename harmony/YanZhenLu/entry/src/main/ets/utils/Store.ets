// 本地持久化封装（ArkData preferences）——用户数据仅存本机
import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { UIContext } from '@kit.ArkUI';

export class LocalStore {
  private pref: preferences.Preferences | null = null;

  async init(ctx: common.Context, name: string): Promise<void> {
    this.pref = await preferences.getPreferences(ctx, name);
  }

  async save(key: string, value: string): Promise<void> {
    if (!this.pref) { return; }
    await this.pref.put(key, value);
    await this.pref.flush();
  }

  async load(key: string, fallback: string): Promise<string> {
    if (!this.pref) { return fallback; }
    const v = await this.pref.get(key, fallback);
    return typeof v === 'string' ? v : fallback;
  }
}
