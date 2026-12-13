// 明标尺 · 原生应用（ArkTS，无 WebView）
// 产品定位：AI 辅助评审工作台。文件录入 → 解析评分 → 供应商画像 → 证据回链 → 本机持久化。

import { LocalStore } from '../utils/Store';
import { Hy4Client, AiConfig, ChatMessage } from '../utils/Hy4Client';
import { HuaweiAuth } from '../utils/HuaweiAuth';
import { AiExporter } from '../utils/AiExporter';
import { common } from '@kit.AbilityKit';
import { picker } from '@kit.CoreFileKit';

// ===== AI 功能总开关（上架审核期临时关闭；改 true 即恢复） =====
const AI_ENABLED: boolean = false;

interface Supplier {
  id: string;
  name: string;
  kind: string;
  score: number;
  price: string;
  advantage: string;
  risk: string;
  conclusion: string;
  fileName: string;
  note: string;
}

interface ScoreRow {
  name: string;
  full: number;
  a: number;
  b: number;
  c: number;
  evidence: string;
  source: string;
}

// 投标文件：名称来自用户填写或实际选择的文件，评审数据全部来自用户录入
interface BidderDoc {
  name: string;
  fileName: string;
  fileUri: string;
  price: string;
  qualified: boolean;
  performed: boolean;
  solution: boolean;
  note: string;
}

interface ReviewProject {
  id: string;
  name: string;
  date: string;
  stage: string;
  bidders: number;
  items: number;
  score: number;
  risks: number;
  tender: string;
  docs: BidderDoc[];
  rows: ScoreRow[];
}

@Entry
@Component
struct Index {
  @State activeTab: number = 0;
  @State view: number = 0; // 0=工作台 1=新建评审 2=评审结果 3=供应商画像 4=我的
  @State projectName: string = '';
  @State tenderName: string = '';
  @State tenderUri: string = '';
  @State bidderDraft: string = '';
  @State bidders: string[] = [];
  @State bidderDocs: BidderDoc[] = [];
  @State bidderPrice: string = '';
  @State bidderNote: string = '';
  @State qualified: boolean = false;
  @State performed: boolean = false;
  @State solution: boolean = false;
  @State autoRule: boolean = true;
  @State makeProfile: boolean = true;
  @State evidenceLink: boolean = true;
  @State projects: ReviewProject[] = [];
  @State current: ReviewProject | null = null;
  @State supplierId: string = 'C';
  @State pipelineStep: number = 0;
  @State pipelineText: string = '等待开始评审';
  @State hy4Text: string = '';
  private exporter: AiExporter = new AiExporter();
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
  private ai: Hy4Client = new Hy4Client('mingbiaochi');
  private auth: HuaweiAuth = new HuaweiAuth();
  private readonly K_PROJECTS: string = 'mbc_projects_v2';
  private readonly K_PRIVACY: string = 'privacy_agreed_v1';
  private toastTimer: number = -1;

  @State suppliers: Supplier[] = [];

  @State scoreRows: ScoreRow[] = [];

