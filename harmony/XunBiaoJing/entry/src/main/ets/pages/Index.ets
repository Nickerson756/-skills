// 寻标镜 · 原生应用（ArkTS，无 WebView）
// 产品定位：AI 标讯工作台。发现标讯 → 匹配理由/资格条件 → 关注跟进 → 订阅方案 → 本机持久化。

import { LocalStore } from '../utils/Store';
import { Hy4Client, AiConfig, ChatMessage } from '../utils/Hy4Client';
import { HuaweiAuth } from '../utils/HuaweiAuth';
import { AiExporter } from '../utils/AiExporter';
import { common } from '@kit.AbilityKit';

// ===== AI 功能总开关（上架审核期临时关闭；改 true 即恢复） =====
const AI_ENABLED: boolean = false;

interface Notice {
  id: string;
  title: string;
  region: string;
  budget: string;
  budgetValue: number;
  published: string;
  deadline: string;
  buyer: string;
  method: string;
  match: number;
  category: string;
  status: string;
  summary: string;
  reasons: string[];
  requirements: string[];
  tags: string[];
  saved: boolean;
  state: number; // 0=未关注 1=已关注 2=跟进中
}

interface Subscription {
  id: string;
  keyword: string;
  region: string;
  frequency: string;
  enabled: boolean;
}

@Entry
@Component
struct Index {
  @State activeTab: number = 0;
  @State view: number = 0; // 0=发现 1=详情 2=订阅 3=关注 4=画像
  @State searchText: string = '';
  @State filter: string = 'all';
  @State notices: Notice[] = [];
  @State current: Notice | null = null;
  @State subs: Subscription[] = [];
  @State subKeyword: string = '';
  @State subRegion: string = '广东省';
  @State subFrequency: string = '每日';
  @State business: string = 'AI 软件与系统集成';
  @State regions: string = '东莞、深圳';
  @State minBudget: string = '50';
  @State noticeTitle: string = '';
  @State noticeBuyer: string = '';
  @State noticeRegion: string = '';
  @State noticeBudget: string = '';
  @State noticeDeadline: string = '';
  @State noticeCategory: string = '';
  @State noticeSummary: string = '';
  @State noticeTags: string = '';
  @State noticeRequirements: string = '';
  @State hy4Text: string = '';
  private exporter: AiExporter = new AiExporter();
  @State briefText: string = '';
  @State captureText: string = '扫描仪待命';
  @State toastText: string = '';
  @State showToast: boolean = false;
  @State showPrivacy: boolean = false;
  @State privacyChecked: boolean = false;
  @State aiBusy: boolean = false;
  @State showAuth: boolean = false;
  @State aiCfg: AiConfig = {
    baseUrl: 'https://www.absolutevalue.cn/api/ai/chat',
    model: 'hy4（服务端代理）',
    apiKey: ''
  };

  private store: LocalStore = new LocalStore();
  private ai: Hy4Client = new Hy4Client('xunbiaojing');
  private auth: HuaweiAuth = new HuaweiAuth();
  private readonly K_NOTICES: string = 'xbj_notices_v2';
  private readonly K_SUBS: string = 'xbj_subs_v2';
  private readonly K_PROFILE: string = 'xbj_profile_v2';
  private readonly K_PRIVACY: string = 'privacy_agreed_v1';
  private toastTimer: number = -1;

  // 标讯全部来自用户本机录入/导入，不内置演示数据
  private defaultNotices: Notice[] = [];

  aboutToAppear(): void {
    const app = getContext(this) as common.UIAbilityContext;
    this.store.init(app, 'xunbiaojing_data').then(() => {
      this.store.load(this.K_NOTICES, '[]').then((raw: string) => {
        try {
          const saved = JSON.parse(raw) as Notice[];
          this.notices = saved;
        } catch (e) {
          this.notices = [];
        }
      });
      this.store.load(this.K_SUBS, '[]').then((raw: string) => {
        try {
          const saved = JSON.parse(raw) as Subscription[];
          this.subs = saved.length > 0 ? saved : [
            { id: '1', keyword: '人工智能 / 知识库', region: '东莞市', frequency: '实时', enabled: true },
            { id: '2', keyword: '软件开发 / 系统运维', region: '广东省', frequency: '每日', enabled: true }
          ];
        } catch (e) {
          this.subs = [];
        }
      });
      this.store.load(this.K_PROFILE, '').then((raw: string) => {
        if (raw.length === 0) { return; }
        try {
          const p = JSON.parse(raw) as Subscription;
          this.business = p.keyword;
          this.regions = p.region;
          this.minBudget = p.frequency;
        } catch (e) {}
      });
      this.store.load(this.K_PRIVACY, '0').then((v: string) => {
        this.showPrivacy = (v !== '1');
      });
      this.ai.init(app).then(() => {
        this.ai.load().then((cfg: AiConfig) => { this.aiCfg = cfg; });
      });
      this.auth.init(app);
    });
  }

  aboutToDisappear(): void {
    if (this.toastTimer >= 0) { clearTimeout(this.toastTimer); }
  }

  toast(msg: string): void {
    this.toastText = msg;
    this.showToast = true;
    if (this.toastTimer >= 0) { clearTimeout(this.toastTimer); }
    this.toastTimer = setTimeout(() => { this.showToast = false; }, 2400);
  }

  agreePrivacy(): void {
    if (!this.privacyChecked) {
      this.toast('请先阅读并勾选同意隐私政策与用户协议');
      return;
    }
    this.store.save(this.K_PRIVACY, '1');
    this.showPrivacy = false;
  }

  openPolicy(url: string): void {
    const ctx = getContext(this) as common.UIAbilityContext;
    ctx.startAbility({
      action: 'ohos.want.action.viewData',
      entities: ['entity.system.browsable'],
      uri: url
    });
  }

  persistNotices(): void {
    this.store.save(this.K_NOTICES, JSON.stringify(this.notices));
  }

  persistSubs(): void {
    this.store.save(this.K_SUBS, JSON.stringify(this.subs));
  }

