// 混元 AI 客户端 —— 生产级服务端代理模式
// 说明：应用不内置、也不要求用户填写 API Key。所有 AI 请求统一走官网服务端代理
// https://www.absolutevalue.cn/api/ai/chat，密钥只保存在服务端环境变量，客户端
// 无法接触密钥。这满足应用市场「无需额外配置即可审核 AI 功能」的要求。
import { http } from '@kit.NetworkKit';
import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';

export interface AiConfig {
  baseUrl: string;
  model: string;
  apiKey: string;
}

export interface ChatMessage {
  role: string;
  content: string;
}

interface CompletionResponse {
  content: string;
  model: string;
}

export class Hy4Client {
  private pref: preferences.Preferences | null = null;
  private readonly K_CONFIG: string = 'ai_config_v1';
  // 服务端代理地址（生产）——应用市场审核员无需配置任何 Key 即可测试 AI 功能
  private readonly PROXY_URL: string = 'https://www.absolutevalue.cn/api/ai/chat';
  private appId: string = 'mingbiaochi';

  constructor(appId?: string) {
    if (appId !== undefined && appId.length > 0) {
      this.appId = appId;
    }
  }

  async init(ctx: common.Context): Promise<void> {
    this.pref = await preferences.getPreferences(ctx, 'absolutevalue_ai_config');
  }

  async load(): Promise<AiConfig> {
    const fallback: AiConfig = {
      baseUrl: this.PROXY_URL,
      model: 'hy4(服务端代理)',
      apiKey: ''
    };
    if (this.pref === null) { return fallback; }
    const raw: string = await this.pref.get(this.K_CONFIG, '') as string;
    if (raw.length === 0) { return fallback; }
    try {
      const obj = JSON.parse(raw) as AiConfig;
      return {
        baseUrl: obj.baseUrl.length > 0 ? obj.baseUrl : fallback.baseUrl,
        model: obj.model.length > 0 ? obj.model : fallback.model,
        apiKey: ''
      };
    } catch (e) {
      return fallback;
    }
  }

  async save(cfg: AiConfig): Promise<void> {
    if (this.pref === null) { return; }
    // 代理模式下不再保存任何密钥
    await this.pref.put(this.K_CONFIG, JSON.stringify({
      baseUrl: cfg.baseUrl, model: cfg.model, apiKey: ''
    }));
    await this.pref.flush();
  }

  // 代理模式恒为可用（服务端已配置密钥），AI 功能开箱即用
  async configured(): Promise<boolean> {
    return true;
  }

  async ask(messages: ChatMessage[]): Promise<string> {
    const request = http.createHttp();
    try {
      const response = await request.request(this.PROXY_URL, {
        method: http.RequestMethod.POST,
        header: { 'Content-Type': 'application/json' },
        extraData: JSON.stringify({
          app: this.appId,
          messages: messages.filter((m: ChatMessage) => m.content.length > 0).slice(-6)
        }),
        connectTimeout: 15000,
        readTimeout: 70000
      });
      if (response.responseCode !== 200) {
        return Promise.reject(new Error('HTTP_' + response.responseCode));
      }
      const raw: string = typeof response.result === 'string' ? response.result as string : '';
      if (raw.length === 0) { return Promise.reject(new Error('EMPTY_RESPONSE')); }
      const parsed = JSON.parse(raw) as CompletionResponse;
      if (parsed.content !== undefined && parsed.content.length > 0) {
        return parsed.content;
      }
      return Promise.reject(new Error('EMPTY_RESPONSE'));
    } finally {
      request.destroy();
    }
  }
}