  aboutToAppear(): void {
    const app = getContext(this) as common.UIAbilityContext;
    this.store.init(app, 'mingbiaochi_data').then(() => {
      this.store.load(this.K_PROJECTS, '[]').then((raw: string) => {
        try {
          const saved = JSON.parse(raw) as ReviewProject[];
          if (saved.length > 0) { this.projects = saved; }
        } catch (e) {
          this.projects = [];
        }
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

  persist(): void {
    this.store.save(this.K_PROJECTS, JSON.stringify(this.projects));
  }

  agreePrivacy(): void {
    if (!this.privacyChecked) {
      this.toast('请先阅读并勾选同意隐私政策与用户协议');
      return;
    }
    this.store.save(this.K_PRIVACY, '1');
    this.showPrivacy = false;
  }

  newReview(): void {
    this.projectName = '';
    this.tenderName = '';
    this.tenderUri = '';
    this.bidderDraft = '';
    this.bidders = [];
    this.bidderDocs = [];
    this.bidderPrice = '';
    this.bidderNote = '';
    this.qualified = false;
    this.performed = false;
    this.solution = false;
    this.suppliers = [];
    this.scoreRows = [];
    this.hy4Text = '';
    this.pipelineStep = 0;
    this.pipelineText = '等待开始评审';
    this.view = 1;
    this.activeTab = 1;
  }

  async pickTender(): Promise<void> {
    try {
      const options = new picker.DocumentSelectOptions();
      options.fileSuffixFilters = ['招标文件 (.pdf, .doc, .docx)|.pdf,.doc,.docx'];
      const documentPicker = new picker.DocumentViewPicker();
      const uris: string[] = await documentPicker.select(options);
      if (uris.length === 0) { return; }
      const uri: string = uris[0];
      let name: string = uri.substring(uri.lastIndexOf('/') + 1);
      if (name.length === 0) { name = '已选择招标文件'; }
      try { name = decodeURIComponent(name); } catch (e) {}
      const q: number = name.indexOf('?');
      if (q >= 0) { name = name.substring(0, q); }
      this.tenderName = name;
      this.tenderUri = uri;
      this.toast('已载入招标文件：' + name);
    } catch (e) {
      this.toast('已取消选择或文件读取失败');
    }
  }

  addBidder(name: string): void {
    const clean = name.trim();
    if (clean.length === 0) { this.toast('请先填写投标人名称'); return; }
    if (this.bidders.indexOf(clean) >= 0) { this.toast('该投标人已加入'); return; }
    const doc: BidderDoc = {
      name: clean,
      fileName: '',
      fileUri: '',
      price: this.bidderPrice.trim(),
      qualified: this.qualified,
      performed: this.performed,
      solution: this.solution,
      note: this.bidderNote.trim()
    };
    this.bidders = this.bidders.concat([clean]);
    this.bidderDocs = this.bidderDocs.concat([doc]);
    this.bidderDraft = '';
    this.bidderPrice = '';
    this.bidderNote = '';
    this.qualified = false;
    this.performed = false;
    this.solution = false;
    this.toast('已加入投标人：' + clean);
  }

  async pickBidderFiles(): Promise<void> {
    try {
      const options = new picker.DocumentSelectOptions();
      options.fileSuffixFilters = ['投标文件 (.pdf, .doc, .docx)|.pdf,.doc,.docx'];
      options.maxSelectNumber = 9;
      const uris: string[] = await new picker.DocumentViewPicker().select(options);
      if (uris.length === 0) { return; }
      let added: number = 0;
      const names: string[] = this.bidders.slice();
      const docs: BidderDoc[] = this.bidderDocs.slice();
      for (const uri of uris) {
        let name: string = uri.substring(uri.lastIndexOf('/') + 1);
        try { name = decodeURIComponent(name); } catch (e) {}
        const q: number = name.indexOf('?');
        if (q >= 0) { name = name.substring(0, q); }
        const dot: number = name.lastIndexOf('.');
        const clean: string = (dot > 0 ? name.substring(0, dot) : name).trim();
        if (clean.length === 0 || names.indexOf(clean) >= 0) { continue; }
        const doc: BidderDoc = {
          name: clean, fileName: name, fileUri: uri, price: '',
          qualified: false, performed: false, solution: false, note: ''
        };
        names.push(clean);
        docs.push(doc);
        added++;
      }
      this.bidders = names;
      this.bidderDocs = docs;
      this.toast(added > 0 ? '已导入 ' + added + ' 份投标文件，请补充报价与响应信息' : '所选文件已存在');
    } catch (e) {
      this.toast('文件读取失败，请重试');
    }
  }

  removeBidder(idx: number): void {
    this.bidders = this.bidders.filter((_: string, i: number) => i !== idx);
    this.bidderDocs = this.bidderDocs.filter((_: BidderDoc, i: number) => i !== idx);
  }

  priceNumber(doc: BidderDoc): number {
    const raw: string = doc.price.replace(/[^0-9.]/g, '');
    const v: number = Number.parseFloat(raw);
    return Number.isFinite(v) && v > 0 ? v : 0;
  }

  // 评分完全按用户录入的数据计算：报价 30、资质 25、业绩 20、方案 25
  scoreOf(doc: BidderDoc, minPrice: number): number {
    let score: number = 0;
    if (minPrice > 0 && this.priceNumber(doc) > 0) {
      score += 30 * minPrice / this.priceNumber(doc);
    }
    if (doc.qualified) { score += 25; }
    if (doc.performed) { score += 20; }
    if (doc.solution) { score += 25; }
    return Math.round(score * 10) / 10;
  }

  fieldAt(doc: BidderDoc | undefined, idx: number): number {
    if (doc === undefined) { return 0; }
    if (idx === 1) { return doc.qualified ? 25 : 0; }
    if (idx === 2) { return doc.performed ? 20 : 0; }
    if (idx === 3) { return doc.solution ? 25 : 0; }
    return 0;
  }

  rebuildFromDocs(docs: BidderDoc[]): void {
    let minPrice: number = 0;
    for (const d of docs) {
      const p: number = this.priceNumber(d);
      if (p > 0 && (minPrice === 0 || p < minPrice)) { minPrice = p; }
    }
    const list: Supplier[] = [];
    for (let i = 0; i < docs.length; i++) {
      const d: BidderDoc = docs[i];
      const score: number = this.scoreOf(d, minPrice);
      const risks: string[] = [];
      if (this.priceNumber(d) === 0) { risks.push('报价待补充'); }
      if (!d.qualified) { risks.push('资质待确认'); }
      if (!d.performed) { risks.push('业绩待确认'); }
      if (!d.solution) { risks.push('方案待确认'); }
      list.push({
        id: String.fromCharCode(65 + i),
        name: d.name,
        kind: risks.length === 0 ? '响应完整' : '待补充 ' + risks.length + ' 项',
        score: score,
        price: this.priceNumber(d) > 0 ? '¥' + this.priceNumber(d).toFixed(2) : '未填写报价',
        advantage: d.note.length > 0 ? d.note : (risks.length === 0 ? '报价与响应信息完整' : '已录入基本信息'),
        risk: risks.length > 0 ? risks.join('、') : '无待核验项',
        conclusion: '按用户录入的报价与响应信息计算，得分 ' + score.toFixed(1) + ' 分；' +
          (risks.length > 0 ? '请先补充或确认：' + risks.join('、') + '。' : '各项响应信息完整。'),
        fileName: d.fileName,
        note: d.note
      });
    }
    this.suppliers = list;
    const d0: BidderDoc | undefined = docs[0];
    const d1: BidderDoc | undefined = docs[1];
    const d2: BidderDoc | undefined = docs[2];
    const missingPrice: boolean = docs.some((d: BidderDoc) => this.priceNumber(d) === 0);
    this.scoreRows = [
      {
        name: '投标报价', full: 30,
        a: minPrice > 0 && d0 !== undefined && this.priceNumber(d0) > 0 ? Math.round(30 * minPrice / this.priceNumber(d0) * 100) / 100 : 0,
        b: minPrice > 0 && d1 !== undefined && this.priceNumber(d1) > 0 ? Math.round(30 * minPrice / this.priceNumber(d1) * 100) / 100 : 0,
        c: minPrice > 0 && d2 !== undefined && this.priceNumber(d2) > 0 ? Math.round(30 * minPrice / this.priceNumber(d2) * 100) / 100 : 0,
        evidence: missingPrice ? '待确认' : '已计算',
        source: '最低有效报价得 30 分，其余按「最低报价 ÷ 本方报价 × 30」计算'
      },
      {
        name: '资质响应', full: 25,
        a: this.fieldAt(d0, 1), b: this.fieldAt(d1, 1), c: this.fieldAt(d2, 1),
        evidence: docs.some((d: BidderDoc) => !d.qualified) ? '待确认' : '已确认',
        source: '按录入时勾选的「资质齐全」判定，未勾选需人工确认'
      },
      {
        name: '同类业绩', full: 20,
        a: this.fieldAt(d0, 2), b: this.fieldAt(d1, 2), c: this.fieldAt(d2, 2),
        evidence: docs.some((d: BidderDoc) => !d.performed) ? '待确认' : '已确认',
        source: '按录入时勾选的「同类业绩」判定，未勾选需人工确认'
      },
      {
        name: '方案完整性', full: 25,
        a: this.fieldAt(d0, 3), b: this.fieldAt(d1, 3), c: this.fieldAt(d2, 3),
        evidence: docs.some((d: BidderDoc) => !d.solution) ? '待确认' : '已确认',
        source: '按录入时勾选的「方案完整」判定，未勾选需人工确认'
      }
    ];
  }

  confirmRow(idx: number): void {
    const row: ScoreRow | undefined = this.scoreRows[idx];
    if (row === undefined) { return; }
    const rows: ScoreRow[] = this.scoreRows.slice();
    rows[idx] = {
      name: row.name, full: row.full, a: row.a, b: row.b, c: row.c,
      evidence: '已确认', source: row.source
    };
    this.scoreRows = rows;
    if (this.current !== null) {
      const updated: ReviewProject = {
        id: this.current.id, name: this.current.name, date: this.current.date,
        stage: rows.every((r: ScoreRow) => r.evidence !== '待确认') ? '已完成' : '待确认',
        bidders: this.current.bidders, items: rows.length,
        score: this.current.score, risks: rows.filter((r: ScoreRow) => r.evidence === '待确认').length,
        tender: this.current.tender, docs: this.bidderDocs, rows: rows
      };
      this.current = updated;
      this.projects = this.projects.map((p: ReviewProject) => p.id === updated.id ? updated : p);
      this.persist();
    }
    this.toast(row.name + ' 已人工确认');
  }

  runReview(): void {
    if (this.projectName.trim().length === 0) { this.toast('请填写评审项目名称'); return; }
    if (this.tenderName.trim().length === 0) { this.toast('请先载入或填写招标文件'); return; }
    if (this.bidderDocs.length === 0) { this.toast('请至少加入 1 家投标人'); return; }
    if (this.bidderDocs.some((d: BidderDoc) => this.priceNumber(d) === 0)) {
      this.toast('请为每家投标人填写报价');
      return;
    }

    this.rebuildFromDocs(this.bidderDocs);
    let minPrice: number = 0;
    let bestScore: number = 0;
    for (const d of this.bidderDocs) {
      const p: number = this.priceNumber(d);
      if (p > 0 && (minPrice === 0 || p < minPrice)) { minPrice = p; }
      const s: number = this.scoreOf(d, minPrice);
      if (s > bestScore) { bestScore = s; }
    }
    const pending: number = this.scoreRows.filter((r: ScoreRow) => r.evidence === '待确认').length;
    const now = new Date();
    const date = now.getFullYear() + '-' + (now.getMonth() + 1) + '-' + now.getDate() +
      ' ' + now.getHours() + ':' + now.getMinutes();
    const project: ReviewProject = {
      id: date.replace(/[^0-9]/g, '') + this.projects.length,
      name: this.projectName.trim(),
      date: date,
      stage: pending > 0 ? '待确认' : '已完成',
      bidders: this.bidderDocs.length,
      items: this.scoreRows.length,
      score: bestScore,
      risks: pending,
      tender: this.tenderName,
      docs: this.bidderDocs,
      rows: this.scoreRows
    };
    this.current = project;
    this.view = 2;
    this.activeTab = 2;
    this.pipelineStep = 1;
    this.pipelineText = '[00.0s] 接收招标文件：' + this.tenderName + '；投标文件 ' + this.bidderDocs.length + ' 份';
    setTimeout(() => {
      this.pipelineStep = 2;
      this.pipelineText = '[00.4s] 读取录入的报价、资质、业绩与方案响应信息';
    }, 380);
    setTimeout(() => {
      this.pipelineStep = 3;
      this.pipelineText = '[00.8s] 按公开规则计算价格分与响应分';
    }, 760);
    setTimeout(() => {
      this.pipelineStep = 4;
      this.pipelineText = '[01.2s] ' + this.scoreRows.length + ' 项评分完成，' + pending + ' 项建议人工确认';
      this.projects = [project].concat(this.projects);
      this.persist();
      this.toast('评审完成，结果已保存到本机');
    }, 1120);
  }

  openProject(p: ReviewProject): void {
    this.current = p;
    this.tenderName = p.tender === undefined ? '' : p.tender;
    this.bidderDocs = p.docs === undefined ? [] : p.docs;
    this.bidders = this.bidderDocs.map((d: BidderDoc) => d.name);
    this.scoreRows = p.rows === undefined ? [] : p.rows;
    this.rebuildFromDocs(this.bidderDocs);
    if (this.scoreRows.length > 0 && p.rows !== undefined) { this.scoreRows = p.rows; }
    this.pipelineStep = 4;
    this.pipelineText = '已打开本机保存的评审结果';
    this.hy4Text = '';
    this.view = 2;
    this.activeTab = 2;
  }

  openSupplier(id: string): void {
    this.supplierId = id;
    this.view = 3;
  }

  currentSupplier(): Supplier {
    const found = this.suppliers.find((s: Supplier) => s.id === this.supplierId);
    if (found !== undefined) { return found; }
    if (this.suppliers.length > 0) { return this.suppliers[0]; }
    // 本机尚无供应商数据时返回占位对象，避免画像页访问 undefined 崩溃
    const empty: Supplier = {
      id: '--', name: '暂无供应商', kind: '请在评审中录入投标人', score: 0,
      price: '--', advantage: '暂无', risk: '暂无', conclusion: '本机暂无评审数据',
      fileName: '', note: ''
    };
    return empty;
  }

  currentDoc(): BidderDoc | undefined {
    const idx: number = this.suppliers.findIndex((s: Supplier) => s.id === this.supplierId);
    return idx >= 0 ? this.bidderDocs[idx] : undefined;
  }

  async makeHy4Conclusion(): Promise<void> {
    if (this.current === null) { this.toast('请先打开一个评审项目'); return; }
    const verified: boolean = await this.auth.isVerified();
    if (!verified) {
      this.showAuth = true;
      return;
    }
    this.aiBusy = true;
    const top: Supplier = this.currentSupplier();
    const messages: ChatMessage[] = [
      {
        role: 'system',
        content: '你是招投标辅助评审助手。仅基于用户提供的供应商预评分信息，给出简短的综合结论、优先核验项与风险提示。不要编造未提供的信息，不要给出最终定标结论。'
      },
      {
        role: 'user',
        content: '候选人：' + top.name + '，综合预评分：' + top.score.toFixed(1) + '，主要优势：' + top.advantage + '，待核验风险：' + top.risk + '。请给出结论。'
      }
    ];
    try {
      const answer: string = await this.ai.ask(messages);
      this.hy4Text = answer + '\n\n【AI生成】本内容由人工智能生成，仅供参考，请以原始招标文件与人工复核为准。';
      this.toast('AI 结论已生成');
    } catch (e) {
      this.toast('AI 服务暂时不可用，请稍后重试');
    } finally {
      this.aiBusy = false;
    }
  }

  // 导出 AI 生成内容为带隐式标识的文件（文件名 AI生成 前缀 + 文件首部标识块）
  async exportHy4(): Promise<void> {
    if (this.hy4Text.length === 0) {
      this.toast('请先生成 AI 结论');
      return;
    }
    try {
      const ok: boolean = await this.exporter.exportText('评审结论', this.hy4Text, '明标尺');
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

  progressWidth(step: number): string {
    if (this.pipelineStep <= 0) { return '0%'; }
    return (this.pipelineStep * 25) + '%';
  }

  @Builder
  BrandHeader() {
    Row() {
      Column() {
        Text('M').fontSize(20).fontWeight(FontWeight.Bolder).fontColor(Color.White)
      }.width(38).height(38).borderRadius(10).backgroundColor('#4A66F5').justifyContent(FlexAlign.Center)
      Column() {
          Text('明标尺').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#16203A')
        Text(AI_ENABLED ? 'AI 辅助评审 · 本机工作台' : '招标文件辅助评审 · 本机工作台')
          .fontSize(10).fontColor('#8A94A8').letterSpacing(1)
      }.alignItems(HorizontalAlign.Start).margin({ left: 10 })
    }.width('100%').padding({ top: 14, bottom: 14 })
  }

  @Builder
  Workbench() {
    Column() {
      Row() {
        Column() {
          Text('我的评审').fontSize(20).fontWeight(FontWeight.Bold).fontColor('#16203A')
          Text('招标文件与投标文件，在同一工作台内完成评审').fontSize(11).fontColor('#8A94A8')
        }.alignItems(HorizontalAlign.Start)
        Row() {
          Text('+ 新建评审').fontSize(12).fontWeight(FontWeight.Bold).fontColor(Color.White)
        }.padding({ left: 14, right: 14, top: 9, bottom: 9 })
          .backgroundColor('#4A66F5').borderRadius(9).margin({ left: 'auto' })
          .onClick(() => this.newReview())
      }.width('100%')

      Row() {
        Column() {
          Text(this.projects.length.toString()).fontSize(24).fontWeight(FontWeight.Bold).fontColor('#4A66F5')
          Text('评审项目').fontSize(10).fontColor('#8A94A8')
        }.layoutWeight(1)
        Column() {
          Text(this.projects.length > 0 ? this.projects[0].items.toString() : '--')
            .fontSize(24).fontWeight(FontWeight.Bold).fontColor('#1BA97B')
          Text('最近评分项').fontSize(10).fontColor('#8A94A8')
        }.layoutWeight(1)
        Column() {
          Text(this.projects.length > 0 ? this.projects[0].risks.toString() : '--')
            .fontSize(24).fontWeight(FontWeight.Bold).fontColor('#D1493F')
          Text('待确认风险').fontSize(10).fontColor('#8A94A8')
        }.layoutWeight(1)
      }.width('100%').padding(16).backgroundColor(Color.White).borderRadius(14).margin({ top: 14 })

      Column() {
        Text('快捷入口').fontSize(14).fontWeight(FontWeight.Bold).fontColor('#16203A').width('100%')
        Row() {
          Column() {
            Text('扫').fontSize(16).fontWeight(FontWeight.Bold).fontColor('#4A66F5')
            Text('纸质标书电子化').fontSize(10).fontColor('#626D92').margin({ top: 5 })
          }.layoutWeight(1).padding(12).backgroundColor('#EEF2FF').borderRadius(10).margin({ right: 5 })
          .onClick(() => { this.toast('请导入纸质标书的电子文件'); this.newReview(); })
          Column() {
            Text('证').fontSize(16).fontWeight(FontWeight.Bold).fontColor('#1BA97B')
            Text('证书有效期核验').fontSize(10).fontColor('#626D92').margin({ top: 5 })
          }.layoutWeight(1).padding(12).backgroundColor('#E9F8F2').borderRadius(10).margin({ left: 5 })
          .onClick(() => { this.toast('请登记资质信息，核验结果将写入评审报告'); this.newReview(); })
        }.width('100%').margin({ top: 10 })
      }.width('100%').padding(14).backgroundColor(Color.White).borderRadius(14).margin({ top: 12 })

      if (this.projects.length === 0) {
        Column() {
          Text('还没有评审项目').fontSize(13).fontColor('#8A94A8')
          Text('点右上角「新建评审」，从招标文件和投标文件开始').fontSize(11).fontColor('#A8B0C4').margin({ top: 6 })
        }.width('100%').padding(28).backgroundColor(Color.White).borderRadius(14).margin({ top: 12 })
      } else {
        ForEach(this.projects, (p: ReviewProject) => {
          Column() {
            Row() {
              Text(p.name).fontSize(14).fontWeight(FontWeight.Bold).fontColor('#22304D').layoutWeight(1)
              Text(p.stage).fontSize(10).fontColor(p.stage === '已完成' ? '#1BA97B' : '#E8942A')
            }.width('100%')
            Row() {
              Text(p.date).fontSize(10).fontColor('#A8B0C4')
              Text(p.bidders + '家 · ' + p.items + '项 · ' + p.risks + '项待确认')
                .fontSize(10).fontColor('#8A94A8').margin({ left: 'auto' })
            }.width('100%').margin({ top: 8 })
          }.width('100%').padding(14).backgroundColor(Color.White).borderRadius(12).margin({ top: 10 })
          .onClick(() => this.openProject(p))
        })
      }
    }.width('100%')
  }

  @Builder
  NewReview() {
    Column() {
      Row() {
        Text('‹ 返回').fontSize(13).fontColor('#4A66F5').onClick(() => { this.view = 0; this.activeTab = 0; })
      }.width('100%').padding({ bottom: 10 })
      Text('新建辅助评审').fontSize(20).fontWeight(FontWeight.Bold).fontColor('#16203A').width('100%')
      Text('招标文件、投标文件与评分结果，在当前工作台内完成').fontSize(11).fontColor('#8A94A8')
        .width('100%').margin({ top: 4, bottom: 14 })

      Text('评审项目名称').fontSize(11).fontColor('#8A94A8').width('100%')
      TextInput({ placeholder: '例如：数字化采购平台建设项目', text: this.projectName })
        .height(44).fontSize(13).backgroundColor(Color.White).borderRadius(10)
        .border({ width: 1, color: '#E4E9F7' }).padding({ left: 12 }).margin({ top: 6 })
        .onChange((v: string) => { this.projectName = v; })

      Text('招标文件').fontSize(11).fontColor('#8A94A8').width('100%').margin({ top: 16 })
      Row() {
        Column() {
          Text('招').fontSize(16).fontWeight(FontWeight.Bold).fontColor(Color.White)
        }.width(38).height(38).borderRadius(10).backgroundColor('#173DFF').justifyContent(FlexAlign.Center)
        Column() {
          Text(this.tenderName.length > 0 ? this.tenderName : '从本机选择招标文件')
            .fontSize(12).fontWeight(FontWeight.Bold).fontColor('#22304D')
          Text(this.tenderUri.length > 0 ? '已从本机读取真实文件 · 支持 PDF / DOC / DOCX'
            : '支持 PDF / DOC / DOCX · 点击右侧「选择文件」').fontSize(10).fontColor('#8A94A8').margin({ top: 4 })
        }.alignItems(HorizontalAlign.Start).layoutWeight(1).margin({ left: 10 })
        Text('选择文件').fontSize(11).fontColor('#4A66F5').onClick(() => { this.pickTender(); })
      }.width('100%').padding(12).backgroundColor(Color.White).borderRadius(10).margin({ top: 6 })

      Row() {
        Text('投标文件').fontSize(11).fontColor('#8A94A8').layoutWeight(1)
        Text('从本机导入').fontSize(11).fontColor('#4A66F5').onClick(() => { this.pickBidderFiles(); })
      }.width('100%').margin({ top: 16 })
      Text('可一次选择多份 PDF / DOC / DOCX，文件名将作为投标人名称；也可在下方手动录入。')
        .fontSize(10).fontColor('#A8B0C4').lineHeight(16).width('100%')

      Column() {
        Row() {
          TextInput({ placeholder: '投标人名称', text: this.bidderDraft })
            .height(42).fontSize(12).layoutWeight(1).backgroundColor('#FFFFFF').borderRadius(8)
            .border({ width: 1, color: '#E4E9F7' }).padding({ left: 10 })
            .onChange((v: string) => { this.bidderDraft = v; })
          Row() {
            Text('添加').fontSize(12).fontWeight(FontWeight.Bold).fontColor(Color.White)
          }.width(58).height(42).backgroundColor('#4A66F5').borderRadius(8).justifyContent(FlexAlign.Center)
            .margin({ left: 8 }).onClick(() => this.addBidder(this.bidderDraft))
        }.width('100%')
        TextInput({ placeholder: '投标报价（元），例如 1928000', text: this.bidderPrice })
          .height(42).fontSize(12).width('100%').backgroundColor('#FFFFFF').borderRadius(8)
          .border({ width: 1, color: '#E4E9F7' }).padding({ left: 10 }).margin({ top: 8 })
          .onChange((v: string) => { this.bidderPrice = v; })
        TextInput({ placeholder: '响应说明（可选）：资质、业绩、方案要点', text: this.bidderNote })
          .height(42).fontSize(12).width('100%').backgroundColor('#FFFFFF').borderRadius(8)
          .border({ width: 1, color: '#E4E9F7' }).padding({ left: 10 }).margin({ top: 8 })
          .onChange((v: string) => { this.bidderNote = v; })
        Row() {
          Text('资质齐全 ' + (this.qualified ? '✓' : '○')).fontSize(10).fontColor(this.qualified ? '#1BA97B' : '#8A94A8')
            .onClick(() => { this.qualified = !this.qualified; })
          Text('同类业绩 ' + (this.performed ? '✓' : '○')).fontSize(10).fontColor(this.performed ? '#1BA97B' : '#8A94A8')
            .margin({ left: 12 }).onClick(() => { this.performed = !this.performed; })
          Text('方案完整 ' + (this.solution ? '✓' : '○')).fontSize(10).fontColor(this.solution ? '#1BA97B' : '#8A94A8')
            .margin({ left: 12 }).onClick(() => { this.solution = !this.solution; })
        }.width('100%').margin({ top: 10 })
      }.width('100%').padding(12).backgroundColor(Color.White).borderRadius(10).margin({ top: 6 })

      if (this.bidderDocs.length > 0) {
        ForEach(this.bidderDocs, (d: BidderDoc, i: number) => {
          Column() {
            Row() {
              Text((i + 1) + '. ' + d.name).fontSize(11).fontColor('#414E6B').layoutWeight(1)
              Text('移除').fontSize(10).fontColor('#D1493F').onClick(() => this.removeBidder(i))
            }.width('100%')
            Text((d.fileName.length > 0 ? '文件：' + d.fileName + ' · ' : '') +
              (this.priceNumber(d) > 0 ? '报价 ¥' + this.priceNumber(d).toFixed(2) : '报价未填写') +
              ' · 资质' + (d.qualified ? '齐全' : '待确认') +
              ' · 业绩' + (d.performed ? '有' : '待确认') +
              ' · 方案' + (d.solution ? '完整' : '待确认'))
              .fontSize(9).fontColor('#8A94A8').lineHeight(15).width('100%').margin({ top: 4 })
          }.width('100%').padding(10).backgroundColor(Color.White).borderRadius(8).margin({ top: 6 })
        })
      }

      Column() {
        Text('评分规则（按用户录入数据计算）').fontSize(11).fontWeight(FontWeight.Bold).fontColor('#414E6B').width('100%')
        Text('报价 30 分：最低有效报价得满分，其余按「最低报价 ÷ 本方报价 × 30」计算。资质响应 25 分、同类业绩 20 分、方案完整性 25 分，按录入时的勾选结果判定。未填或未勾选的项目标记为「待确认」，可在评审结果页逐项人工确认后保存。')
          .fontSize(10).fontColor('#8A94A8').lineHeight(17).width('100%').margin({ top: 6 })
      }.width('100%').padding(12).backgroundColor('#EEF2FF').borderRadius(10).margin({ top: 12 })

      Row() {
        Text('开始辅助评审').fontSize(14).fontWeight(FontWeight.Bold).fontColor(Color.White)
      }.width('100%').height(48).backgroundColor('#4A66F5').borderRadius(11)
        .justifyContent(FlexAlign.Center).margin({ top: 18 }).onClick(() => this.runReview())
    }.width('100%')
  }

  @Builder
  ResultView() {
    Column() {
      Row() {
        Text('‹ 返回工作台').fontSize(13).fontColor('#4A66F5').onClick(() => { this.view = 0; this.activeTab = 0; })
      }.width('100%').padding({ bottom: 10 })
      if (this.current !== null) {
        Text(this.current.name).fontSize(20).fontWeight(FontWeight.Bold).fontColor('#16203A').width('100%')
        Text(this.current.date + ' · ' + this.current.bidders + '家投标人 · ' + this.current.items + '项评分标准')
          .fontSize(10).fontColor('#A8B0C4').width('100%').margin({ top: 4 })
        Text('招标文件：' + this.current.tender)
          .fontSize(10).fontColor('#536279').width('100%').margin({ top: 6 })
        Text('投标人：' + this.bidderDocs.map((d: BidderDoc) => d.name).join('、'))
          .fontSize(10).fontColor('#536279').lineHeight(16).width('100%').margin({ top: 3 })

        Column() {
          Row() {
            Text('解析流水线').fontSize(13).fontWeight(FontWeight.Bold).fontColor('#22304D')
            Text(this.pipelineStep >= 4 ? '已完成' : '进行中').fontSize(10).fontColor(this.pipelineStep >= 4 ? '#1BA97B' : '#E8942A')
              .margin({ left: 'auto' })
          }.width('100%')
          Row().width('100%').height(7).backgroundColor('#E8EDF5').borderRadius(4).margin({ top: 10 })
          Row().width(this.progressWidth(this.pipelineStep)).height(7).backgroundColor('#4A66F5').borderRadius(4).margin({ top: -7 })
          Text(this.pipelineText).fontSize(10).fontColor('#536279').lineHeight(18).width('100%').margin({ top: 12 })
        }.width('100%').padding(14).backgroundColor(Color.White).borderRadius(12).margin({ top: 14 })

        Text('供应商预评分').fontSize(15).fontWeight(FontWeight.Bold).fontColor('#16203A')
          .width('100%').margin({ top: 18, bottom: 8 })
        ForEach(this.suppliers, (s: Supplier) => {
          Row() {
            Column() {
              Text(s.id).fontSize(17).fontWeight(FontWeight.Bold).fontColor(Color.White)
            }.width(36).height(36).borderRadius(10)
              .backgroundColor(s.id === 'C' ? '#1BA97B' : '#4A66F5').justifyContent(FlexAlign.Center)
            Column() {
              Text(s.name + ' · ' + s.kind).fontSize(12).fontWeight(FontWeight.Bold).fontColor('#22304D')
              Text(s.price + (s.fileName.length > 0 ? ' · ' + s.fileName : '')).fontSize(10).fontColor('#626D92').margin({ top: 4 })
            }.layoutWeight(1).alignItems(HorizontalAlign.Start).margin({ left: 10 })
            Text(s.score.toFixed(1)).fontSize(18).fontWeight(FontWeight.Bold)
              .fontColor(s.id === 'C' ? '#1BA97B' : '#22304D')
            Text('画像 →').fontSize(10).fontColor('#4A66F5').margin({ left: 8 }).onClick(() => this.openSupplier(s.id))
          }.width('100%').padding(12).backgroundColor(Color.White).borderRadius(10).margin({ bottom: 8 })
        })

      // AI 生成功能临时屏蔽（上架审核期）。恢复：把文件顶部 AI_ENABLED 改为 true。
      if (AI_ENABLED) {
        Row() {
          Text(this.aiBusy ? 'AI 正在生成中…' : 'AI 生成结论（混元）')
            .fontSize(12).fontWeight(FontWeight.Bold).fontColor(Color.White)
        }.width('100%').height(40).backgroundColor('#7054E0').borderRadius(10)
          .justifyContent(FlexAlign.Center).margin({ top: 8 }).onClick(() => { this.makeHy4Conclusion(); })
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


        Text('评分项横向对比').fontSize(15).fontWeight(FontWeight.Bold).fontColor('#16203A')
          .width('100%').margin({ top: 18, bottom: 8 })
        ForEach(this.scoreRows, (r: ScoreRow, idx: number) => {
          Column() {
            Row() {
              Text(r.name).fontSize(12).fontWeight(FontWeight.Bold).fontColor('#22304D').layoutWeight(1)
              Text(r.evidence).fontSize(10).fontColor(r.evidence === '待确认' ? '#E8942A' : '#1BA97B')
              if (r.evidence === '待确认') {
                Text('人工确认').fontSize(10).fontColor('#4A66F5').margin({ left: 10 })
                  .onClick(() => this.confirmRow(idx))
              }
            }.width('100%')
            Row() {
              Text('满分 ' + r.full).fontSize(10).fontColor('#8A94A8').layoutWeight(1)
              Text('A ' + r.a).fontSize(10).fontColor('#626D92').layoutWeight(1)
              Text('B ' + r.b).fontSize(10).fontColor('#626D92').layoutWeight(1)
              Text('C ' + r.c).fontSize(10).fontColor('#626D92').layoutWeight(1)
            }.width('100%').margin({ top: 6 })
            Text('依据：' + r.source).fontSize(9).fontColor('#8A94A8').lineHeight(15).width('100%').margin({ top: 6 })
          }.width('100%').padding(12).backgroundColor(Color.White).borderRadius(10).margin({ bottom: 8 })
        })
      }
    }.width('100%')
  }

  @Builder
  SupplierProfile() {
    Column() {
      Row() {
        Text('‹ 返回评审结果').fontSize(13).fontColor('#4A66F5').onClick(() => { this.view = 2; })
      }.width('100%').padding({ bottom: 10 })
      Column() {
        Row() {
          Column() {
            Text(this.currentSupplier().id).fontSize(22).fontWeight(FontWeight.Bold).fontColor(Color.White)
          }.width(50).height(50).borderRadius(12).backgroundColor('#173DFF').justifyContent(FlexAlign.Center)
          Column() {
            Text('SUPPLIER PROFILE').fontSize(9).fontColor('#A9B8FF').letterSpacing(1)
            Text(this.currentSupplier().name).fontSize(20).fontWeight(FontWeight.Bold).fontColor(Color.White).margin({ top: 4 })
            Text(this.currentSupplier().kind).fontSize(10).fontColor('#C5D0E6').margin({ top: 3 })
          }.alignItems(HorizontalAlign.Start).layoutWeight(1).margin({ left: 12 })
          Column() {
            Text(this.currentSupplier().score.toFixed(1)).fontSize(28).fontWeight(FontWeight.Bold).fontColor(Color.White)
            Text('综合预评分').fontSize(9).fontColor('#C5D0E6')
          }.alignItems(HorizontalAlign.End)
        }.width('100%')
        Text(this.currentSupplier().conclusion).fontSize(12).fontColor('#E3E8FF').lineHeight(20)
          .width('100%').padding(12).backgroundColor('#06153433').borderRadius(10).margin({ top: 14 })
      }.width('100%').padding(18).backgroundColor('#0E2558').borderRadius(14)

      Row() {
        Column() {
          Text('投标报价').fontSize(10).fontColor('#8A94A8')
          Text(this.currentSupplier().price).fontSize(13).fontWeight(FontWeight.Bold).fontColor('#22304D').margin({ top: 4 })
        }.layoutWeight(1)
        Column() {
          Text('资质能力').fontSize(10).fontColor('#8A94A8')
          Text(this.currentDoc() !== undefined && this.currentDoc()!.qualified ? '25 / 25' : '0 / 25')
            .fontSize(13).fontWeight(FontWeight.Bold).fontColor('#22304D').margin({ top: 4 })
        }.layoutWeight(1)
        Column() {
          Text('同类业绩').fontSize(10).fontColor('#8A94A8')
          Text(this.currentDoc() !== undefined && this.currentDoc()!.performed ? '20 / 20' : '0 / 20')
            .fontSize(13).fontWeight(FontWeight.Bold).fontColor('#22304D').margin({ top: 4 })
        }.layoutWeight(1)
      }.width('100%').padding(14).backgroundColor(Color.White).borderRadius(12).margin({ top: 12 })

      Column() {
        Text('优势').fontSize(12).fontWeight(FontWeight.Bold).fontColor('#1BA97B')
        Text(this.currentSupplier().advantage).fontSize(11).fontColor('#414E6B').lineHeight(18).margin({ top: 4 })
      }.width('100%').padding(14).backgroundColor(Color.White).borderRadius(12).margin({ top: 10 })
      Column() {
        Text('风险与核验建议').fontSize(12).fontWeight(FontWeight.Bold).fontColor('#D1493F')
        Text(this.currentSupplier().risk).fontSize(11).fontColor('#414E6B').lineHeight(18).margin({ top: 4 })
        Text(this.currentDoc() !== undefined && this.currentDoc()!.fileName.length > 0
          ? '来源：' + this.currentDoc()!.fileName + '；请对照原件复核。'
          : '来源：用户在新建评审时录入的响应信息。')
          .fontSize(10).fontColor('#8A94A8').margin({ top: 6 })
      }.width('100%').padding(14).backgroundColor(Color.White).borderRadius(12).margin({ top: 10 })
    }.width('100%')
  }

  @Builder
  MineView() {
    Column() {
      Text('我的').fontSize(20).fontWeight(FontWeight.Bold).fontColor('#16203A').width('100%')
      Column() {
        Row() {
          Text('产品').fontSize(12).fontColor('#8A94A8')
          Text(AI_ENABLED ? '明标尺 · AI 辅助评审' : '明标尺 · 招标文件辅助评审')
            .fontSize(12).fontColor('#22304D').margin({ left: 'auto' })
        }.width('100%').margin({ bottom: 12 })
        Row() {
          Text('当前模式').fontSize(12).fontColor('#8A94A8')
          Text(AI_ENABLED ? '混元 AI · 云端已接入' : '本地评审 · 未启用 AI')
            .fontSize(12).fontColor('#1BA97B')
            .margin({ left: 'auto' })
        }.width('100%').margin({ bottom: 12 })
        Row() {
          Text('本地项目').fontSize(12).fontColor('#8A94A8')
          Text(this.projects.length.toString() + ' 个').fontSize(12).fontColor('#4A66F5').margin({ left: 'auto' })
        }.width('100%')
      }.width('100%').padding(16).backgroundColor(Color.White).borderRadius(14).margin({ top: 14 })

      // AI_DESC_HIDDEN — AI 服务说明随开关隐藏，恢复时 AI_ENABLED=true 即重现
      if (AI_ENABLED) {
      Text('AI 服务说明').fontSize(14).fontWeight(FontWeight.Bold).fontColor('#16203A')
        .width('100%').margin({ top: 18, bottom: 8 })
      Column() {
        Row() {
          Text('接入方式').fontSize(12).fontColor('#8A94A8')
          Text('云端服务 · 开箱即用').fontSize(12).fontColor('#22304D').margin({ left: 'auto' })
        }.width('100%').margin({ bottom: 10 })
        Text('AI 能力由官方服务端统一提供，无需填写 API Key，也无需进行任何额外配置。')
          .fontSize(10).fontColor('#8A94A8').lineHeight(17).width('100%')
        Text('首次使用 AI 功能前，需通过华为账号完成真实身份认证。')
          .fontSize(10).fontColor('#8A94A8').lineHeight(17).width('100%').margin({ top: 6 })
      }.width('100%').padding(14).backgroundColor(Color.White).borderRadius(12).margin({ top: 4 })
      }


      Text(AI_ENABLED
        ? '说明：招标文件与评分数据仅存本机；使用 AI 功能时，所选文本将加密传输至官方服务端处理。'
        : '说明：招标文件、投标信息与评分结果仅存本机，不上传服务器。')
        .fontSize(10).fontColor('#A8B0C4').lineHeight(18).width('100%').margin({ top: 12 })
    }.width('100%')
  }

  @Builder
  TabBar() {
    Row() {
      ForEach(['工作台', '新建评审', '评审结果', '画像', '我的'], (name: string, idx: number) => {
        Column() {
          Text(name).fontSize(10)
            .fontColor(this.activeTab === idx ? '#4A66F5' : '#98A2B6')
            .fontWeight(this.activeTab === idx ? FontWeight.Bold : FontWeight.Normal)
          if (this.activeTab === idx) {
            Row().width(16).height(3).backgroundColor('#4A66F5').borderRadius(2).margin({ top: 4 })
          }
        }.layoutWeight(1).height('100%').justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.activeTab = idx;
          if (idx === 0) { this.view = 0; }
          if (idx === 1) { this.newReview(); }
          if (idx === 2 && this.current !== null) { this.view = 2; }
          if (idx === 3) { this.view = 3; }
          if (idx === 4) { this.view = 4; }
        })
      })
    }.width('100%').height(58).backgroundColor(Color.White)
      .border({ width: { top: 1 }, color: '#EEF1F7' })
  }

  openPolicy(url: string): void {
    const ctx = getContext(this) as common.UIAbilityContext;
    ctx.startAbility({
      action: 'ohos.want.action.viewData',
      entities: ['entity.system.browsable'],
      uri: url
    });
  }

  @Builder
  PrivacyDialog() {
    Column() {
      Column() {
        Text('隐私政策与用户协议').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#16203A')
          .width('100%').textAlign(TextAlign.Center).margin({ top: 4, bottom: 16 })
        Text('欢迎使用明标尺。为保护你的权益，请先阅读并同意以下协议：')
          .fontSize(13).fontColor('#414E6B').lineHeight(21).width('100%')
        Row() {
          Text('《隐私政策》').fontSize(13).fontColor('#4A66F5')
            .onClick(() => this.openPolicy('https://www.absolutevalue.cn/legal/privacy.html'))
          Text(' 与 ').fontSize(13).fontColor('#8A94A8')
          Text('《用户协议》').fontSize(13).fontColor('#4A66F5')
            .onClick(() => this.openPolicy('https://www.absolutevalue.cn/legal/terms.html'))
        }.width('100%').margin({ top: 12 })

        Text('· 招标/投标文件与评分数据仅保存在你的设备本机，删除应用即清除。')
          .fontSize(11).fontColor('#8A94A8').lineHeight(18).width('100%').margin({ top: 14 })
        Text(AI_ENABLED ? '· 使用 AI 功能时，输入内容将加密传输至官方服务端处理，详见隐私政策。' : '· 本应用全部数据仅保存在你的设备本机，不上传服务器，详见隐私政策。')
          .fontSize(11).fontColor('#8A94A8').lineHeight(18).width('100%').margin({ top: 6 })

        Row() {
          Row() {
            if (this.privacyChecked) {
              Text('✓').fontSize(12).fontColor(Color.White)
            }
          }.width(18).height(18).borderRadius(4)
            .backgroundColor(this.privacyChecked ? '#4A66F5' : Color.Transparent)
            .border({ width: 1, color: this.privacyChecked ? '#4A66F5' : '#A8B0C4' })
            .justifyContent(FlexAlign.Center)
          Text('我已阅读并同意隐私政策与用户协议').fontSize(12).fontColor('#414E6B').margin({ left: 8 })
        }.width('100%').margin({ top: 18 })
          .onClick(() => { this.privacyChecked = !this.privacyChecked; })

        Row() {
          Text('同意并继续使用').fontSize(14).fontWeight(FontWeight.Bold).fontColor(Color.White)
        }.width('100%').height(44).borderRadius(10)
          .backgroundColor(this.privacyChecked ? '#4A66F5' : '#B9C4E8')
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
        }.width('100%').height(44).borderRadius(10).backgroundColor('#4A66F5')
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

  build() {
    Column() {
      Scroll() {
        Column() {
          this.BrandHeader()
          if (this.view === 0) { this.Workbench() }
          else if (this.view === 1) { this.NewReview() }
          else if (this.view === 2) { this.ResultView() }
          else if (this.view === 3) { this.SupplierProfile() }
          else { this.MineView() }
          Text('明标尺 · 绝对值 AI ｜ 招标/投标文件与评审结果仅存本机，删除应用即清除')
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