  visibleNotices(): Notice[] {
    const q = this.searchText.trim().toLowerCase();
    return this.notices.filter((n: Notice) => {
      const text = (n.title + n.region + n.category + n.tags.join(' ')).toLowerCase();
      const hitQuery = q.length === 0 || text.indexOf(q) >= 0;
      const hitFilter = this.filter === 'all' ||
        (this.filter === 'high' && n.match >= 88) ||
        (this.filter === 'new' && n.status === '今日新增') ||
        (this.filter === 'closing' && n.status.indexOf('截止') >= 0);
      return hitQuery && hitFilter;
    });
  }

  savedNotices(): Notice[] {
    return this.notices.filter((n: Notice) => n.saved);
  }

  openNotice(n: Notice): void {
    this.current = n;
    this.hy4Text = '';
    this.briefText = '';
    this.view = 1;
  }

  toggleSave(id: string): void {
    this.notices = this.notices.map((n: Notice) => {
      if (n.id !== id) { return n; }
      const next = !n.saved;
      return {
        id: n.id, title: n.title, region: n.region, budget: n.budget, budgetValue: n.budgetValue,
        published: n.published, deadline: n.deadline, buyer: n.buyer, method: n.method,
        match: n.match, category: n.category, status: n.status, summary: n.summary,
        reasons: n.reasons, requirements: n.requirements, tags: n.tags,
        saved: next, state: next ? 1 : 0
      };
    });
    this.persistNotices();
    const found = this.notices.find((n: Notice) => n.id === id);
    this.current = found === undefined ? null : found;
    this.toast(found !== undefined && found.saved ? '已加入关注项目' : '已取消关注');
  }

  addPipeline(id: string): void {
    this.notices = this.notices.map((n: Notice) => {
      if (n.id !== id) { return n; }
      return {
        id: n.id, title: n.title, region: n.region, budget: n.budget, budgetValue: n.budgetValue,
        published: n.published, deadline: n.deadline, buyer: n.buyer, method: n.method,
        match: n.match, category: n.category, status: n.status, summary: n.summary,
        reasons: n.reasons, requirements: n.requirements, tags: n.tags,
        saved: true, state: 2
      };
    });
    this.persistNotices();
    const found = this.notices.find((n: Notice) => n.id === id);
    this.current = found === undefined ? null : found;
    this.toast('已加入跟进工作台');
  }

  makeBrief(n: Notice): void {
    this.briefText = n.title + '\n' + n.region + '\n预算：' + n.budget + '\n截止：' + n.deadline +
      '\n匹配度：' + n.match + '%';
    this.toast('跟进摘要已生成');
  }

  async makeHy4(n: Notice): Promise<void> {
    const verified: boolean = await this.auth.isVerified();
    if (!verified) {
      this.showAuth = true;
      return;
    }
    this.aiBusy = true;
    const messages: ChatMessage[] = [
      {
        role: 'system',
        content: '你是招投标标讯分析助手。仅基于用户提供的脱敏演示标讯信息，给出机会判断、资格风险与跟进建议。不要编造未提供的信息。'
      },
      {
        role: 'user',
        content: '项目：' + n.title + '，地区：' + n.region + '，预算：' + n.budget + '，截止时间：' + n.deadline +
          '，匹配度：' + n.match + '%，资格条件：' + n.requirements.join('；') + '。请给出简要分析。'
      }
    ];
    try {
      const answer: string = await this.ai.ask(messages);
      this.hy4Text = answer + '\n\n【AI生成】本内容由人工智能生成，仅供参考，请以采购方原始公告为准。';
      this.toast('AI 解读已生成');
    } catch (e) {
      this.toast('AI 服务暂时不可用，请稍后重试');
    } finally {
      this.aiBusy = false;
    }
  }

  // 导出 AI 生成内容为带隐式标识的文件（文件名 AI生成 前缀 + 文件首部标识块）
  async exportHy4(): Promise<void> {
    if (this.hy4Text.length === 0) {
      this.toast('请先生成 AI 解读');
      return;
    }
    try {
      const ok: boolean = await this.exporter.exportText('标讯解读', this.hy4Text, '寻标镜');
      this.toast(ok ? '已导出并添加 AI 生成标识' : '已取消导出');
    } catch (e) {
      this.toast('导出失败，请重试');
    }
  }

  async saveAiConfig(): Promise<void> {
    await this.ai.init(getContext(this) as common.Context);
    await this.ai.save(this.aiCfg);
    this.toast('AI 服务配置已保存到本机');
  }

  async doHuaweiSignIn(): Promise<void> {
    const ok: boolean = await this.auth.signIn(getContext(this) as common.UIAbilityContext);
    if (ok) {
      this.showAuth = false;
      this.toast('身份认证成功，现在可以使用 AI 功能');
    } else {
      this.toast('华为账号认证未完成，请确认已在 AGC 开通华为账号服务');
    }
  }

  runCapture(): void {
    this.captureText = '请手动录入公告中的项目信息';
    this.view = 5;
    this.toast('请在表单中录入公告栏或纸质资料上的标讯');
  }

  setFilter(f: string): void {
    this.filter = f;
  }

  addSub(): void {
    if (this.subKeyword.trim().length === 0) { this.toast('请输入订阅关键词'); return; }
    const item: Subscription = {
      id: Date.now().toString(), keyword: this.subKeyword.trim(),
      region: this.subRegion, frequency: this.subFrequency, enabled: true
    };
    this.subs = [item].concat(this.subs);
    this.subKeyword = '';
    this.persistSubs();
    this.toast('新订阅已创建');
  }

  toggleSub(id: string): void {
    this.subs = this.subs.map((s: Subscription) => {
      if (s.id !== id) { return s; }
      return { id: s.id, keyword: s.keyword, region: s.region, frequency: s.frequency, enabled: !s.enabled };
    });
    this.persistSubs();
    this.toast('订阅状态已更新');
  }

  saveProfile(): void {
    const p: Subscription = {
      id: 'profile', keyword: this.business.trim(), region: this.regions.trim(),
      frequency: this.minBudget.trim(), enabled: true
    };
    this.store.save(this.K_PROFILE, JSON.stringify(p));
    this.toast('业务画像已保存，标讯按新画像筛选');
    this.view = 0;
    this.activeTab = 0;
  }

  splitKeywords(text: string): string[] {
    const normalized = text.replace(/[、,，\/｜|]/g, ' ');
    return normalized.split(/\s+/).filter((x: string) => x.trim().length > 0);
  }

  // 新增标讯：内容由用户录入，匹配度按本机业务画像公开规则计算
  addNotice(): void {
    if (this.noticeTitle.trim().length === 0) { this.toast('请填写标讯标题'); return; }
    if (this.noticeRegion.trim().length === 0) { this.toast('请填写项目地区'); return; }
    const budgetVal: number = Number.parseFloat(this.noticeBudget.replace(/[^0-9.]/g, ''));
    const safeBudget: number = Number.isFinite(budgetVal) && budgetVal > 0 ? budgetVal : 0;
    if (safeBudget === 0) { this.toast('请填写预算金额（万元）'); return; }

    const kws: string[] = this.splitKeywords(this.business);
    const regs: string[] = this.splitKeywords(this.regions);
    const text: string = (this.noticeTitle + this.noticeSummary + this.noticeTags + this.noticeCategory).toLowerCase();
    let hit: number = 0;
    for (const k of kws) {
      if (k.length > 0 && text.indexOf(k.toLowerCase()) >= 0) { hit++; }
    }
    let score: number = 40;
    score += kws.length > 0 ? Math.round(30 * hit / kws.length) : 15;
    let regionHit: boolean = false;
    for (const r of regs) {
      if (r.length > 0 && this.noticeRegion.indexOf(r) >= 0) { regionHit = true; }
    }
    score += regionHit ? 20 : 5;
    const minVal: number = Number.parseFloat(this.minBudget.replace(/[^0-9.]/g, ''));
    if (Number.isFinite(minVal) && minVal > 0 && safeBudget >= minVal) { score += 10; }
    score = score > 100 ? 100 : score;

    const reasons: string[] = [];
    reasons.push(hit > 0 ? '标题/简介命中业务关键词 ' + hit + ' 项' : '未命中业务关键词，得基础分');
    reasons.push(regionHit ? '项目地区在重点服务区域内' : '项目地区不在重点服务区域内');
    reasons.push(safeBudget >= minVal ? '预算达到关注下限' : '预算低于关注下限');
    const reqs: string[] = this.noticeRequirements.split('\n').filter((r: string) => r.trim().length > 0);
    const tags: string[] = this.splitKeywords(this.noticeTags);
    const now = new Date();
    const date: string = now.getFullYear() + '-' + (now.getMonth() + 1) + '-' + now.getDate();
    const n: Notice = {
      id: Date.now().toString(),
      title: this.noticeTitle.trim(),
      region: this.noticeRegion.trim(),
      budget: safeBudget.toFixed(2) + ' 万元',
      budgetValue: safeBudget,
      published: date,
      deadline: this.noticeDeadline.trim().length > 0 ? this.noticeDeadline.trim() : '待确认',
      buyer: this.noticeBuyer.trim().length > 0 ? this.noticeBuyer.trim() : '用户录入',
      method: '本机录入',
      match: score,
      category: this.noticeCategory.trim().length > 0 ? this.noticeCategory.trim() : '其他',
      status: '本机录入',
      summary: this.noticeSummary.trim().length > 0 ? this.noticeSummary.trim() : '用户录入的标讯信息',
      reasons: reasons,
      requirements: reqs.length > 0 ? reqs : ['资格条件待补充'],
      tags: tags,
      saved: false,
      state: 0
    };
    this.notices = [n].concat(this.notices);
    this.persistNotices();
    this.clearNoticeForm();
    this.view = 0;
    this.activeTab = 0;
    this.toast('标讯已保存到本机，匹配度 ' + score + '%');
  }

  clearNoticeForm(): void {
    this.noticeTitle = '';
    this.noticeBuyer = '';
    this.noticeRegion = '';
    this.noticeBudget = '';
    this.noticeDeadline = '';
    this.noticeCategory = '';
    this.noticeSummary = '';
    this.noticeTags = '';
    this.noticeRequirements = '';
  }

  @Builder
  BrandHeader() {
    Row() {
      Column() {
        Text('X').fontSize(20).fontWeight(FontWeight.Bolder).fontColor(Color.White)
      }.width(38).height(38).borderRadius(10).backgroundColor('#7054E0').justifyContent(FlexAlign.Center)
      Column() {
        Text('寻标镜').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#16203A')
        Text(AI_ENABLED ? 'AI 标讯工作台 · 本机订阅' : '标讯工作台 · 本机订阅')
          .fontSize(10).fontColor('#8A94A8').letterSpacing(1)
      }.alignItems(HorizontalAlign.Start).margin({ left: 10 })
    }.width('100%').padding({ top: 14, bottom: 14 })
  }

  @Builder
  ProfileStrip() {
    Row() {
      Column() {
        Text('当前业务画像').fontSize(9).fontColor('#8A94A8').letterSpacing(1)
        Text(this.business).fontSize(14).fontWeight(FontWeight.Bold).fontColor('#22304D').margin({ top: 4 })
        Text(this.regions + ' · ' + this.minBudget + ' 万元以上').fontSize(10).fontColor('#626D92').margin({ top: 4 })
      }.layoutWeight(1).alignItems(HorizontalAlign.Start)
      Text('调整画像').fontSize(11).fontColor('#7054E0').onClick(() => { this.view = 4; this.activeTab = 3; })
    }.width('100%').padding(14).backgroundColor(Color.White).borderRadius(12).margin({ top: 12 })
  }

  @Builder
  DiscoverView() {
    Column() {
      Row() {
        Column() {
          Text('值得跟进的标讯').fontSize(20).fontWeight(FontWeight.Bold).fontColor('#16203A')
          Text('本机共 ' + this.notices.length + ' 条标讯，筛出 ' + this.visibleNotices().length + ' 条').fontSize(11).fontColor('#8A94A8')
        }.alignItems(HorizontalAlign.Start)
        Text('＋ 新增标讯').fontSize(11).fontColor('#7054E0')
          .padding({ left: 8, right: 8, top: 5, bottom: 5 }).borderRadius(9).margin({ left: 'auto' })
          .onClick(() => { this.view = 5; })
      }.width('100%')

      TextInput({ placeholder: '搜索项目、地区或行业', text: this.searchText })
        .height(42).fontSize(13).backgroundColor(Color.White).borderRadius(10)
        .border({ width: 1, color: '#E4E9F7' }).padding({ left: 12 }).margin({ top: 14 })
        .onChange((v: string) => { this.searchText = v; })

      Row() {
        ForEach([['all', '全部'], ['high', '高度匹配'], ['new', '今日新增'], ['closing', '即将截止']], (item: string[]) => {
          Text(item[1]).fontSize(10)
            .fontColor(this.filter === item[0] ? Color.White : '#7054E0')
            .backgroundColor(this.filter === item[0] ? '#7054E0' : '#F0EDFF')
            .padding({ left: 9, right: 9, top: 6, bottom: 6 }).borderRadius(9).margin({ right: 6 })
            .onClick(() => this.setFilter(item[0]))
        })
      }.width('100%').margin({ top: 10 })

      this.ProfileStrip()

      Column() {
        Row() {
          Column() {
            Text('FIELD RADAR').fontSize(9).fontColor('#7054E0').letterSpacing(1)
            Text('现场扫描仪联动').fontSize(14).fontWeight(FontWeight.Bold).fontColor('#22304D').margin({ top: 4 })
            Text('公告栏、展会资料与纸质附件 OCR 入库').fontSize(10).fontColor('#626D92').margin({ top: 4 })
          }.layoutWeight(1).alignItems(HorizontalAlign.Start)
          Text('扫描现场公告').fontSize(10).fontColor(Color.White).backgroundColor('#7054E0')
            .padding({ left: 9, right: 9, top: 6, bottom: 6 }).borderRadius(8)
            .onClick(() => this.runCapture())
        }.width('100%')
        Text(this.captureText).fontSize(10).fontColor('#536279').width('100%').margin({ top: 10 })
      }.width('100%').padding(14).backgroundColor(Color.White).borderRadius(12).margin({ top: 12 })

      if (this.notices.length === 0) {
        Column() {
          Text('还没有标讯').fontSize(13).fontColor('#8A94A8')
          Text('点击右上角「＋ 新增标讯」录入第一条项目信息').fontSize(11).fontColor('#A8B0C4').margin({ top: 6 })
        }.width('100%').padding(28).backgroundColor(Color.White).borderRadius(12).margin({ top: 12 })
      }
      ForEach(this.visibleNotices(), (n: Notice) => {
        Column() {
          Row() {
            Text(n.match + '%').fontSize(14).fontWeight(FontWeight.Bold)
              .fontColor(n.match >= 88 ? '#1BA97B' : '#8A94A8')
            Text(n.match >= 88 ? '高度匹配' : '符合画像').fontSize(10).fontColor('#98A2B6').margin({ left: 4 })
            Text(n.status).fontSize(10).fontColor('#7054E0').backgroundColor('#F0EDFF')
              .padding({ left: 6, right: 6, top: 2, bottom: 2 }).borderRadius(5).margin({ left: 'auto' })
          }.width('100%')
          Text(n.title).fontSize(14).fontWeight(FontWeight.Bold).fontColor('#22304D')
            .lineHeight(21).width('100%').margin({ top: 8 })
          Text(n.region + ' · ' + n.budget).fontSize(10).fontColor('#626D92').width('100%').margin({ top: 4 })
          Row() {
            Text('截止 ' + n.deadline.slice(5, 10)).fontSize(10).fontColor('#8A94A8')
            ForEach(n.tags, (tag: string) => {
              Text(tag).fontSize(9).fontColor('#7054E0').backgroundColor('#F5F3FF')
                .padding({ left: 5, right: 5, top: 2, bottom: 2 }).borderRadius(4).margin({ left: 5 })
            })
          }.width('100%').margin({ top: 8 })
        }.width('100%').padding(14).backgroundColor(Color.White).borderRadius(12).margin({ top: 10 })
        .onClick(() => this.openNotice(n))
      })
    }.width('100%')
  }

  @Builder
  NoticeDetail() {
    Column() {
      Row() {
        Text('‹ 返回标讯').fontSize(13).fontColor('#7054E0').onClick(() => { this.view = 0; this.activeTab = 0; })
      }.width('100%').padding({ bottom: 10 })
      if (this.current !== null) {
        Row() {
          Column() {
            Text(this.current.match + '%').fontSize(24).fontWeight(FontWeight.Bold).fontColor(Color.White)
            Text('画像匹配度').fontSize(9).fontColor('#C5D0E6')
          }.width(70).height(70).borderRadius(14).backgroundColor('#193FD0').justifyContent(FlexAlign.Center)
          Column() {
            Text(this.current.method + ' · 本机录入').fontSize(9).fontColor('#8A94A8')
            Text(this.current.title).fontSize(17).fontWeight(FontWeight.Bold).fontColor('#22304D')
              .lineHeight(24).margin({ top: 5 })
          }.layoutWeight(1).alignItems(HorizontalAlign.Start).margin({ left: 12 })
        }.width('100%')

        Row() {
          Text(this.current.saved ? '★ 已关注' : '☆ 关注').fontSize(11).fontColor(Color.White)
            .backgroundColor(this.current.saved ? '#7054E0' : '#98A2B6')
            .padding({ left: 12, right: 12, top: 8, bottom: 8 }).borderRadius(9).layoutWeight(1)
            .onClick(() => this.toggleSave(this.current!.id))
          Text('加入跟进').fontSize(11).fontColor(Color.White).backgroundColor('#193FD0')
            .padding({ left: 12, right: 12, top: 8, bottom: 8 }).borderRadius(9).layoutWeight(1).margin({ left: 8 })
            .onClick(() => this.addPipeline(this.current!.id))
        }.width('100%').margin({ top: 14 })

        Row() {
          Column() {
            Text('预算金额').fontSize(9).fontColor('#8A94A8')
            Text(this.current.budget).fontSize(12).fontWeight(FontWeight.Bold).fontColor('#22304D').margin({ top: 3 })
          }.layoutWeight(1)
          Column() {
            Text('截止时间').fontSize(9).fontColor('#8A94A8')
            Text(this.current.deadline).fontSize(11).fontWeight(FontWeight.Bold).fontColor('#D1493F').margin({ top: 3 })
          }.layoutWeight(1)
          Column() {
            Text('发布时间').fontSize(9).fontColor('#8A94A8')
            Text(this.current.published).fontSize(11).fontColor('#22304D').margin({ top: 3 })
          }.layoutWeight(1)
        }.width('100%').padding(14).backgroundColor(Color.White).borderRadius(12).margin({ top: 14 })

        Column() {
          Text('项目概况').fontSize(13).fontWeight(FontWeight.Bold).fontColor('#16203A')
          Text(this.current.summary).fontSize(11).fontColor('#626D92').lineHeight(19).width('100%').margin({ top: 7 })
        }.width('100%').padding(14).backgroundColor(Color.White).borderRadius(12).margin({ top: 12 })

        Column() {
          Text('为什么推荐').fontSize(13).fontWeight(FontWeight.Bold).fontColor('#16203A')
          ForEach(this.current.reasons, (r: string) => {
            Text('✓ ' + r).fontSize(11).fontColor('#414E6B').lineHeight(18).width('100%').margin({ top: 6 })
          })
        }.width('100%').padding(14).backgroundColor(Color.White).borderRadius(12).margin({ top: 12 })

        Column() {
          Text('主要资格条件').fontSize(13).fontWeight(FontWeight.Bold).fontColor('#16203A')
          ForEach(this.current.requirements, (r: string) => {
            Text('• ' + r).fontSize(11).fontColor('#414E6B').lineHeight(18).width('100%').margin({ top: 6 })
          })
        }.width('100%').padding(14).backgroundColor(Color.White).borderRadius(12).margin({ top: 12 })

      // AI 生成功能临时屏蔽（上架审核期）。恢复：把文件顶部 AI_ENABLED 改为 true。
      if (AI_ENABLED) {
        Row() {
          Text(this.aiBusy ? 'AI 正在生成中…' : 'AI 生成解读（混元）')
            .fontSize(11).fontWeight(FontWeight.Bold).fontColor(Color.White)
        }.width('100%').height(38).backgroundColor('#7054E0').borderRadius(9)
          .justifyContent(FlexAlign.Center).margin({ top: 12 })
          .onClick(() => { this.makeHy4(this.current!); })
        if (this.hy4Text.length > 0) {
          Text('AI生成内容 · 由混元大模型生成，仅供参考')
            .fontSize(9).fontColor('#8A94A8').width('100%').margin({ top: 10 })
          Text(this.hy4Text).fontSize(11).fontColor('#414E6B').lineHeight(19).width('100%')
            .padding(12).backgroundColor('#F0EDFF').borderRadius(10).margin({ top: 4 })
          Row() {
            Text('导出为文件（含AI生成标识）').fontSize(11).fontColor('#7054E0')
          }.width('100%').height(36).borderRadius(8).backgroundColor('#F0EDFF')
            .justifyContent(FlexAlign.Center).margin({ top: 8 })
            .onClick(() => { this.exportHy4(); })
        }
      }

        Row() {
          Text('生成跟进摘要').fontSize(11).fontColor('#7054E0')
        }.width('100%').height(36).backgroundColor('#F0EDFF').borderRadius(9)
          .justifyContent(FlexAlign.Center).margin({ top: 8 }).onClick(() => this.makeBrief(this.current!))
        if (this.briefText.length > 0) {
          Text(this.briefText).fontSize(10).fontColor('#536279').lineHeight(18).width('100%')
            .padding(12).backgroundColor('#F6F8FF').borderRadius(10).margin({ top: 8 })
        }
      }
    }.width('100%')
  }

  @Builder
  SubscriptionView() {
    Column() {
      Text('订阅方案').fontSize(20).fontWeight(FontWeight.Bold).fontColor('#16203A').width('100%')
      Text('按关键词、地区与频率持续监测公开标讯').fontSize(11).fontColor('#8A94A8')
        .width('100%').margin({ top: 4, bottom: 14 })

      ForEach(this.subs, (s: Subscription) => {
        Row() {
          Column() {
            Text(s.keyword).fontSize(13).fontWeight(FontWeight.Bold).fontColor('#22304D')
            Text(s.region + ' · ' + s.frequency + '推送').fontSize(10).fontColor('#8A94A8').margin({ top: 4 })
          }.layoutWeight(1).alignItems(HorizontalAlign.Start)
          Text(s.enabled ? '已启用' : '已暂停').fontSize(10).fontColor(s.enabled ? Color.White : '#8A94A8')
            .backgroundColor(s.enabled ? '#7054E0' : '#EEF1F7')
            .padding({ left: 8, right: 8, top: 5, bottom: 5 }).borderRadius(8)
            .onClick(() => this.toggleSub(s.id))
        }.width('100%').padding(14).backgroundColor(Color.White).borderRadius(12).margin({ bottom: 10 })
      })

      Text('新建订阅').fontSize(14).fontWeight(FontWeight.Bold).fontColor('#16203A')
        .width('100%').margin({ top: 10, bottom: 8 })
      TextInput({ placeholder: '关键词，例如：人工智能、知识库', text: this.subKeyword })
        .height(44).fontSize(12).backgroundColor(Color.White).borderRadius(10)
        .border({ width: 1, color: '#E4E9F7' }).padding({ left: 12 })
        .onChange((v: string) => { this.subKeyword = v; })
      Row() {
        TextInput({ placeholder: '地区', text: this.subRegion })
          .height(42).fontSize(12).layoutWeight(1).backgroundColor(Color.White).borderRadius(10)
          .border({ width: 1, color: '#E4E9F7' }).padding({ left: 12 }).margin({ right: 6 })
          .onChange((v: string) => { this.subRegion = v; })
        TextInput({ placeholder: '频率', text: this.subFrequency })
          .height(42).fontSize(12).layoutWeight(1).backgroundColor(Color.White).borderRadius(10)
          .border({ width: 1, color: '#E4E9F7' }).padding({ left: 12 }).margin({ left: 6 })
          .onChange((v: string) => { this.subFrequency = v; })
      }.width('100%').margin({ top: 8 })
      Row() {
        Text('创建订阅').fontSize(13).fontWeight(FontWeight.Bold).fontColor(Color.White)
      }.width('100%').height(44).backgroundColor('#7054E0').borderRadius(10)
        .justifyContent(FlexAlign.Center).margin({ top: 14 }).onClick(() => this.addSub())
    }.width('100%')
  }

  @Builder
  SavedView() {
    Column() {
      Text('关注项目').fontSize(20).fontWeight(FontWeight.Bold).fontColor('#16203A').width('100%')
      Text('保存高意向项目，统一跟进截止时间和备注').fontSize(11).fontColor('#8A94A8')
        .width('100%').margin({ top: 4, bottom: 14 })
      if (this.savedNotices().length === 0) {
        Column() {
          Text('还没有关注项目').fontSize(13).fontColor('#8A94A8')
          Text('在标讯详情中点「关注」或「加入跟进」').fontSize(11).fontColor('#A8B0C4').margin({ top: 6 })
        }.width('100%').padding(28).backgroundColor(Color.White).borderRadius(14)
      } else {
        ForEach(this.savedNotices(), (n: Notice) => {
          Column() {
            Row() {
              Text(n.match + '%').fontSize(12).fontWeight(FontWeight.Bold).fontColor('#1BA97B')
              Text(n.state === 2 ? '跟进中' : '已关注').fontSize(10).fontColor('#E8942A').margin({ left: 'auto' })
            }.width('100%')
            Text(n.title).fontSize(13).fontWeight(FontWeight.Bold).fontColor('#22304D')
              .lineHeight(20).width('100%').margin({ top: 7 })
            Text(n.region + ' · 截止 ' + n.deadline.slice(5, 10)).fontSize(10).fontColor('#8A94A8')
              .width('100%').margin({ top: 5 })
          }.width('100%').padding(14).backgroundColor(Color.White).borderRadius(12).margin({ bottom: 10 })
          .onClick(() => this.openNotice(n))
        })
      }
    }.width('100%')
  }

  @Builder
  ProfileView() {
    Column() {
      Text('调整业务画像').fontSize(20).fontWeight(FontWeight.Bold).fontColor('#16203A').width('100%')
      Text('用于标讯匹配与排序，数据仅保存在当前设备').fontSize(11).fontColor('#8A94A8')
        .width('100%').margin({ top: 4, bottom: 14 })
      Text('业务方向').fontSize(11).fontColor('#8A94A8').width('100%')
      TextInput({ placeholder: '例如：AI 软件与系统集成', text: this.business })
        .height(44).fontSize(12).backgroundColor(Color.White).borderRadius(10)
        .border({ width: 1, color: '#E4E9F7' }).padding({ left: 12 }).margin({ top: 6 })
        .onChange((v: string) => { this.business = v; })
      Text('重点区域').fontSize(11).fontColor('#8A94A8').width('100%').margin({ top: 14 })
      TextInput({ placeholder: '例如：东莞、深圳', text: this.regions })
        .height(44).fontSize(12).backgroundColor(Color.White).borderRadius(10)
        .border({ width: 1, color: '#E4E9F7' }).padding({ left: 12 }).margin({ top: 6 })
        .onChange((v: string) => { this.regions = v; })
      Text('最低预算（万元）').fontSize(11).fontColor('#8A94A8').width('100%').margin({ top: 14 })
      TextInput({ placeholder: '例如：50', text: this.minBudget })
        .height(44).fontSize(12).backgroundColor(Color.White).borderRadius(10)
        .border({ width: 1, color: '#E4E9F7' }).padding({ left: 12 }).margin({ top: 6 })
        .onChange((v: string) => { this.minBudget = v; })
      Row() {
        Text('保存画像').fontSize(13).fontWeight(FontWeight.Bold).fontColor(Color.White)
      }.width('100%').height(46).backgroundColor('#7054E0').borderRadius(10)
        .justifyContent(FlexAlign.Center).margin({ top: 18 }).onClick(() => this.saveProfile())

      // AI_DESC_HIDDEN — AI 服务说明随开关隐藏，恢复时 AI_ENABLED=true 即重现
      if (AI_ENABLED) {
      Text('AI 服务说明').fontSize(14).fontWeight(FontWeight.Bold).fontColor('#16203A')
        .width('100%').margin({ top: 22, bottom: 8 })
      Column() {
        Row() {
          Text('接入方式').fontSize(12).fontColor('#8A94A8')
          Text('云端服务 · 开箱即用').fontSize(12).fontColor('#22304D').margin({ left: 'auto' })
        }.width('100%').margin({ bottom: 10 })
        Text('AI 能力由官方服务端统一提供，无需填写 API Key，也无需进行任何额外配置。')
          .fontSize(10).fontColor('#8A94A8').lineHeight(17).width('100%')
        Text('首次使用 AI 功能前，需通过华为账号完成真实身份认证。')
          .fontSize(10).fontColor('#8A94A8').lineHeight(17).width('100%').margin({ top: 6 })
      }.width('100%').padding(14).backgroundColor(Color.White).borderRadius(12)
      }

    }.width('100%')
  }

  @Builder
  TabBar() {
    Row() {
      ForEach(['发现标讯', '订阅方案', '关注项目', '画像'], (name: string, idx: number) => {
        Column() {
          Text(name).fontSize(10)
            .fontColor(this.activeTab === idx ? '#7054E0' : '#98A2B6')
            .fontWeight(this.activeTab === idx ? FontWeight.Bold : FontWeight.Normal)
          if (this.activeTab === idx) {
            Row().width(16).height(3).backgroundColor('#7054E0').borderRadius(2).margin({ top: 4 })
          }
        }.layoutWeight(1).height('100%').justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.activeTab = idx;
          if (idx === 0) { this.view = 0; }
          if (idx === 1) { this.view = 2; }
          if (idx === 2) { this.view = 3; }
          if (idx === 3) { this.view = 4; }
        })
      })
    }.width('100%').height(58).backgroundColor(Color.White)
      .border({ width: { top: 1 }, color: '#EEF1F7' })
  }

  @Builder
  PrivacyDialog() {
    Column() {
      Column() {
        Text('隐私政策与用户协议').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#16203A')
          .width('100%').textAlign(TextAlign.Center).margin({ top: 4, bottom: 16 })
        Text('欢迎使用寻标镜。为保护你的权益，请先阅读并同意以下协议：')
          .fontSize(13).fontColor('#414E6B').lineHeight(21).width('100%')
        Row() {
          Text('《隐私政策》').fontSize(13).fontColor('#7054E0')
            .onClick(() => this.openPolicy('https://www.absolutevalue.cn/legal/privacy.html'))
          Text(' 与 ').fontSize(13).fontColor('#8A94A8')
          Text('《用户协议》').fontSize(13).fontColor('#7054E0')
            .onClick(() => this.openPolicy('https://www.absolutevalue.cn/legal/terms.html'))
        }.width('100%').margin({ top: 12 })

        Text('· 业务画像、关注项目与订阅条件仅保存在你的设备本机，删除应用即清除。')
          .fontSize(11).fontColor('#8A94A8').lineHeight(18).width('100%').margin({ top: 14 })
        Text(AI_ENABLED ? '· 使用 AI 功能时，输入内容将加密传输至官方服务端处理，详见隐私政策。' : '· 本应用全部数据仅保存在你的设备本机，不上传服务器，详见隐私政策。')
          .fontSize(11).fontColor('#8A94A8').lineHeight(18).width('100%').margin({ top: 6 })

        Row() {
          Row() {
            if (this.privacyChecked) {
              Text('✓').fontSize(12).fontColor(Color.White)
            }
          }.width(18).height(18).borderRadius(4)
            .backgroundColor(this.privacyChecked ? '#7054E0' : Color.Transparent)
            .border({ width: 1, color: this.privacyChecked ? '#7054E0' : '#A8B0C4' })
            .justifyContent(FlexAlign.Center)
          Text('我已阅读并同意隐私政策与用户协议').fontSize(12).fontColor('#414E6B').margin({ left: 8 })
        }.width('100%').margin({ top: 18 })
          .onClick(() => { this.privacyChecked = !this.privacyChecked; })

        Row() {
          Text('同意并继续使用').fontSize(14).fontWeight(FontWeight.Bold).fontColor(Color.White)
        }.width('100%').height(44).borderRadius(10)
          .backgroundColor(this.privacyChecked ? '#7054E0' : '#C6B8EE')
          .justifyContent(FlexAlign.Center).margin({ top: 18 })
          .onClick(() => this.agreePrivacy())
      }
      .width('86%').padding({ left: 20, right: 20, top: 22, bottom: 22 })
        .backgroundColor(Color.White).borderRadius(16)
    }
    .width('100%').height('100%').backgroundColor('#99000000')
      .justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center)
  }

  @Builder
  AuthDialog() {
    Column() {
      Column() {
        Text('AI 功能需先完成身份认证').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#16203A')
          .width('100%').textAlign(TextAlign.Center).margin({ top: 4, bottom: 16 })
        Text('根据《生成式人工智能服务管理暂行办法》及应用市场要求，使用 AI 生成内容服务前，需通过华为账号完成身份认证。')
          .fontSize(13).fontColor('#414E6B').lineHeight(21).width('100%')
        Text('· 认证仅用于确认使用者身份，不读取证件信息。')
          .fontSize(11).fontColor('#8A94A8').lineHeight(18).width('100%').margin({ top: 14 })
        Text('· 认证状态仅保存在本机，授权凭据不会落盘。')
          .fontSize(11).fontColor('#8A94A8').lineHeight(18).width('100%').margin({ top: 6 })
        Row() {
          Text('华为账号登录认证').fontSize(14).fontWeight(FontWeight.Bold).fontColor(Color.White)
        }.width('100%').height(44).borderRadius(10).backgroundColor('#7054E0')
          .justifyContent(FlexAlign.Center).margin({ top: 20 })
          .onClick(() => { this.doHuaweiSignIn(); })
        Row() {
          Text('暂不使用 AI 功能').fontSize(12).fontColor('#8A94A8')
        }.width('100%').height(36).justifyContent(FlexAlign.Center).margin({ top: 8 })
          .onClick(() => { this.showAuth = false; })
      }
      .width('86%').padding({ left: 20, right: 20, top: 22, bottom: 22 })
        .backgroundColor(Color.White).borderRadius(16)
    }
    .width('100%').height('100%').backgroundColor('#99000000')
      .justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center)
  }

  @Builder
  AddNoticeView() {
    Column() {
      Row() {
        Text('‹ 返回标讯').fontSize(13).fontColor('#7054E0').onClick(() => { this.view = 0; this.activeTab = 0; })
      }.width('100%').padding({ bottom: 10 })
      Text('新增本机标讯').fontSize(20).fontWeight(FontWeight.Bold).fontColor('#16203A').width('100%')
      Text('录入后按当前业务画像计算匹配度；所有内容仅保存在你的设备本机。')
        .fontSize(11).fontColor('#8A94A8').width('100%').margin({ top: 4, bottom: 14 })

      Column() {
        TextInput({ placeholder: '标讯标题（必填）', text: this.noticeTitle })
          .height(44).fontSize(13).width('100%').backgroundColor(Color.White).borderRadius(9)
          .border({ width: 1, color: '#E4E9F7' }).padding({ left: 12 })
          .onChange((v: string) => { this.noticeTitle = v; })
        TextInput({ placeholder: '采购单位（选填）', text: this.noticeBuyer })
          .height(44).fontSize(13).width('100%').backgroundColor(Color.White).borderRadius(9)
          .border({ width: 1, color: '#E4E9F7' }).padding({ left: 12 }).margin({ top: 8 })
          .onChange((v: string) => { this.noticeBuyer = v; })
        TextInput({ placeholder: '项目地区，例如 广东省 东莞市（必填）', text: this.noticeRegion })
          .height(44).fontSize(13).width('100%').backgroundColor(Color.White).borderRadius(9)
          .border({ width: 1, color: '#E4E9F7' }).padding({ left: 12 }).margin({ top: 8 })
          .onChange((v: string) => { this.noticeRegion = v; })
        TextInput({ placeholder: '预算金额（万元，必填）', text: this.noticeBudget })
          .height(44).fontSize(13).width('100%').backgroundColor(Color.White).borderRadius(9)
          .border({ width: 1, color: '#E4E9F7' }).padding({ left: 12 }).margin({ top: 8 })
          .onChange((v: string) => { this.noticeBudget = v; })
        TextInput({ placeholder: '截止时间，例如 2026-12-20 09:30', text: this.noticeDeadline })
          .height(44).fontSize(13).width('100%').backgroundColor(Color.White).borderRadius(9)
          .border({ width: 1, color: '#E4E9F7' }).padding({ left: 12 }).margin({ top: 8 })
          .onChange((v: string) => { this.noticeDeadline = v; })
        TextInput({ placeholder: '行业分类，例如 人工智能 / 运维服务', text: this.noticeCategory })
          .height(44).fontSize(13).width('100%').backgroundColor(Color.White).borderRadius(9)
          .border({ width: 1, color: '#E4E9F7' }).padding({ left: 12 }).margin({ top: 8 })
          .onChange((v: string) => { this.noticeCategory = v; })
        TextInput({ placeholder: '标签，多个用空格或逗号分隔', text: this.noticeTags })
          .height(44).fontSize(13).width('100%').backgroundColor(Color.White).borderRadius(9)
          .border({ width: 1, color: '#E4E9F7' }).padding({ left: 12 }).margin({ top: 8 })
          .onChange((v: string) => { this.noticeTags = v; })
        TextInput({ placeholder: '项目概况', text: this.noticeSummary })
          .height(70).fontSize(13).width('100%').backgroundColor(Color.White).borderRadius(9)
          .border({ width: 1, color: '#E4E9F7' }).padding({ left: 12 }).margin({ top: 8 })
          .onChange((v: string) => { this.noticeSummary = v; })
        TextInput({ placeholder: '资格条件（每行一条）', text: this.noticeRequirements })
          .height(70).fontSize(13).width('100%').backgroundColor(Color.White).borderRadius(9)
          .border({ width: 1, color: '#E4E9F7' }).padding({ left: 12 }).margin({ top: 8 })
          .onChange((v: string) => { this.noticeRequirements = v; })
      }.width('100%').padding(14).backgroundColor(Color.White).borderRadius(12)

      Column() {
        Text('匹配度规则').fontSize(11).fontWeight(FontWeight.Bold).fontColor('#414E6B').width('100%')
        Text('基础 40 分；业务关键词命中按占比最多 30 分；地区命中 20 分（未命中 5 分）；预算达到关注下限 10 分。满分 100 分，全部在本机计算。')
          .fontSize(10).fontColor('#8A94A8').lineHeight(17).width('100%').margin({ top: 6 })
      }.width('100%').padding(12).backgroundColor('#F0EDFF').borderRadius(10).margin({ top: 12 })

      Row() {
        Text('保存到本机').fontSize(14).fontWeight(FontWeight.Bold).fontColor(Color.White)
      }.width('100%').height(48).backgroundColor('#7054E0').borderRadius(11)
        .justifyContent(FlexAlign.Center).margin({ top: 18 }).onClick(() => this.addNotice())
    }.width('100%')
  }

  build() {
    Column() {
      Scroll() {
        Column() {
          this.BrandHeader()
          if (this.view === 0) { this.DiscoverView() }
          else if (this.view === 1) { this.NoticeDetail() }
          else if (this.view === 2) { this.SubscriptionView() }
          else if (this.view === 3) { this.SavedView() }
          else if (this.view === 5) { this.AddNoticeView() }
          else { this.ProfileView() }
          Text('寻标镜 · 绝对值 AI ｜ 标讯由用户录入，关注与订阅仅存本机')
            .fontSize(10).fontColor('#A8B0C4').width('100%')
            .textAlign(TextAlign.Center).margin({ top: 20, bottom: 20 })
        }.width('100%').padding({ left: 16, right: 16 })
      }.layoutWeight(1).scrollBar(BarState.Off)
      if (this.showToast) {
        Text(this.toastText).fontSize(12).fontColor(Color.White).backgroundColor('#101726')
          .padding({ left: 16, right: 16, top: 10, bottom: 10 }).borderRadius(10)
          .margin({ bottom: 8 })
      }
      this.TabBar()
      if (this.showPrivacy) {
        Column() {
          this.PrivacyDialog()
        }.position({ x: 0, y: 0 }).width('100%').height('100%').zIndex(999)
      }
      if (this.showAuth) {
        Column() {
          this.AuthDialog()
        }.position({ x: 0, y: 0 }).width('100%').height('100%').zIndex(1000)
      }
    }.width('100%').height('100%').backgroundColor('#F6F8FF')
  }
}
