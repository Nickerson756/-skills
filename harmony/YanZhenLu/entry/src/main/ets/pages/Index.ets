// 研真录 · 原生应用（ArkTS，无 WebView）
// 产品定位：管综 / 英语二真题备考。年份选卷 → 180 分钟模考 → 逐题助教 → 真格子写作 → 单词记事本 → 本机持久化。

import { LocalStore } from '../utils/Store';
import { Hy4Client, AiConfig, ChatMessage } from '../utils/Hy4Client';
import { HuaweiAuth } from '../utils/HuaweiAuth';
import { AiExporter } from '../utils/AiExporter';
import { common } from '@kit.AbilityKit';

// ===== AI 功能总开关（上架审核期临时关闭；改 true 即恢复） =====
const AI_ENABLED: boolean = false;

interface ExamQuestion {
  id: string;
  passage: string;
  year: number;
  subject: string;
  section: string;
  number: number;
  stem: string;
  options: string[];
  answer: number;
  analysis: string;
  method: string;
}

interface WordItem {
  word: string;
  meaning: string;
  phonetic: string;
  reason: string;
  state: number; // 0=待翻译 1=待复习 2=已掌握 3=内置参考
}

interface StudyState {
  yearDone: number[];
  answers: number;
  correct: number;
  writing: string;
  translation: string;
  words: WordItem[];
  examCorrect: number[];
  examTotal: number[];
  wrongIds: string[];
}

@Entry
@Component
struct Index {
  @State activeTab: number = 0;
  @State view: number = 0; // 0=年份 1=科目 2=模考 3=成绩 4=写作 5=单词本 6=卡片 7=进度
  @State years: number[] = [2015, 2016, 2017, 2018, 2019, 2020, 2021, 2022, 2023, 2024, 2025, 2026];
  @State selectedYear: number = 2026;
  @State selectedSubject: string = '英语（二）';
  @State yearDone: number[] = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0];
  @State examQuestions: ExamQuestion[] = [];
  @State answers: number[] = [];
  @State qIndex: number = 0;
  @State remaining: number = 180 * 60;
  @State timerRunning: boolean = false;
  @State answered: number = 0;
  @State correct: number = 0;
  @State examCorrect: number = 0;
  @State yearExamCorrect: number[] = [];
  @State yearExamTotal: number[] = [];
  @State wrongIds: string[] = [];
  @State tutorText: string = '';
  private exporter: AiExporter = new AiExporter();
  @State writingText: string = '';
  @State translationText: string = '';
  @State writingScore: string = '';
  @State words: WordItem[] = [];
  @State wordDraft: string = '';
  @State editingWord: string = '';
  @State meaningInput: string = '';
  @State clearArmed: boolean = false;
  @State cardDeck: WordItem[] = [];
  @State cardIndex: number = 0;
  @State cardFlipped: boolean = false;
  @State cardKnown: number = 0;
  @State cardAgain: number = 0;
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
  private ai: Hy4Client = new Hy4Client('yanzhenlu');
  private auth: HuaweiAuth = new HuaweiAuth();
  private readonly K_STATE: string = 'yzl_state_v3';
  private readonly K_PRIVACY: string = 'privacy_agreed_v1';
  private toastTimer: number = -1;
  private timerId: number = -1;

  private questionBank: ExamQuestion[] = [
{
      id: 'R2015Q0', year: 2015, subject: "管综 199", section: "math", number: 1,
      stem: "若实数a,6,c满足a：6:c=1:2:5，且a+ +c=24，则a＋ ＋ （）.",
      options: ["30", "90", "120", "240", "270"], answer: 4,
      analysis: "母题12•其他比例问题方法一：见比设k法.设a=k，b=2k，c=5k，则k十2k+5k=8k=24，得k=3.故a=3， =6,c=15,Q+ + 3＋6+152=270.方法二：Q ：61c=1:2:5，故Q-24X员=3,6=24×台=6,c=24X0-15，则Q'+B+C=3+6+15=270.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2015Q1', year: 2015, subject: "管综 199", section: "math", number: 2,
      stem: "某公司共有甲、乙两个部门，如果从甲部门调10人到乙部门，那么乙部门人数是甲部门的2倍，如果把乙部门员工的言调到甲部门，那么两个部门的人数相等，该公司的总人数为（）.",
      options: ["150", "180", "200", "240", "250"], answer: 3,
      analysis: "母题90• 简单算术问题设甲部门的人数为z，乙部门的人数为y，根据题意，得「2（x-10）=y+10，解得z=90， =150. 故该公司的总人数为240人.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2015Q2', year: 2015, subject: "管综 199", section: "math", number: 3,
      stem: "设m,n是小于20的质数，满足条件|m一n=2的〈m,n｝共有（）.",
      options: ["2组", "3组", "4组", "5组", "6 组"], answer: 2,
      analysis: "母题4•质数与合数问题穷举法，小于20的质数为2,3,5,7，11,13,17,19.满足题意要求的〈m,n｝的取值为（3，5｝，｛5，7｝，｛11，13｝，｛17,19｝，共4组.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2015Q3', year: 2015, subject: "管综 199", section: "math", number: 4,
      stem: "如图1所示，BC是半圆的直径，且BC=4,ZABC=30°，则图中阴影部分的面积为（　）.B C图1【注：原题含图表，转换后图示从略】",
      options: ["哲-v3", "哲.-203", "资+万3", "背+20", "2 2 3"], answer: 0,
      analysis: "母题58•求面积问题设BC的中点为O，连接AO，如图3所示：B c图3 LABC=30°，显然有LAOB=120°，故阴影部分的面积力S=Saw SLcw-号X X2-号X2/8X1-警-0.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2015Q4', year: 2015, subject: "管综 199", section: "math", number: 5,
      stem: "有一根圆柱形铁管，管壁厚度为0.1米，内径为1.8米，长度为2米，若将该铁管熔化后浇铸成长方体，则该长方体的体积为（）（单位：立方米， ~3.14）.",
      options: ["0.38", "0.59", "1.19", "5.09", "6.28"], answer: 2,
      analysis: "母题59•空间几何体问题长方体的体积等于铁管的体积，且外圆半径R=1，内圆半径r=0.9.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2015Q5', year: 2015, subject: "管综 199", section: "math", number: 6,
      stem: "某人驾车从 A地赶往B地，前一半路程比计划多用时45分钟，平均速度只有计划的80%，若后一半路程的平均速度为120千米/小时，此人还能按原定时间到达B地，则A，B两地的距离为（）千米.",
      options: ["450", "480", "520", "540", "600"], answer: 3,
      analysis: "母题98• 行程问题设A，B的距离为S，原计划的速度为w，根据题意，得S 2X0.8$=40==6，于是，实际后一半路程用时为1=号X6-条一号（小时）。因此，A、B两地的距离为S=2X120x9-=540（千米）.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2016Q12', year: 2016, subject: "管综 199", section: "math", number: 13,
      stem: "某家庭在一年支出中，子女教育支出与生活资料支出的比为3：8，文化娱乐支出与子女教育支出的比1:2.已知文化娱乐支出占家庭总支出的10.5%，则生活资料支出占家庭总支出的（　）.",
      options: ["40%", "42%", "48%", "56%", "64%"], answer: 3,
      analysis: "母题92• 比例问题两两之比问题，取中间量的最小公倍数，如表1所示：表1文化娱乐支出子女教育支出生活资料支出比例1比例2取最小公倍数设子女教育支出为6z，则生活资料支出为16z，文化娱乐支出为3z.则有3z=10.5%，故生活资料支出占家庭总支出的比例为16z=56%.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2016Q13', year: 2016, subject: "管综 199", section: "math", number: 14,
      stem: "有一批同规格的正方形瓷砖，用它们铺满某个正方形区域时剩余180块，将此正方形区域的边长增加一块瓷砖的长度时，还需要增加21块瓷砖才能铺满.该批瓷砖共有（）.",
      options: ["9981块", "10000块", "10 180块", "10 201块", "10 222块"], answer: 2,
      analysis: "母题90•简单算术问题设原本每边需要z块砖，一共有y块砖，根据题意，可得「 十180，y+21=（z+1）°，两个式子相减，可得z=100，故y=1002+180=10 180.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2016Q14', year: 2016, subject: "管综 199", section: "math", number: 15,
      stem: "上午9时一辆货车从甲地出发前往乙地，同时一辆客车从乙地出发前往甲地，中午12时两车相遇. 已知货车和客车的速度分别是90千米/小时、100千米/小时.则当客车到达甲地时，货车距乙地的距离为（）.",
      options: ["30千米", "43千米", "45 千米", "50 千米", "57 千米"], answer: 4,
      analysis: "母题98•行程问题相遇时，货车行驶了90X3=270（千米），客车行驶了100×3=300（千米）.故客车到达甲地还需要的时间为270 100=2.7（小时）.此时货车又行驶了90X2.7=243（千米）所以货车距离乙地的距离为300-243=57（千米）.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2016Q15', year: 2016, subject: "管综 199", section: "math", number: 16,
      stem: "在分别标记了数字1、2、3、4、5.6的6张卡片中随机取3张，其上数字之和等于10的概率是（）.",
      options: ["0.05", "0.1", "0.15", "0.2", "0.25"], answer: 2,
      analysis: "母题82 古典概型（数字问题之和问题） 10=1+3+6=1+4+5=2+3+5，故3张卡片上数字之和等于10的取法仅有三种可能.故概率 P=C%；=0. 15.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2016Q16', year: 2016, subject: "管综 199", section: "math", number: 17,
      stem: "某商场将每台进价为2000元的冰箱以2400元销售时，每天销售8台.调研表明，这种冰箱的售价每降低50元，每天就能多销售4台.若要每天销售利润最大，则该冰箱的定价应为（）元.",
      options: ["2 200", "2 250", "2300", "2 350", "2400"], answer: 1,
      analysis: "母题 100• 最值问题设降价 50z元，利润为y.则=（2400 2 000 50z）（8+4z），即 200z十1 200z十3 200.故当z=3时， 有最大值，则该冰箱的定价为2400 3X50=2 250（元）.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2016Q17', year: 2016, subject: "管综 199", section: "math", number: 18,
      stem: "某委员会由三个不同的专业队伍组成，三个专业队伍的人数分别为2、3、4，从中选派2位不同专业的委员外出调研，则不同的选派方式有（）.",
      options: ["36 种", "26种", "12种", "8种", "6种"], answer: 1,
      analysis: "母题75•不同元素的分配用总的选派方式数减去来自相同专业的方式数，即N=C-C-C-C=36-1—3-6=26（种）.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2017Q24', year: 2017, subject: "管综 199", section: "math", number: 25,
      stem: "已知AABC 和AA'B'C”满足 AB:A'B'=AC: A'C' =2:3,LA+LA' =T，则AABC与AA'B'C'的面积之比次（）•",
      options: ["/：/3", "13:/5", "2:3", "2:5", "4:9"], answer: 4,
      analysis: "母题57•平面几何五大模型由LA+LA'=元可知，sinZA=sinZA'（LA'= LA）.SAABC••AB•AC•sinLA故52 8C••A'B'•A'C'•sin/A'",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2017Q25', year: 2017, subject: "管综 199", section: "math", number: 26,
      stem: "将6人分成3组，每组2人，则不同的分组方式共有（）.",
      options: ["12 种", "15种", "30种", "45 种", "90种"], answer: 1,
      analysis: "母题75•不同元素的分配不同的分组方式共有“CC 15（种）.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2017Q26', year: 2017, subject: "管综 199", section: "math", number: 27,
      stem: "将长、宽、高分别是12，9和6的长方体切割成正方体，且切割后无剩余，则能切割成相同正方体的最少个数 （）•",
      options: ["3", "6", "24", "96", "648"], answer: 2,
      analysis: "母题5• 约数与倍数问题要使切割成的相同正方体的个数最少，则需要正方体的棱长最大.长方体的长、宽、高的最大公约数为3，故可令小正方体的边长为3.则切成相同正方体的个数一系体体费-12×9X6-24.正方体体积",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2017Q27', year: 2017, subject: "管综 199", section: "math", number: 28,
      stem: "某品牌电冰箱连续两次降价 10%后的售价是降价前的（）.",
      options: ["80%", "81%", "82%", "83%", "85%"], answer: 1,
      analysis: "母题93•增长率问题设降价前的价格为100，则两次降价后的价格为100X（1-10%）=81.故现售价是降价前的81%.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2017Q28', year: 2017, subject: "管综 199", section: "math", number: 29,
      stem: "甲、乙、丙三种货车的载重量成等差数列.2辆甲种车和1辆乙种车满载量为95吨，1辆甲种车和3辆丙种车满载量为 150吨.则用甲、乙、丙各1 辆车一次最多运送货物（）.",
      options: ["125吨", "120 吨", "115 吨", "110吨", "105吨"], answer: 4,
      analysis: "母题55• 数列应用题设甲、乙、丙车的载重量分别为z吨，吨，2吨，则有（2y=z+2，2z+ =95，+32=150，",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2017Q29', year: 2017, subject: "管综 199", section: "math", number: 30,
      stem: "张老师到一所中学进行招生咨询，上午接受了 45名同学的咨询，其中的9位同学下午又咨询了张老师，占张老师下午咨询学生的10%.一天中向张老师咨询的学生人数为（）.",
      options: ["81", "90", "115", "126", "135"], answer: 3,
      analysis: "母题90•简单算术问题9名同学下午又咨询了张老师，占张老师下午咨询学生的10%，可知下午一共咨询了90人.9名同学上午和下午都咨询了，故一天咨询的总人数为90＋45—9=126（人）.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2018Q36', year: 2018, subject: "管综 199", section: "math", number: 37,
      stem: "学科竞赛设一等奖、二等奖和三等奖，比例为1:3:8，获奖率为30%.已知10人获得一等奖，则参加竞赛的人数有人.",
      options: ["300", "400", "500", "550", "600"], answer: 1,
      analysis: "母题92•比例问题根据题意，获奖总人数为10X（1+3+8）=120（（人），参加竞赛的人数为120 30%=400（人）.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2018Q37', year: 2018, subject: "管综 199", section: "math", number: 38,
      stem: "为了解某公司员工的年龄结构，按男、女人数的比例进行了随机抽样，结果如下：男员工年龄（岁） 23 26 28 30 32 34 36 38 41女员工年龄（岁） 23 25 27 27 29 31根据表中数据估计，该公司男员工的平均年龄与全体员工的平均年龄分别是（单位：岁）•",
      options: ["32,30", "33,29.5", "32,27", "30,27", "29.5,27"], answer: 0,
      analysis: "母题99•图像图表问题十母题91•平均值问题根据观察可以发现，男员工年龄的中位数为32，大于32 和小于32 的数可分为4组（23和 41,26和38，28和36,30和34），每组内的数与32差的绝对值相等，可知男员工的平均年龄为32，同理，女员工的平均年龄为27.故全体员工平均年龄=32X9+27×6=30（岁）.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2018Q38', year: 2018, subject: "管综 199", section: "math", number: 39,
      stem: "某单位采取分段收费的方式收取网络流量（单位：GB）费用：每月流量20（含）以内免费，流量20到30（含）的每GB 收费1元，流量30到40（含）的每GB 收费3元，流量40以上的每GB 收费5元，小王这个月用了45 GB 的流量，则他应该交费（）.",
      options: ["45元", "65元", "75元", "85元", "135元"], answer: 1,
      analysis: "母题95•阶梯价格问题根据题意，这个月小王应该交费20X0十10×1十10×3+5X5=65（元）.考研工",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2018Q39', year: 2018, subject: "管综 199", section: "math", number: 40,
      stem: "如右图，圆O是三角形 ABC 的内切圆，若三角形 ABC 的面积与周长的大小之比1:2，则圆0的面积为（）.【注：原题含图表，转换后图示从略】",
      options: ["30", "2T", "3m", "4m", "5m B"], answer: 0,
      analysis: "母题57•平面几何五大模型连接圆心到三角形的三个顶点，将AABC分成三个三角形，内接圆半径即为三个三角形的高，设为r，由题意，可得S= （AB+AC+BC）r=言周长 （AB+AC+BC），",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2018Q40', year: 2018, subject: "管综 199", section: "math", number: 41,
      stem: "有96 位顾客至少购买了甲、乙、丙三种商品中的一种.经调查：同时购买了甲、乙两种商品的有8位，同时购买了甲、丙两种商品的有12位，同时购买了乙、丙两种商品的有6位，同时购买了三种商品的有2位.则仅购买一种商品的顾客有位.",
      options: ["70", "72", "74", "76", "82"], answer: 2,
      analysis: "母题30•集合问题设仅购买一种商品的顾客有z位，则96=z+8+12+6—2×2（购买三种商品的顾客被计算了3次，需要减去多余的两次），解得 =74.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2018Q41', year: 2018, subject: "管综 199", section: "math", number: 42,
      stem: "如下图，四边形 A,B,C,D，是平行四边形，A2，B2,C，D，分别是A,B,G,D，四边的中点，As,Bs, Gs，D，分别是四边形A，B,GD，四边的中点，依次下去，得到四边形序列A,B,C,D，（ =1,2,3，•）.设A，B,C,D，的面积为Sw，且S， =12，则S， +S+Ss+⋯=（）．D2 Di A2 B3 B1 B2 Ci【注：原题含图表，转换后图示从略】",
      options: ["16", "20", "24", "28", "30—1—"], answer: 2,
      analysis: "母题48•无穷等比数列由题可知，后面一个平行四边形的面积是前一个平行四边形面积的一半，即Su十S：＋Ss十⋯是首项为12.公比为号的无穷递缩等比数列，则有",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2019Q48', year: 2019, subject: "管综 199", section: "math", number: 49,
      stem: "某车间计划10天完成一项任务，工作3天后因故停工2天.若要按原计划完成任务，则工作效率需要提高（）•",
      options: ["20%", "30%", "40%", "50%", "60%"], answer: 2,
      analysis: "母题97•工程问题设工作效率需要提高 z，原工作敬率为品，根据题意，得-×3+×C1+z）×5=1，解得z=40%.故应选（C）.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2019Q49', year: 2019, subject: "管综 199", section: "math", number: 50,
      stem: "设函数f（x）=28+号（a>0）在（0，+∞）内的最小值为f（xo）=12，则x0=（）.",
      options: ["5", "4", "3", "2", "1"], answer: 1,
      analysis: "母题19•均值不等式故当z 台时，f（z）取得最小值，即有z，Ja0）=3%=12，解得z。=4.故应选（B）.匋宝店",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2019Q50', year: 2019, subject: "管综 199", section: "math", number: 51,
      stem: "某影城统计了一季度的观众人数，如下图，则一季度的男女观众人数之比为（）.性女6 1月份众4观’3月份12月份：0 2 4 5 6 男性观众人数【注：原题含图表，转换后图示从略】",
      options: ["3:4", "5:6", "12:13", "13:12", "4:3"], answer: 2,
      analysis: "母题99•图像图表问题十母题92• 比例问题观察图像，可知一季度男观众的总人数为5+4＋3=12（万人），女观众的总人数为6+3+4=13 （万人）.则一季度的男、女观众人数之比为12:13.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2019Q51', year: 2019, subject: "管综 199", section: "math", number: 52,
      stem: "设实数a,b满足 ab=6,la+61 + la 61=6，则a ＋ =（）.",
      options: ["10", "11", "12", "13", "14"], answer: 3,
      analysis: "母题13•绝对值方程和绝对值不等式由题意知目的是求Q＋ 的值，故a,6 的大小关系不影响结果.又由ab=6知，a,6同号.不妨设a＞6＞0，则已知条件可转化为<Jab=6，a+6+a一6=6，解得a=3,6=2，满足所给条件，可得a’＋B=13.故应选（D）.【快速得分法】特殊值法，易观察可令a=3,6=2.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2019Q52', year: 2019, subject: "管综 199", section: "math", number: 53,
      stem: "设圆C与圆（×-5） + =2关于y=2 称，则圆C的方程为（",
      options: ["（x-3）？+（y-4） =2", "（x +4）2+（y-3） =2", "（x-3）2+（y+4）2=2", "（x+3） +（y+4） =2", "（x+3）’+（y-4）2=2"], answer: 4,
      analysis: "母题68•对称问题-=2•2，解得<=一3，所以圆C的方程为（z十3） 十（y 4） =2.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2019Q53', year: 2019, subject: "管综 199", section: "math", number: 54,
      stem: "将一批树苗种在一个正方形花园边上，四角都种，如果每隔3米种一棵，那么剩下10棵树苗，如果每隔2米种一棵，那么恰好种满正方形的3条边，则这批树苗有（）棵",
      options: ["54", "60", "70", "82", "94"], answer: 3,
      analysis: "简单算术应用题（植树问题）。设正方形的边长为x。若每隔3米种一棵树，则每条边种x/3+1棵树，四角重合，共4(x/3+1)−4棵；若每隔2米种一棵，则每条边种x/2+1棵，共4(x/2+1)−4棵。设树苗共有y棵，则有4(x/3+1)−4=y−10，4(x/2+1)−4=y，解得x=54，y=82。故这批树苗有82棵，选D。",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2020Q60', year: 2020, subject: "管综 199", section: "math", number: 61,
      stem: "某产品去年涨价 10%，今年涨价20%，则该产品这两年涨价（）•",
      options: ["15%", "16%", "30%", "32%", "33%"], answer: 3,
      analysis: "母题93•增长率问题设原价为1，则现价为1X（1+10%）×（1+20%）=1.32，显然该产品两年涨价32%.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2020Q61', year: 2020, subject: "管综 199", section: "math", number: 62,
      stem: "设A=18118-al<1,xER，B=1811x-61<2，*ER，则ACB的充分必要条件是（）•",
      options: ["la-61≤1", "la -61≥1", "la-B1<1", "1a-61>1", "la-B1=1"], answer: 0,
      analysis: "母题30•集合的运算ACB 读作A真包含于B，表示集合A是集合B的真子集，且A B.AB 读作A包含于B，表示集合A是集合B的子集，且存在A=B.解不等式，得A 集合：一1< a<1，解得a 1< <a+1.B集合：一2< B 2，解得6 2< <6+2.由于ACB，故有<Ja-126~2'且等号不能同时取到，解得一1≤a ≤1，即|a ≤1.la+1≤6+2，详细分析，存在如下三种情况（如图4、图5、图6所示）：①a-1 a+1图4此",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2020Q62', year: 2020, subject: "管综 199", section: "math", number: 63,
      stem: "一项考试的总成绩由甲、乙、丙三项成绩组成，总成绩=甲成绩×30% +乙成绩 ×20% +丙成绩×50%，考试通过的标准是每部分≥50分，且总成绩≥60分.已知甲成绩70分，乙成绩75分，且通过这项考试，则丙成绩的分数至少是（）分.",
      options: ["48", "50", "55", "60", "62"], answer: 1,
      analysis: "母题91•平均值问题总成绩=70×30％＋75×20%＋丙成绩×50%≥60，解得丙成绩≥48.但由于考试通过的标准是每部分≥50分，故丙成绩最少为50分.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2020Q63', year: 2020, subject: "管综 199", section: "math", number: 64,
      stem: "若等差数列！a，满足c，=8，且（2 +0」=c，则！a。｝的前n项和的最大值为（）.",
      options: ["16", "17", "18", "19", "20"], answer: 4,
      analysis: "母题46•等差数列 S。的最值问题已知 az +as=a，=8且a2+a， =2Q3，故Qs =4，公差d=“，“1= 2.此数列显然为｛8，6，4，2,0，一2，一4，••），故｛an｝前n项和的最大值在a，=0时取到，为8+6+4+",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2020Q64', year: 2020, subject: "管综 199", section: "math", number: 65,
      stem: "已知实数x满足x’-3x-+2=0，则 +=（）.",
      options: ["［2,18］", "［2,20］", "L2,36」", "［4,18］", "［4,20］"], answer: 2,
      analysis: "母题 27•已知z十二=a，求代数式的值-（a+H）-［e+⅔）-』」",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2020Q65', year: 2020, subject: "管综 199", section: "math", number: 66,
      stem: "某网店对单价为55元、75元、80元的三种商品进行促销，每满200减M，每单减M后实际售价均不低于原价的8折，M最大为（）.",
      options: ["40", "41", "43", "44", "48"], answer: 1,
      analysis: "母题100•最值问题易知，总价越高，“打8折”的优惠力度就越大于“减 m元”的优惠力度，故只要考虑总价最接近200元的情况即可.当买1件55元的商品、2件75元的商品时，总价最接近200元.此时，根据每单减 m元的实际售价不低于原价的8折，可得55+75×2-m≥（55+75×2）×0.8，解得 m≤41.故m 的最大值为41.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2021Q72', year: 2021, subject: "管综 199", section: "math", number: 73,
      stem: "某便利店第一天售出50种商品，第二天售出45 种商品，第三天售出60种商品，前两天售出的商品有25种相同，后两天售出的商品有30种相同，则这三天售出的商品至少有（）种.",
      options: ["20", "75", "80", "85", "100"], answer: 1,
      analysis: "母题30•集合的运算设第一天售出的商品为集合A，第二天售出的商品为集合B，第三天售出的商品为集合C，由三集合容斥原理得，这三天售出的商品一共有AUBUC=A+B+C-ANB-BNC-ANC+ANBNC=50+45+60-25-30-ANC+ANBNC=100-ANC+ANBNC=100-（AnC-AnBNC.若要使这三天售出商品种类最少，ANC-ANB门C应尽量多，结合图4所示的集合关系，可知A B c图4 max1AnC-AnBnC=",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2021Q73', year: 2021, subject: "管综 199", section: "math", number: 74,
      stem: "三位年轻人的年龄成等差，且最大与最小的两人年龄差的10倍是另一人年龄，则三人年龄最大的是（",
      options: ["19", "20", "21", "22", "23"], answer: 2,
      analysis: "母题44•等差数列基本问题设3人的年龄分别为a，b，C，其中a<b＜c，且等差数列，公差d.根据已知条件，可得J106c-a=6，①\\26=a+c，②由式①得10X2d=6=6=20d，代人式②可得 a=19d,c=2ld.所以年龄最大的c=21d，是21 的倍数，观察选项，选（C）.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2021Q74', year: 2021, subject: "管综 199", section: "math", number: 75,
      stem: "=十…十1+V2 v2+v3 v99+v100=（）.",
      options: ["9", "10", "11", "3VII-1", "3VII 4设 Q 是小于10的质数，则满足条件1<号 2的p 有（）组."], answer: 0,
      analysis: "母题9•实数的运算技巧多个无理分数相加减，应先将分母有理化，再消项，即十。1+02 12+03=十⋯十$99+V100 V100-V99 （1+V2）（2-1） （99 +v100）（100V99）=0-1+0-/+.+V100-V99=V100—1",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2021Q75', year: 2021, subject: "管综 199", section: "math", number: 76,
      stem: "如图1所示，由P到Q的电路中有三个元件，分别标为 T，T2，Ts，电流能通过T」，T2，T：的概率分别为 0.9,0.9,0.99，假设电流能否通过三个元件相互独立，则电流能在P，Q之间通过的概率是（）.T 2 Ts图1【注：原题含图表，转换后图示从略】",
      options: ["0.8019", "0.998 9", "0.999", "0.9999", "0.999 99"], answer: 3,
      analysis: "母题87•独立事件正难则反.已知三个元件是并联的，若电流在P，Q中不能通过，则电流不能通过任何一个元件，其概率为 （1 0.9）（1 0.9）（1 0.99）=0.000 1.因此，电流可以在 P，Q之间通过的概率为1-0.000 1=0.999 9.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2021Q76', year: 2021, subject: "管综 199", section: "math", number: 77,
      stem: "甲、乙两组同学中，甲组有3男3女，乙组有4男2女，从甲、乙两组中各选出2名同学，则这4人中恰有1名女生的选法有（）种.",
      options: ["26", "54", "70", "78", "105"], answer: 3,
      analysis: "（D）【解析】母题71• 排列组合的基本问题这名女生的选法可分为两类：①这名女生来自甲组，即从甲组中选1男、1女，从乙组中选2男，有CCC=54（种）.②这名女生来自乙组，即从甲组中选2男，从乙组中选1男、1女，有CCiC=24（种）.由分类加法原理可知，这4人中恰有1名女生的选法有54＋24=78（种）.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2021Q77', year: 2021, subject: "管综 199", section: "math", number: 78,
      stem: "若球体的内接正方体的体积为8立方米，则该球体的表面积为（）平方米.",
      options: ["4", "6T", "8T", "12", "24元"], answer: 3,
      analysis: "母题59•空间几何体问题设正方体边长为a米，球的半径为R米.已知正方体的体积V=a°=8，可得a=2.球的直径是内接正方体的体对角线，故 2R=/3a=2J3，解得 R=/3.故该球体的表面积为 4TR2=12元平方米.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2022Q84', year: 2022, subject: "管综 199", section: "math", number: 85,
      stem: "一项工程施工3天后，因故障停工2天，之后工程队提高工作效率20%，仍能按原计划完成，则原计划工期为（）.",
      options: ["9天", "10天", "12天", "15天", "18天"], answer: 3,
      analysis: "①当题干没有告诉具体的工作效率，只有效率关系时，可以直接设特值，常常设“10”“100”等容易计算的数；②找等量关系：可以利用“实际工作总量=原计划工作总量”，也可以利用“前三天工作量十效率提高之后的工作量=工作总量”.方法一：工作效率设特值．假设原计划每天工作量为10，计划工期为z天，则提高工作效率后每天工作量为10X（1十20%）=12. 根据“实际工作总量=原计划工作总量”，可得3X10+（z 3-2）×12=10z，解得z=15",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2022Q85', year: 2022, subject: "管综 199", section: "math", number: 86,
      stem: "某商品的成本利润率为12%，若其成本降低20%而售价不变，则利润率为（）•",
      options: ["1 （B=", "35%", "2 aw", "45%", "48%"], answer: 2,
      analysis: "假设原成本为100元，因为原利润率为12%，故售价为112元•成本降低20%之后为80元，因此现在利润率为一2一80×100%-40%.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2022Q86', year: 2022, subject: "管综 199", section: "math", number: 87,
      stem: "桌面上放有8只杯子，将其中3只杯子翻转（杯口朝上与朝下互换）作为一次操作，8只杯口朝上的杯子经过n次操作后，杯口全部朝下，则n的最小值为（）.",
      options: ["3", "4", "5", "6", "8"], answer: 1,
      analysis: "“烙饼问题”开关问题”等和本题同属于一种问题，此类问题常用奇偶性分析法求解，先判断完成一件事所需次数的奇偶性，从而判断出完成所有事情所需次数的奇偶性及最小值；另外，当数值不大的情况下，也可采用穷举法.方法一：奇偶分析法•由于每次翻转3只杯子，n次一共翻转了3n只杯子，一只杯子的杯口从朝上到朝下，需要翻转奇数次，即可以是1次、3次、5次、••，那么8只杯子从杯口朝上到朝下，所需翻转的总次数=8个奇数之和，即总次数必为偶数，故有（3n 是个",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2022Q87', year: 2022, subject: "管综 199", section: "math", number: 88,
      stem: "某公司有甲、乙、丙三个部门，若从甲部门调26人到丙部门，则丙部门人数是甲部门人数的6倍；若从乙部门调5人到丙部门，则丙部门人数与乙部门人数相等，甲、乙两部门人数之差除以5的余数为（）•",
      options: ["0", "1", "2", "3", "4"], answer: 2,
      analysis: "设甲部门有z人、乙部门有人、丙部门有2人，根据题意，有-5=×+5 J6（z-26）=8+20'=≥6x—1-172=z-2=172-5z求172-5z除以5的余数，因为5z是5的倍数，172-5=34⋯⋯2，故余数 2.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2022Q88', year: 2022, subject: "管综 199", section: "math", number: 89,
      stem: "在直角AABC中，D是斜边AC 的中点，以AD 为直径的圆交AB于点E，若AABC的面积力8，则AAED 的面积为（）.",
      options: ["1", "2", "3", "4", "6"], answer: 1,
      analysis: "当题干已知面积求面积，且有部分边长比例关系时，一般考虑相似或等面积模型来求解．另外，本题没有给图形，因此考生在做题时需要先画图•如图所示，已知 AD 为直径，因为直径所对圆周角为直角，故/AED=90°.因此 AEDの ABC，相似比为AC，故面积比 e S AAED =-4，则E SLAED=SAABC=2.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2022Q89', year: 2022, subject: "管综 199", section: "math", number: 90,
      stem: "一个自然数的各位数字都是105 的质因数，且每个质因数最多出现一次，这样的自然数有（",
      options: ["6个", "9个", "12个", "15个", "27个"], answer: 3,
      analysis: "105的质因数有3个，但是自然数的位数不确定，因而需要根据位数分类讨论•首先将 105分解质因数，得105=3X5X7，因此该自然数由（3，5，7）中的数构成，根据自然数的位数不同，可分三类：①若自然数一位数，则有C=3（个）；②若自然数为两位数，则有A3=6（个）；③若自然数三位数，则有A3=6（个）.故总个数力3+6＋6=15（个）.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2023Q96', year: 2023, subject: "管综 199", section: "math", number: 97,
      stem: "油价上涨5%后,加一箱油比原来多花20 元.一个月后油价下降了4%,则加一箱油需要花( )。",
      options: ["384 元", "401 元", "402.8 元", "403.2 元", "404 元"], answer: 3,
      analysis: "根据题意，原值为20-5% =400元。故现在加一箱油需要花400×（1+5%）×（1-4%）=403.2（元）•",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2023Q97', year: 2023, subject: "管综 199", section: "math", number: 98,
      stem: "已知甲、乙两公司的利润之比为3:4,甲、丙两公司的利润之比为1:2.若乙公司的利润为3000 万 元,则丙公司的利润为( )。",
      options: ["5000 万元", "4500 万元", "4000 万元", "3500 万元", "2500 万元"], answer: 1,
      analysis: "本题为问题求解。应试方法：先判断考点模块（算术/代数/几何/数据分析/应用题）；5 分钟无思路先跳过并标记；善用选项代入、特值法、数形结合抢分。",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2023Q98', year: 2023, subject: "管综 199", section: "math", number: 99,
      stem: "一个分数的分子与分母之和为38,其分子分母都减去15,约分后得到3 1 ,则这个分数的分母与分 子之差为( )。",
      options: ["1", "2", "3", "4", "5"], answer: 3,
      analysis: "由题意可得，38-30=8，此时分子与分母的比为1:3，故分子和分母分别为2和6，那么分母与分子之差片4.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2023Q99', year: 2023, subject: "管综 199", section: "math", number: 100,
      stem: "3 6 2 5 − + =( )",
      options: ["2", "3", "6", "(2/2)", "(3/2)"], answer: 0,
      analysis: "V5+2/6-/5=V（/3+02）”-15=12.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2023Q100', year: 2023, subject: "管综 199", section: "math", number: 101,
      stem: "某公司财务部有2 名男员工、3 名女员工,销售部有4 名男员工、1 名女员工.现要从中选2 名男员 工、1 名女员工组成工作小组,并要求每部门至少有1 名员工入选,则工作小组的构成方式有( )。",
      options: ["24 种", "36 种", "50 种", "51 种", "68 种"], answer: 3,
      analysis: "本题为问题求解。应试方法：先判断考点模块（算术/代数/几何/数据分析/应用题）；5 分钟无思路先跳过并标记；善用选项代入、特值法、数形结合抢分。",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2023Q101', year: 2023, subject: "管综 199", section: "math", number: 102,
      stem: "甲、乙两人从同一地点出发,甲先出发10 分钟.若乙跑步追赶甲,则10 分钟可追上;若乙骑车追 赶甲,每分钟比跑步多行100 米,则5 分钟可追上,那么甲每分钟走的距离为( )。",
      options: ["50m", "75m", "100m", "125m", "150m"], answer: 2,
      analysis: "根据题意［102p=10（2 Vp） 1100p =5（02 +100-2p）= p=10mmin.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2024Q108', year: 2024, subject: "管综 199", section: "math", number: 109,
      stem: "甲股票上涨20%后的价格与乙股票下跌20%后的价格相等，则甲、乙股票的原价格之比为",
      options: ["1:1", "1:2", "2:1", "3:2", "2:3"], answer: 4,
      analysis: "设甲为�，乙为�，则",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2024Q109', year: 2024, subject: "管综 199", section: "math", number: 110,
      stem: "1 8.0 8.0 2.1     y x y x . 2.将3 张写有不同数字的卡片随机地排成一排，数字面朝下.翻开左边和中间的2 张卡片，如 果中间卡片上的数字大，那么取中间的卡片，否侧取右边的卡片.则取出的卡片上的数字是 最大的概率为",
      options: ["6", "3", "2", "3", "4"], answer: 2,
      analysis: "穷举法 不妨设3 张卡片数字为1,2,3，则一共有6 种情况： 若排序：123，则取出2； 若排序：132，则取出3，满足； 若排序：213，则取出3，满足； 若排序：231，则取出3，满足； 若排序：312，则取出2； 若排序：321，则取出1； 因此，所求概率  P",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2024Q110', year: 2024, subject: "管综 199", section: "math", number: 111,
      stem: "甲、乙两人参加健步运动.第一天两人走的步数相同，此后甲每天都比前一天多走700 步， 乙每天走的步数保持不变.若乙前7 天走的总步数与甲前6 天走的总步数相同，则甲第7 天 走了",
      options: ["10500 步", "13300 步", "14000 步", "14700 步", "15400 步"], answer: 3,
      analysis: "甲每天的步数符合等差数列，不妨设首项为 1a ，不难看出公差是700，则有 700    a a ，则 10500 1  a ，进而可知： 14700 700 10500     a .",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2024Q111', year: 2024, subject: "管综 199", section: "math", number: 112,
      stem: "函数 ( ) x x f x x    的最小值为",
      options: ["12", "13", "14", "15", "16"], answer: 1,
      analysis: "由均值不等式可得： ( ) = +5 +5=13 x x f x x x x x x      ",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2024Q112', year: 2024, subject: "管综 199", section: "math", number: 113,
      stem: "已知点�(0,0), �(�, 1), �(2, �), �(1,2),若四边形OABC 为平行四边形,则�+ �=（ ）",
      options: ["3", "4", "5", "6", "7"], answer: 1,
      analysis: "不难发现：OB 的中点=AC 的中点，那么�= 1�= 3 选B.",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2024Q113', year: 2024, subject: "管综 199", section: "math", number: 114,
      stem: "已知等差数列{ } na 满足 a a a a   且 a a a a    ,则 公差为",
      options: ["2", "-2", "5", "-5", "10"], answer: 2,
      analysis: "转化为 1a 和d 的关系式，则 ( )( 2 ) ( 3 ) a d a d a a d d        又因为 a a a a d      ，所以 d ",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2025Q120', year: 2025, subject: "管综 199", section: "math", number: 121,
      stem: "两瓶酒精溶液体积相同,酒精与水的体积之比分别为1:2 和2:3.将这两瓶酒精溶液混 合,混合后酒精与水的体积之比为( )。",
      options: ["7:13", "11:19", "23:37", "3:5", "5:7"], answer: 1,
      analysis: "两瓶溶液体积相同，则设体积均为15 份，则第一瓶的酒精和水分别为5 份 和10 份，第二瓶的酒精和水分别为6 份和9 份，溶液混合后，酒精和水体积之比为 11:19．",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2025Q121', year: 2025, subject: "管综 199", section: "math", number: 122,
      stem: "已知圆、正方形、等边三角形的周长分别为a, b, c.若他们的面积相等,则( )。",
      options: ["a< b< c", "a< c< b", "b< a< c", "b< c< a", "c< b< a"], answer: 0,
      analysis: "设圆的半径为r，正方形的边长为m，三角形的边长为n，则有 ， ， ，三者面积相等，即 ，显然可得 ．",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2025Q122', year: 2025, subject: "管综 199", section: "math", number: 123,
      stem: "某人骑车从甲地前往乙地,前三分之一路程的平均速度是12km/h,中间三分之一路 程的平均速度是18km/h,后三分之一路程的平均速度是12km/h.此人全程的平均速度 是( )。",
      options: ["12.5km/h", "13km/h", "13.5km/h", "14km/h", "14.5km/h"], answer: 2,
      analysis: "为方便计算，设全程 ，则可计算出每段路程所用的时间， ， ， ，则此人全程的平均速度为 km/h． 则可列式 ，解得 ．",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2025Q123', year: 2025, subject: "管综 199", section: "math", number: 124,
      stem: "一项任务,甲单独完成需要15 天,甲、乙两人共同完成需要6 天,甲、乙、丙三人共同完成需要4 天,现在乙单独工作1 天后,余下工作由甲、丙两人共同完成,还需要( )",
      options: ["4 天", "5 天", "6 天", "7 天", "8 天"], answer: 2,
      analysis: "由题干：甲效=1/15，甲乙合效=1/6，甲乙丙三人合效=1/4，故乙效=1/10、丙效=1/12。乙做1天完成1/10，剩9/10；甲丙合效=1/15+1/12=3/20，所需时间=(9/10)÷(3/20)=6天。故选C。\\n",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2025Q124', year: 2025, subject: "管综 199", section: "math", number: 125,
      stem: "如图,圆的半径为2,圆心角∠AOB= 120°,点C是劣弧AB ⏞上的动点,则四边形 AOBC面积的最大值为( )。",
      options: ["√3", "2√3", "4", "3√3", "4√3"], answer: 1,
      analysis: "圆心角 ，则 ，四边形面积公式可表示为对角线 乘积的一半乘以对角线夹角的sin 值，当AB 垂直于OC 时，sin 值最大为1，此时四 边形面积最大，为 ．",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2025Q125', year: 2025, subject: "管综 199", section: "math", number: 126,
      stem: "如图,在大半球中挖去一个同心小半球,小半球直径为大半球直径的一半,若小半球 的体积为20cm3,则剩下部分的体积为( )。",
      options: ["160cm3", "140cm3", "100cm3", "80cm3", "60cm3"], answer: 1,
      analysis: "小球与大球半径比为1：2，则小球大球体积比为1：8，因此小半球与大半 球体积比也是1：8，因此剩余部分是小半球体积的7 倍，即140",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2026Q132', year: 2026, subject: "管综 199", section: "math", number: 133,
      stem: "某工厂生产一批电子产品，计划25天完成。开始生产5天后，生产效率提高了25%，则完成这批电子产品的生产还需要（）天.",
      options: ["10", "12", "13", "15", "16"], answer: 4,
      analysis: "设原来每天的效率为1，总工作量为25，则生产5天后效率为1.25，则还需要生产 (25−5)÷1.25=16 天。故选E。",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2026Q133', year: 2026, subject: "管综 199", section: "math", number: 134,
      stem: "对于实数*，［*］表示不超过x的最大正整数，则［/i 1HI 21H［ 51.+［ /161=（）.",
      options: ["40", "39", "38", "28", "16"], answer: 2,
      analysis: "[√1]=1，[√4]=2，[√9]=3，[√16]=4，则 [√1]=[√2]=[√3]=1，[√4]=[√5]=[√6]=[√7]=[√8]=2，[√9]=[√10]=[√11]=[√12]=[√13]=[√14]=[√15]=3，[√16]=4。因此 [√1]+[√2]+…+[√16]=1×3+2×5+3×7+4=38。故选C。",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2026Q134', year: 2026, subject: "管综 199", section: "math", number: 135,
      stem: "甲、乙两人驾车分别从A、B两地同时出发，相向而行，甲行驶50千米后与乙相遇，之后甲提速21%，乙的速度保持不变，他们继续前进，当甲到达B地时，乙恰好到达A地，则A、B两地之间的距离为（）.",
      options: ["120千米", "115千米", "110千米", "105千米", "100千米"], answer: 3,
      analysis: "设 A、B 两地之间的距离为 S 千米。相遇前甲走 50 千米、乙走 S−50 千米，时间相同、路程比=速度比，则 v甲/v乙=50/(S−50)。相遇后甲提速 21% 走完 S−50 千米，乙同时走完 50 千米，则 v甲/v乙=(S−50)/(50×1.21)。两式相乘得 (v甲/v乙)²=50/60.5=100/121，则 v甲/v乙=10/11，则 50/(S−50)=10/11，得 S=105。故选D。",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2026Q135', year: 2026, subject: "管综 199", section: "math", number: 136,
      stem: "某单位有85人参加了长城、故宫、颐和园的游览，游览了这三地的人数分别为60、40、40，游览全部三地的人数为a，只游览长城和故宫的人数为b，只游览故宫和顾和园的人数力c，只游览了长城和颐和园的人数为d，若a:b：：d=1:2:3：4，则仅游览了一地的人数为（）人.",
      options: ["29", "31", "33", "35", "37"], answer: 3,
      analysis: "令 a=k，b=2k，c=3k，d=4k。仅游览一地的人数为 (60−7k)+(40−6k)+(40−8k)，加上只游两地的人数 b+c+d=9k 与三地都游的人数 a=k，总数 85=140−21k+10k=140−11k，解得 k=5。故仅游览了一地的人数为 140−21k=35 人。故选D。",
      method: "问题求解"
    , passage: ''},
{
      id: 'R2026Q136', year: 2026, subject: "管综 199", section: "sufficiency", number: 137,
      stem: "设 （　）=ax’+bx+C，其中a，b,c为实数，则f（x）>0.（1）a, b,c为等比数列•（2）a>0.",
      options: ["条件（1）充分，但条件（2）不充分。", "条件（2）充分，但条件（1）不充分。", "条件（1）和（2）单独都不充分，但联合起来充分。", "条件（1）充分，条件（2）也充分。", "条件（1）和（2）单独都不充分，联合起来也不充分。"], answer: 2,
      analysis: "当a 0时， x）>0恒成立A<0•余件（1）：Q，6,0成等比例数列台62=aC且a,b,C 0，不能保证a>0，条件（1）不充分、条件（2）：a>0，不能保证A<0，条件（2） 4>0，联合充分.",
      method: "条件充分性判断"
    , passage: ''},
{
      id: 'R2026Q137', year: 2026, subject: "管综 199", section: "sufficiency", number: 138,
      stem: "设a，b.c为非零实数，则能确定回+1+旦+1abd的售.（1）abc>0.（2）ab>0.",
      options: ["条件（1）充分，但条件（2）不充分。", "条件（2）充分，但条件（1）不充分。", "条件（1）和（2）单独都不充分，但联合起来充分。", "条件（1）充分，条件（2）也充分。", "条件（1）和（2）单独都不充分，联合起来也不充分。"], answer: 4,
      analysis: "条件（1）：abc＞0，则a，b，0为3个正数或1个正数2个负数，Q b日+100 4或0，条件（1）不充分、条件（2）：a6>0， 少 的信息，条件（2）不克分，联合条件（1）和条件（2）：ab>0‘ a.b.c为3个正数或Q，b为负数，C为正数，则旦+旦+日+Q0g -4或0，联合不充分，",
      method: "条件充分性判断"
    , passage: ''},
{ id: 'en2015_q21', year: 2015, subject: "英语（二）", section: "细节事实题", number: 21,
      passage: "A new study suggests that contrary to most surveys, people are actually more stressed at home than at work. Researchers measured people's cortisol, which is a stress marker, while they were at work and while they were at home and found it higher at what is supposed to be a place of refuge. \"Further contradicting conventional wisdom, we found that women as well as men have lower levels of stress at work than at home,\" writes one of the researchers, Sarah Damaske. In fact women even say they feel better at work, she notes. \"It is men, not women, who report being happier at home than at work.\" Another surprise is that the findings hold true for both those with children and without, but more so for nonparents. This is why people who work outside the home have better health. What the study doesn't measure is whether people are still doing work when they're at home, whether it is household work or work brought home from the office. For many men, the end of the workday is a time to kick back. For women who stay home, they never get to leave the office. And for women who work outside the home, they often are playing catch-up-with-household tasks. With the blurring of roles, and the fact that the home front lags well behind the workplace in making adjustments for working women, it's not surprising that women are more stressed at home. But it's not just a gender thing. At work, people pretty much know what they're supposed to be doing: working, making money, doing the tasks they have to do in order to draw an income. The bargain is very pure: Employee puts in hours of physical or mental labor and employee draws out life-sustaining moola. On the home front, however, people have no such clarity. Rare is the household in which the division of labor is so clinically and methodically laid out. There are a lot of tasks to be done, there are inadequate rewards for most of them. Your home colleagues - your family - have no clear rewards for their labor; they need to be talked into it, or if they're teenagers, threatened with complete removal of all electronic devices. Plus, they're your family. You cannot fire your family. You never really get to go home from home. So it's not surprising that people are more stressed at home. Not only are the tasks apparently infinite, the co-workers are much harder to motivate. .3. ( ­ 14 ® )",
      stem: "According to Paragraph 1, most previous surveys found that home __",
      options: ["offered greater relaxation than the workplace","was an ideal place for stress measurement","generated more stress than the workplace","was an umealistic place for relaxation"], answer: 0,
      analysis: "事实细节题。根据题干定位在首段首句。首句讲到“A new study suggests that contrary to most surveys, people are actually more stressed at home than at work. ’，意为“一项 新的研究表明，人们在家里的压力事实上要大于在工作时的压力，这与绝大部分的研究相反”。 由此可知，以往的研究认为人们在家里的压力小于工作。A项意 “与工作场所相比，家能提供 更多的放松”，与原文意思表述一致，为正确答案，故选A。",
      method: "细节事实题" },
    { id: 'en2015_q22', year: 2015, subject: "英语（二）", section: "细节事实题", number: 22,
      passage: "A new study suggests that contrary to most surveys, people are actually more stressed at home than at work. Researchers measured people's cortisol, which is a stress marker, while they were at work and while they were at home and found it higher at what is supposed to be a place of refuge. \"Further contradicting conventional wisdom, we found that women as well as men have lower levels of stress at work than at home,\" writes one of the researchers, Sarah Damaske. In fact women even say they feel better at work, she notes. \"It is men, not women, who report being happier at home than at work.\" Another surprise is that the findings hold true for both those with children and without, but more so for nonparents. This is why people who work outside the home have better health. What the study doesn't measure is whether people are still doing work when they're at home, whether it is household work or work brought home from the office. For many men, the end of the workday is a time to kick back. For women who stay home, they never get to leave the office. And for women who work outside the home, they often are playing catch-up-with-household tasks. With the blurring of roles, and the fact that the home front lags well behind the workplace in making adjustments for working women, it's not surprising that women are more stressed at home. But it's not just a gender thing. At work, people pretty much know what they're supposed to be doing: working, making money, doing the tasks they have to do in order to draw an income. The bargain is very pure: Employee puts in hours of physical or mental labor and employee draws out life-sustaining moola. On the home front, however, people have no such clarity. Rare is the household in which the division of labor is so clinically and methodically laid out. There are a lot of tasks to be done, there are inadequate rewards for most of them. Your home colleagues - your family - have no clear rewards for their labor; they need to be talked into it, or if they're teenagers, threatened with complete removal of all electronic devices. Plus, they're your family. You cannot fire your family. You never really get to go home from home. So it's not surprising that people are more stressed at home. Not only are the tasks apparently infinite, the co-workers are much harder to motivate. .3. ( ­ 14 ® )",
      stem: "According to Damaske, who are likely to be the happiest at home?",
      options: ["Working mothers","Childless husbands","Working fathers","Childless wives"], answer: 1,
      analysis: "事实细节题。文章第二段第三、四句提到“It is men not women,who report being happier at home than at work..， but more so for non-parents” ，即“研究发现是男人，而不是女 人，在家比在工作中更高兴。更令人吃惊的是，研究发现，这种情况对于有孩子和没有孩子都是这 样的，尤其是对于没有孩子的男人们。”综合对比，没有孩子的丈夫在家里最有幸福感，故选B。",
      method: "细节事实题" },
    { id: 'en2015_q26', year: 2015, subject: "英语（二）", section: "细节事实题", number: 26,
      passage: "For years, studies have found that first-generation college students - those who do not have a parent with a college degree - lag other students on a range of education achievement factors. Their grades are lower and their dropout rates are higher. But since such students are most likely to advance economically if they succeed in higher education, colleges and universities have pushed for decades to recruit more of them. This has created \"a paradox\" in that recruiting first-generation students, but then watching many of them fail, means that higher education has \"continued to reproduce and widen, rather than close\" an achievement gap based on social class, according to the depressing beginning of a paper forthcoming in the journal Psychological Science. But the article is actually quite optimistic, as it outlines a potential solution to this problem, suggesting that an approach (which involves a one-hour, next-to-no-cost program) can close 63 percent of the achievement gap (measured by such factors as grades) between first-generation and other students. The authors of the paper are from different universities, and their findings are based on a study involving 147 students (who completed the project) at an unnamed private university. First generation was defined as not having a parent with a four-year college degree. Most of the first-generation students (59.1 percent) were recipients of Pell Grants, a federal grant for undergraduates with financial need, while this was true only for 8.6 percent of the students with at least one parent with a four-year degree. Their thesis - that a relatively modest intervention could have a big impact - was based on the view that first-generation students may be most lacking not in potential but in practical knowledge about how to deal with the issues that face most college students. They cite past research by several authors to show that this is the gap that must be narrowed to close the achievement gap. Many first-generation students \"struggle to navigate the middle-class culture of higher education, learn the 'rules of the game,' and take advantage of college resources,\" they write. And this becomes more of a problem when colleges don't talk about the class advantages and disadvantages of different groups of students. \"Because US colleges and universities seldom acknowledge how social class can affect students' educational experiences, many first-generation students lack insight about why they are struggling and do not understand how students 'like them' can improve.\" .5. ( ­ 14 ® )",
      stem: "Recruiting more first-generation students has __",
      options: ["reduced their dropout rates","narrowed the achievement gap","missed its original purpose","depressed college students"], answer: 2,
      analysis: "文章一开始将第一代大学生（也就是父母均无大学学位的大学生）描述为成 绩低且辍学率高的低学术成就人群——他们如果在高等教育上取得成绩，则更容易获得经济上 的成功。第四句说的是虽然招录更多的第一代大学生，但是带来的是更多的第一代大学生的失 败。这也就意味着高等教育不仅没能达到其缩小学术成就差距的目的，反而适得其反。原文中 的“a paradox”与C项的“missed its original purpose” 是同义替换，paradox 意为“自相矛盾，似是 而非的观点”，故选C。",
      method: "细节事实题" },
    { id: 'en2015_q27', year: 2015, subject: "英语（二）", section: "细节事实题", number: 27,
      passage: "For years, studies have found that first-generation college students - those who do not have a parent with a college degree - lag other students on a range of education achievement factors. Their grades are lower and their dropout rates are higher. But since such students are most likely to advance economically if they succeed in higher education, colleges and universities have pushed for decades to recruit more of them. This has created \"a paradox\" in that recruiting first-generation students, but then watching many of them fail, means that higher education has \"continued to reproduce and widen, rather than close\" an achievement gap based on social class, according to the depressing beginning of a paper forthcoming in the journal Psychological Science. But the article is actually quite optimistic, as it outlines a potential solution to this problem, suggesting that an approach (which involves a one-hour, next-to-no-cost program) can close 63 percent of the achievement gap (measured by such factors as grades) between first-generation and other students. The authors of the paper are from different universities, and their findings are based on a study involving 147 students (who completed the project) at an unnamed private university. First generation was defined as not having a parent with a four-year college degree. Most of the first-generation students (59.1 percent) were recipients of Pell Grants, a federal grant for undergraduates with financial need, while this was true only for 8.6 percent of the students with at least one parent with a four-year degree. Their thesis - that a relatively modest intervention could have a big impact - was based on the view that first-generation students may be most lacking not in potential but in practical knowledge about how to deal with the issues that face most college students. They cite past research by several authors to show that this is the gap that must be narrowed to close the achievement gap. Many first-generation students \"struggle to navigate the middle-class culture of higher education, learn the 'rules of the game,' and take advantage of college resources,\" they write. And this becomes more of a problem when colleges don't talk about the class advantages and disadvantages of different groups of students. \"Because US colleges and universities seldom acknowledge how social class can affect students' educational experiences, many first-generation students lack insight about why they are struggling and do not understand how students 'like them' can improve.\" .5. ( ­ 14 ® )",
      stem: "The authors of the research article are optimistic because __",
      options: ["their findings appeal to students","the recruiting rate has increased","the problem is solvable","their approach is costless"], answer: 2,
      analysis: "第二段第一句“But the article is actually quite optimistic, as it outlines a poten- tial solution to this problem”中的as 引导原因状语从句，点明因果关系，说的是本书作者很乐观， 因为有这一问题的解决方案，这跟C项意思相吻合，即“该问题是可以解决的”。原文没有提到 论文作者的研究方法是无需付出代价的，排除D项。由原文第一段第四句话可知，院校的扩招 会使矛盾恶化，这一现象明显不会使作者持乐观态度，排除B项。原文没有提到有关研究结果 对学生的吸引力的话题，排除A项，故选C。",
      method: "细节事实题" },
    { id: 'en2015_q31', year: 2015, subject: "英语（二）", section: "细节事实题", number: 31,
      passage: "Even in traditional offices, \"the lingua franca of corporate America has gotten much more emotional and much more right-brained than it was 20 years ago,\" said Harvard Business School professor Nancy Koehn. She started spinning off examples. \"If you and I parachuted back to Fortune 500 companies in 1990, we would see much less frequent use of terms like journey, mission, passion. There were goals, there were strategies, there were objectives, but we didn't talk about energy; we didn't talk about passion.\" Koehn pointed out that this new era of corporate vocabulary is very \"team\"-oriented - and not by coincidence. \"Let's not forget sports - m male-dominated corporate America, it's still a big deal. It's not explicitly conscious; it's the idea that I'm a coach, and you're my team, and we're in this together. There are lots and lots of CEOs in very different companies, but most think of themselves as coaches and this is their team and they want to win. \" These terms are also intended to infuse work with meaning - and, as Rakesh Khurana, another professor, points out, increase allegiance to the firm. \"You have the importation of terminology that historically used to be associated with non-profit organizations and religious organizations: terms like vision, values, passion, and purpose,\" said Khurana. This new focus on personal fulfillment can help keep employees motivated amid increasingly loud debates over work-life balance. The \"mommy wars\" of the 1990s are still going on today, prompting arguments about why women still can't have it all and books like Sheryl Sandberg's Lean In, whose title has become a buzzword in its own right. Terms like unplug, ofjline, life-hack, bandwidth, and capacity are all about setting boundaries between the office and the home. But if your work is your \"passion,\" you'll be more likely to devote yourself to it, even if that means going home for dinner and then working long after the kids are in bed. But this seems to be the irony of office speak: Everyone makes fun of it, but managers love it, companies depend on it, and regular people willingly absorb it. As a linguist once said, \"You can get people to think it's nonsense at the same time that you buy into it.\" In a workplace that's fundamentally indifferent to your life and its meaning, office speak can help you figure out how you relate to your work - and how your work defines who you are. .7. ( ­ 14 ® )",
      stem: "According to Nancy Koehn, office language has become __",
      options: ["less strategic","less energetic","more objective","more emotional"], answer: 3,
      analysis: "细节题。由首段第一句“Even in traditional offices...much more emotional” 可 知该题答案为A。同时，题干中的office language 对应文中的 lingua franca of corporate（公司通用 语），has become 对应文中的has gotten，所以D项中的more emotional 对应文中的more emotional and much more right-brained，故选D。",
      method: "细节事实题" },
    { id: 'en2015_q32', year: 2015, subject: "英语（二）", section: "细节事实题", number: 32,
      passage: "Even in traditional offices, \"the lingua franca of corporate America has gotten much more emotional and much more right-brained than it was 20 years ago,\" said Harvard Business School professor Nancy Koehn. She started spinning off examples. \"If you and I parachuted back to Fortune 500 companies in 1990, we would see much less frequent use of terms like journey, mission, passion. There were goals, there were strategies, there were objectives, but we didn't talk about energy; we didn't talk about passion.\" Koehn pointed out that this new era of corporate vocabulary is very \"team\"-oriented - and not by coincidence. \"Let's not forget sports - m male-dominated corporate America, it's still a big deal. It's not explicitly conscious; it's the idea that I'm a coach, and you're my team, and we're in this together. There are lots and lots of CEOs in very different companies, but most think of themselves as coaches and this is their team and they want to win. \" These terms are also intended to infuse work with meaning - and, as Rakesh Khurana, another professor, points out, increase allegiance to the firm. \"You have the importation of terminology that historically used to be associated with non-profit organizations and religious organizations: terms like vision, values, passion, and purpose,\" said Khurana. This new focus on personal fulfillment can help keep employees motivated amid increasingly loud debates over work-life balance. The \"mommy wars\" of the 1990s are still going on today, prompting arguments about why women still can't have it all and books like Sheryl Sandberg's Lean In, whose title has become a buzzword in its own right. Terms like unplug, ofjline, life-hack, bandwidth, and capacity are all about setting boundaries between the office and the home. But if your work is your \"passion,\" you'll be more likely to devote yourself to it, even if that means going home for dinner and then working long after the kids are in bed. But this seems to be the irony of office speak: Everyone makes fun of it, but managers love it, companies depend on it, and regular people willingly absorb it. As a linguist once said, \"You can get people to think it's nonsense at the same time that you buy into it.\" In a workplace that's fundamentally indifferent to your life and its meaning, office speak can help you figure out how you relate to your work - and how your work defines who you are. .7. ( ­ 14 ® )",
      stem: "\"Team\"-oriented corporate vocabulary is closely related to __",
      options: ["sports culture","gender difference","historical incidents","athletic executives"], answer: 0,
      analysis: "细节题。第二段讲到“ ...is very ‘team’-oriented—and not by coincidence. Let's not forget sports..”第一句强调基于团队的公司语言并非源于偶然，而是源于体育文化，第 二句出现了 sports，第三句和第四句都出现coach 和team，这些词都与运动相关，所以A项“体育文化”正确。原文没有提及和\"historical incidents”（历史事件）有关的内容，排除C项。原文第二段提到了“男性占主导的美国企业”，但除此之外没有任何有关“性别差异”的内容，排除B 项。原文第二段提到 CEOs将自己比喻体育比赛中的教练，但没有出现与“体育管理者”相关 的内容，排除D项，故选A。",
      method: "细节事实题" },
    { id: 'en2016_q21', year: 2016, subject: "英语（二）", section: "细节事实题", number: 21,
      passage: "It's true that high-school coding classes aren't essential for learning computer science in college. Students without experience can catch up after a few introductory courses, said Tom Cortina, the assistant dean at Carnegie Mellon's School of Computer Science. However, Cortina said, early exposure is beneficial. When younger kids learn computer science, they learn that it's not just a confusing, endless string of letters and numbers - but a tool to build apps, or create artwork, or test hypotheses. It's not as hard for them to transform their thought processes as it is for older students. Breaking down problems into bite-sized chunks and using code to solve them becomes normal. Giving more children this training could increase the number of people interested in the field and help fill the jobs gap, Cortina said. Students also benefit from learning something about coding before they get to college, where introductory computer-science classes are packed to the brim, which can drive the less-experienced or -determined students away. The Flatiron School, where people pay to learn programming, started as one of the many coding bootcamps that's become popular for adults looking for a career change. The high-schoolers get the same curriculum, but \"we try to gear lessons toward things they're interested in,\" said Victoria Friedman, an instructor. For instance, one of the apps the students are developing suggests movies based on your mood. The students in the Flatiron class probably won't drop out of high school and build the next Facebook. Programming languages have a quick turnover, so the \"Ruby on Rails\" language they learned may not even be relevant by the time they enter the job market. But the skills they learn - how to think logically through a problem and organize the results - apply to any coding language, said Deborah Seehorn, an education consultant for the state of North Carolina. Indeed, the Flatiron students might not go into IT at all. But creating a future army of coders is not the sole purpose of the classes. These kids are going to be surrounded by computers - in their pockets, in their offices, in their homes - for the rest of their lives. The younger they learn how computers think, how to coax the machine into producing what they want - the earlier they learn that they have the power to do that - the better. ¯i½ ( -=. ) -iA.° .3 . ( .fr-- 1 4 Ji )",
      stem: "Cortina holds that early exposure to computer science makes it easier to __",
      options: ["complete future job training","remodel the way of thinking","formulate logical hypotheses","perfect artwork production"], answer: 1,
      analysis: "由 Cortina 定位在第二段。首段说 coding classes aren't essential（不重要），第 二段引出中心一 -Cortina 认 较早接触电脑是有益的（beneficial），紧接着具体说明好处在于： 他们学习了电脑知识就懂得如何去开发应用程序、从事艺术创作，或者验证假设。这是典型的 欲扬先抑。答案关键句在于第三句的比较：It's not as hard for them to transform their thought processes as it is for older students. 对于他们来说与大孩子相比，改变思维并不难。综上所述，B 项“remodel the way of thinking” 是对原文“transform their thought”的同义改写。",
      method: "细节事实题" },
    { id: 'en2016_q22', year: 2016, subject: "英语（二）", section: "细节事实题", number: 22,
      passage: "It's true that high-school coding classes aren't essential for learning computer science in college. Students without experience can catch up after a few introductory courses, said Tom Cortina, the assistant dean at Carnegie Mellon's School of Computer Science. However, Cortina said, early exposure is beneficial. When younger kids learn computer science, they learn that it's not just a confusing, endless string of letters and numbers - but a tool to build apps, or create artwork, or test hypotheses. It's not as hard for them to transform their thought processes as it is for older students. Breaking down problems into bite-sized chunks and using code to solve them becomes normal. Giving more children this training could increase the number of people interested in the field and help fill the jobs gap, Cortina said. Students also benefit from learning something about coding before they get to college, where introductory computer-science classes are packed to the brim, which can drive the less-experienced or -determined students away. The Flatiron School, where people pay to learn programming, started as one of the many coding bootcamps that's become popular for adults looking for a career change. The high-schoolers get the same curriculum, but \"we try to gear lessons toward things they're interested in,\" said Victoria Friedman, an instructor. For instance, one of the apps the students are developing suggests movies based on your mood. The students in the Flatiron class probably won't drop out of high school and build the next Facebook. Programming languages have a quick turnover, so the \"Ruby on Rails\" language they learned may not even be relevant by the time they enter the job market. But the skills they learn - how to think logically through a problem and organize the results - apply to any coding language, said Deborah Seehorn, an education consultant for the state of North Carolina. Indeed, the Flatiron students might not go into IT at all. But creating a future army of coders is not the sole purpose of the classes. These kids are going to be surrounded by computers - in their pockets, in their offices, in their homes - for the rest of their lives. The younger they learn how computers think, how to coax the machine into producing what they want - the earlier they learn that they have the power to do that - the better. ¯i½ ( -=. ) -iA.° .3 . ( .fr-- 1 4 Ji )",
      stem: "In delivering lessons for high-schoolers, Flatiron has considered their __",
      options: ["experience","interest","career prospects","academic backgrounds"], answer: 1,
      analysis: "由关键词定位到第四段。其中 deliver 是 gear 的同义改写，lesson 是 curricu- Lum的同义改写。The high-schoolers get the same curriculum, but\" we try to gear lessons toward things they’re interested in”（高中生们上同样的课程，但是“我们力图以他们的兴趣来调整课 程”），说明该校开设课程是主要考虑到“学生的兴趣”，故选B。",
      method: "细节事实题" },
    { id: 'en2016_q26', year: 2016, subject: "英语（二）", section: "细节事实题", number: 26,
      passage: "Biologists estimate that as many as 2 million lesser prairie chickens - a kind of bird living on stretching grasslands - once lent red to the often grey landscape of the midwestern and southwestern United States. But just some 22,000 birds remain today, occupying about 16% of the species' historic range. The crash was a major reason the U.S. Fish and Wildlife Service (USFWS) decided to formally list the bird as threatened. \"The lesser prairie chicken is in a desperate situation,\" said USFWS Director Daniel Ashe. Some environmentalists, however, were disappointed. They had pushed the agency to designate the bird as \"endangered,\" a status that gives federal officials greater regulatory power to crack down on threats. But Ashe and others argued that the \"threatened\" tag gave the federal government flexibility to try out new, potentially less confrontational conservation approaches. In particular, they called for forging closer collaborations with western state governments, which are often uneasy with federal action, and with the private landowners who control an estimated 95% of the prairie chicken's habitat. Under the plan, for example, the agency said it would not prosecute landowners or businesses that unintentionally kill, harm, or disturb the bird, as long as they had signed a range-wide management plan to restore prairie chicken habitat. Negotiated by USFWS and the states, the plan requires individuals and businesses that damage habitat as part of their operations to pay into a fund to replace every acre destroyed with 2 new acres of suitable habitat. The fund will also be used to compensate landowners who set aside habitat. USFWS also set an interim goal of restoring prairie chicken populations to an annual average of 67,000 birds over the next 10 years. And it gives the Western Association of Fish and Wildlife Agencies (WAFWA), a coalition of state agencies, the job of monitoring progress. Overall, the idea is to let \"states remain in the driver's seat for managing the species,\" Ashe said. Not everyone buys the win-win rhetoric. Some Congress members are trying to block the plan, and at least a dozen industry groups, four states, and three environmental groups are challenging it in federal court. Not surprisingly, industry groups and states generally argue it goes too far; environmentalists say it doesn't go far enough. \"The federal government is giving responsibility for managing the bird to the same industries that are pushing it to extinction,\" says biologist Jay Lininger. ¯i½ ( --=. ) -iA.° .5. ( ­ 1 4 Ji )",
      stem: "The major reason for listing the lesser prairie chicken as threatened is __",
      options: ["its drastically decreased population","the underestimate of the grassland acreage","a desperate appeal from some biologists","the insistence of private landowners"], answer: 0,
      analysis: "首段通过数据对比2 million 和22,000，同 But 连接突出数量变化，第二段用 crash 继续总结，本题既考查 crash（碰撞；暴跌），也考查上下文的逻辑联系，以确定“数量减少” 这一核心概念，结合选项，A 项中“drastically decreased population”就是对这一意思的同义改写， 故选 A。",
      method: "细节事实题" },
    { id: 'en2016_q27', year: 2016, subject: "英语（二）", section: "细节事实题", number: 27,
      passage: "Biologists estimate that as many as 2 million lesser prairie chickens - a kind of bird living on stretching grasslands - once lent red to the often grey landscape of the midwestern and southwestern United States. But just some 22,000 birds remain today, occupying about 16% of the species' historic range. The crash was a major reason the U.S. Fish and Wildlife Service (USFWS) decided to formally list the bird as threatened. \"The lesser prairie chicken is in a desperate situation,\" said USFWS Director Daniel Ashe. Some environmentalists, however, were disappointed. They had pushed the agency to designate the bird as \"endangered,\" a status that gives federal officials greater regulatory power to crack down on threats. But Ashe and others argued that the \"threatened\" tag gave the federal government flexibility to try out new, potentially less confrontational conservation approaches. In particular, they called for forging closer collaborations with western state governments, which are often uneasy with federal action, and with the private landowners who control an estimated 95% of the prairie chicken's habitat. Under the plan, for example, the agency said it would not prosecute landowners or businesses that unintentionally kill, harm, or disturb the bird, as long as they had signed a range-wide management plan to restore prairie chicken habitat. Negotiated by USFWS and the states, the plan requires individuals and businesses that damage habitat as part of their operations to pay into a fund to replace every acre destroyed with 2 new acres of suitable habitat. The fund will also be used to compensate landowners who set aside habitat. USFWS also set an interim goal of restoring prairie chicken populations to an annual average of 67,000 birds over the next 10 years. And it gives the Western Association of Fish and Wildlife Agencies (WAFWA), a coalition of state agencies, the job of monitoring progress. Overall, the idea is to let \"states remain in the driver's seat for managing the species,\" Ashe said. Not everyone buys the win-win rhetoric. Some Congress members are trying to block the plan, and at least a dozen industry groups, four states, and three environmental groups are challenging it in federal court. Not surprisingly, industry groups and states generally argue it goes too far; environmentalists say it doesn't go far enough. \"The federal government is giving responsibility for managing the bird to the same industries that are pushing it to extinction,\" says biologist Jay Lininger. ¯i½ ( --=. ) -iA.° .5. ( ­ 1 4 Ji )",
      stem: "The \"threatened\" tag disappointed some environmentalists in that it __",
      options: ["was a give-in to governmental pressure","would involve fewer agencies in action","granted less federal regulatory power","went against conservation policies"], answer: 2,
      analysis: "由The\"threatened\" tag 和 disappointed some environmentalists 定位到第二段第 三句。题干中的 in that 问及原因，第四句讲到“They had pushed the agency to designate the bird as‘endangered’ ，a status that gives federal officials greater regulatory power to crack down on threats. ”，即他们希望能将 prairie chickens 归为“endangered”（濒临灭绝）这一物种，濒危物种将 会加强让官方保护的力度（crack down，制裁力度）。而目前这一期望落空，故反话正说，对应C 项“less federal regulatory power”（联邦保护力度较弱）。",
      method: "细节事实题" },
    { id: 'en2016_q31', year: 2016, subject: "英语（二）", section: "细节事实题", number: 31,
      passage: "That everyone's too busy these days is a cliche. But one specific complaint is made especially mournfully: There's never any time to read. What makes the problem thornier is that the usual time-management techniques don't seem sufficient. The web's full of articles offering tips on making time to read: \"Give up TV\" or \"Carry a book with you at all times.\" But in my experience, using such methods to free up the odd 30 minutes doesn't work. Sit down to read and the flywheel of work-related thoughts keeps spinning - or else you're so exhausted that a challenging book's the last thing you need. The modem mind, Tim Parks, a novelist and critic, writes, \"is overwhelmingly inclined toward communication... It is not simply that one is interrupted; it is that one is actually inclined to interruption.\" Deep reading requires not just time, but a special kind of time which can't be obtained merely by becoming more efficient. In fact, \"becoming more efficient\" is part of the problem. Thinking of time as a resource to be maximised means you approach it instrumentally, judging any given moment as well spent only in so far as it advances progress toward some goal. Immersive reading, by contrast, depends on being willing to risk inefficiency, goallessness, even time-wasting. Try to slot it in as a to-do list item and you'll manage only goal-focused reading - useful, sometimes, but not the most fulfilling kind. \"The future comes at us like empty bottles along an unstoppable and nearly infinite conveyor belt,\" writes Gary Eberle in his book Sacred Time, and \"we feel a pressure to fill these different-sized bottles (days, hours, minutes) as they pass, for if they get by without being filled, we will have wasted them.\" No mind-set could be worse for losing yourself in a book. So what does work? Perhaps surprisingly, scheduling regular times for reading. You'd think this might fuel the efficiency mind-set, but in fact, Eberle notes, such ritualistic behaviour helps us \"step outside time's flow\" into \"soul time.\" You could limit distractions by reading only physical books, or on single-purpose e-readers. \"Carry a book with you at all times\" can actually work, too - providing you dip in often enough, so that reading becomes the default state from which you temporarily surface to take care of business, before dropping back down. On a really good day, it no longer feels as if you're \"making time to read,\" but just reading, and making time for everything else. ѭi½ ( -=. ) -iA.ʠ .7. ( ­ 1 4 Ji )",
      stem: "The usual time-management techniques don't work because __",
      options: ["what they can offer does not ease the modem mind","what challenging books demand is repetitive reading","what people often forget is carrying a book with them","what deep reading requires cannot be guaranteed"], answer: 3,
      analysis: "题干：传统的时间管理方法不起作用的原因是什么？根据题干定位到第二 段首句，“the usual time-management techniques don't seem sufficient” 是题干的同义替换。整段都 在分析过程环节，末句指出深入阅读不仅需要时间，而且是仅仅通过提高效率无法获得的一种 时间。由此可知，深度阅读所需要的条件得不到保障，D项是原文末句的同义替换，故选D。",
      method: "细节事实题" },
    { id: 'en2016_q32', year: 2016, subject: "英语（二）", section: "细节事实题", number: 32,
      passage: "That everyone's too busy these days is a cliche. But one specific complaint is made especially mournfully: There's never any time to read. What makes the problem thornier is that the usual time-management techniques don't seem sufficient. The web's full of articles offering tips on making time to read: \"Give up TV\" or \"Carry a book with you at all times.\" But in my experience, using such methods to free up the odd 30 minutes doesn't work. Sit down to read and the flywheel of work-related thoughts keeps spinning - or else you're so exhausted that a challenging book's the last thing you need. The modem mind, Tim Parks, a novelist and critic, writes, \"is overwhelmingly inclined toward communication... It is not simply that one is interrupted; it is that one is actually inclined to interruption.\" Deep reading requires not just time, but a special kind of time which can't be obtained merely by becoming more efficient. In fact, \"becoming more efficient\" is part of the problem. Thinking of time as a resource to be maximised means you approach it instrumentally, judging any given moment as well spent only in so far as it advances progress toward some goal. Immersive reading, by contrast, depends on being willing to risk inefficiency, goallessness, even time-wasting. Try to slot it in as a to-do list item and you'll manage only goal-focused reading - useful, sometimes, but not the most fulfilling kind. \"The future comes at us like empty bottles along an unstoppable and nearly infinite conveyor belt,\" writes Gary Eberle in his book Sacred Time, and \"we feel a pressure to fill these different-sized bottles (days, hours, minutes) as they pass, for if they get by without being filled, we will have wasted them.\" No mind-set could be worse for losing yourself in a book. So what does work? Perhaps surprisingly, scheduling regular times for reading. You'd think this might fuel the efficiency mind-set, but in fact, Eberle notes, such ritualistic behaviour helps us \"step outside time's flow\" into \"soul time.\" You could limit distractions by reading only physical books, or on single-purpose e-readers. \"Carry a book with you at all times\" can actually work, too - providing you dip in often enough, so that reading becomes the default state from which you temporarily surface to take care of business, before dropping back down. On a really good day, it no longer feels as if you're \"making time to read,\" but just reading, and making time for everything else. ѭi½ ( -=. ) -iA.ʠ .7. ( ­ 1 4 Ji )",
      stem: "The \"empty bottles\" metaphor illustrates that people feel a pressure to __",
      options: ["update their to-do lists","make passing time fulfilling","carry their plans through","pursue carefree reading"], answer: 1,
      analysis: "题干：“empty bottles”暗喻证明了人们在做什么方面有压力？empty bottles 直接可以在文中 Gary Eberle 所说的话中找到：“The future comes at us like empty bottles..”。其 所说的话是为了说明前一句的观点。因此，该题定位到三段“try to slot...but not the most fulfil- ling kind” ’，该句指出：只会处理目标集中的阅读，这是有用的，但不是最令人满足的。B项“使 流逝的时间更有满足感”是原文的同义替换，故选B。",
      method: "细节事实题" },
    { id: 'en2017_q21', year: 2017, subject: "英语（二）", section: "细节事实题", number: 21,
      passage: "Every Saturday morning, at 9 am, more than 50,000 runners set off to run 5km around their local park. The Parkrun phenomenon began with a dozen friends and has inspired 400 events in the UK and more abroad. Events are free, staffed by thousands of volunteers. Runners range from four years old to grandparents; their times range from Andrew Baddeley's world record 13 minutes 48 seconds up to an hour. Parkrun is succeeding where London's Olympic \"legacy\" is failing. Ten years ago on Monday, it was announced that the Games of the 30th Olympiad would be in London. Planning documents pledged that the great legacy of the Games would be to lever a nation of sport lovers away from their couches. The population would be fitter, healthier and produce more winners. It has not happened. The number of adults doing weekly sport did rise, by nearly 2 million in the run-up to 2012 - but the general population was growing faster. Worse, the numbers are now falling at an accelerating rate. The opposition claims primary school pupils doing at least two hours of sport a week have nearly halved. Obesity has risen among adults and children. Official retrospections continue as to why London 2012 failed to \"inspire a generation.\" The success of Parkrun offers answers. Parkun is not a race but a time trial: Your only competitor is the clock. The ethos welcomes anybody. There is as much joy over a puffed-out first-timer being clapped over the line as there is about top talent shining. The Olympic bidders, by contrast, wanted to get more people doing sport and to produce more elite athletes. The dual aim was mixed up: The stress on success over taking part was intimidating for newcomers. Indeed, there is something a little absurd in the state getting involved in the planning of such a fundamentally \"grassroots\" concept as community sports associations. If there is a role for government, it should really be getting involved in providing common goods - making sure there is space for playing fields and the money to pave tennis and netball courts, and encouraging the provision of all these activities in schools. But successive governments have presided over selling green spaces, squeezing money from local authorities and declining attention on sport in education. Instead of wordy, worthy strategies, future governments need to do more to provide the conditions for sport to thrive. Or at least not make them worse. ¯i½ ( _.::. ) -iA.° .3 . ( ­ 1 4 Ji )",
      stem: "According to Paragraph 1, Parkrun has __",
      options: ["gained great popularity","created many jobs","strengthened community ties","become an official festival"], answer: 0,
      analysis: "精准定位：第一段①句指出公园跑“每周六早上定时举行；每次人数超过5 万”。②句指出公园跑 “始于十来个朋友，如今在全国激起400 场活动，国外更多”。③句指出该活动涉及数千名志愿者。④句 则指出该活动中老少齐上场。综合段落可得知，该活动已赢得巨大欢迎，［A］正确。 命题解密：正确项［A] gained great popularity 是对第一段 Every Saturday morning ... 50, 000",
      method: "细节事实题" },
    { id: 'en2017_q22', year: 2017, subject: "英语（二）", section: "细节事实题", number: 22,
      passage: "Every Saturday morning, at 9 am, more than 50,000 runners set off to run 5km around their local park. The Parkrun phenomenon began with a dozen friends and has inspired 400 events in the UK and more abroad. Events are free, staffed by thousands of volunteers. Runners range from four years old to grandparents; their times range from Andrew Baddeley's world record 13 minutes 48 seconds up to an hour. Parkrun is succeeding where London's Olympic \"legacy\" is failing. Ten years ago on Monday, it was announced that the Games of the 30th Olympiad would be in London. Planning documents pledged that the great legacy of the Games would be to lever a nation of sport lovers away from their couches. The population would be fitter, healthier and produce more winners. It has not happened. The number of adults doing weekly sport did rise, by nearly 2 million in the run-up to 2012 - but the general population was growing faster. Worse, the numbers are now falling at an accelerating rate. The opposition claims primary school pupils doing at least two hours of sport a week have nearly halved. Obesity has risen among adults and children. Official retrospections continue as to why London 2012 failed to \"inspire a generation.\" The success of Parkrun offers answers. Parkun is not a race but a time trial: Your only competitor is the clock. The ethos welcomes anybody. There is as much joy over a puffed-out first-timer being clapped over the line as there is about top talent shining. The Olympic bidders, by contrast, wanted to get more people doing sport and to produce more elite athletes. The dual aim was mixed up: The stress on success over taking part was intimidating for newcomers. Indeed, there is something a little absurd in the state getting involved in the planning of such a fundamentally \"grassroots\" concept as community sports associations. If there is a role for government, it should really be getting involved in providing common goods - making sure there is space for playing fields and the money to pave tennis and netball courts, and encouraging the provision of all these activities in schools. But successive governments have presided over selling green spaces, squeezing money from local authorities and declining attention on sport in education. Instead of wordy, worthy strategies, future governments need to do more to provide the conditions for sport to thrive. Or at least not make them worse. ¯i½ ( _.::. ) -iA.° .3 . ( ­ 1 4 Ji )",
      stem: "The author believes that London's Olympic \"legacy\" has failed to __",
      options: ["boost population growth","promote sport participation","improve the city's image","increase sport hours in schools"], answer: 1,
      analysis: "精准定位：根据题干定位到第二段。该段指出，奥运会遗产预期能够促进国民参与运动、促进国 民健康；结果却是运动人数下降，肥胖人数增加。可见［BJ 正确。 命题解密：正确项［BJ ( fa iled to) promote sport participation 是对第二段⑤至⑨句内容的概括。",
      method: "细节事实题" },
    { id: 'en2017_q26', year: 2017, subject: "英语（二）", section: "细节事实题", number: 26,
      passage: "With so much focus on children's use of screens, it's easy for parents to forget about their own screen use. \"Tech is designed to really suck you in,\" says Jenny Radesky in her study of digital play, \"and digital products are there to promote maximal engagement. It makes it hard to disengage, and leads to a lot of bleed-over into the family routine.\" Radesky has studied the use of mobile phones and tablets at mealtimes by giving mother-child pairs a food-testing exercise. She found that mothers who used devices during the exercise started 20 per cent fewer verbal and 39 per cent fewer nonverbal interactions with their children. During a separate observation, she saw that phones became a source of tension in the family. Parents would be looking at their emails while the children would be making excited bids for their attention. Infants are wired to look at parents' faces to try to understand their world, and if those faces are blank and umesponsive - as they often are when absorbed in a device - it can be extremely disconcerting for the children. Radesky cites the \"still face experiment\" devised by developmental psychologist Ed Tronick in the 1970s. In it, a mother is asked to interact with her child in a normal way before putting on a blank expression and not giving them any visual social feedback: The child becomes increasingly distressed as she tries to capture her mother's attention. \"Parents don't have to be exquisitely present at all times, but there needs to be a balance and parents need to be responsive and sensitive to a child's verbal or nonverbal expressions of an emotional need,\" says Radesky. On the other hand, Tronick himself is concerned that the worries about kids' use of screens are born out of an \"oppressive ideology that demands that parents should always be interacting\" with their children: \"It's based on a somewhat fantasised, very white, very upper-middle-class ideology that says if you're failing to expose your child to 30,000 words you are neglecting them.\" Tronick believes that just because a child isn't learning from the screen doesn't mean there's no value to it - particularly if it gives parents time to have a shower, do housework or simply have a break from their child. Parents, he says, can get a lot out of using their devices to speak to a friend or get some work out of the way. This can make them feel happier, which lets them be more available to their child the rest of the time. ¯i½ ( _.::. ) -iA.° .5. ( ­ 1 4 Ji )",
      stem: "According to Jenny Radesky, digital products are designed to __",
      options: ["simplify routine matters","absorb user attention","better interpersonal relations","increase work efficiency"], answer: 1,
      analysis: "精准定位：首段②③句指出J enny Rad es k y 观点：科技旨在将你真正卷入其中，数字产品就是为了 促进最大参与。这使你难以自拔，且渗透到家庭日常之中。可见Jenny Rad es k y 认为，数字产品的设计 初衷在于“吸引用户注意力”，［BJ 正确。 命题解密：题干＋正确项［BJ 是对②句信息的明确：digita l products are designed to 对应d i gita l",
      method: "细节事实题" },
    { id: 'en2017_q27', year: 2017, subject: "英语（二）", section: "细节事实题", number: 27,
      passage: "With so much focus on children's use of screens, it's easy for parents to forget about their own screen use. \"Tech is designed to really suck you in,\" says Jenny Radesky in her study of digital play, \"and digital products are there to promote maximal engagement. It makes it hard to disengage, and leads to a lot of bleed-over into the family routine.\" Radesky has studied the use of mobile phones and tablets at mealtimes by giving mother-child pairs a food-testing exercise. She found that mothers who used devices during the exercise started 20 per cent fewer verbal and 39 per cent fewer nonverbal interactions with their children. During a separate observation, she saw that phones became a source of tension in the family. Parents would be looking at their emails while the children would be making excited bids for their attention. Infants are wired to look at parents' faces to try to understand their world, and if those faces are blank and umesponsive - as they often are when absorbed in a device - it can be extremely disconcerting for the children. Radesky cites the \"still face experiment\" devised by developmental psychologist Ed Tronick in the 1970s. In it, a mother is asked to interact with her child in a normal way before putting on a blank expression and not giving them any visual social feedback: The child becomes increasingly distressed as she tries to capture her mother's attention. \"Parents don't have to be exquisitely present at all times, but there needs to be a balance and parents need to be responsive and sensitive to a child's verbal or nonverbal expressions of an emotional need,\" says Radesky. On the other hand, Tronick himself is concerned that the worries about kids' use of screens are born out of an \"oppressive ideology that demands that parents should always be interacting\" with their children: \"It's based on a somewhat fantasised, very white, very upper-middle-class ideology that says if you're failing to expose your child to 30,000 words you are neglecting them.\" Tronick believes that just because a child isn't learning from the screen doesn't mean there's no value to it - particularly if it gives parents time to have a shower, do housework or simply have a break from their child. Parents, he says, can get a lot out of using their devices to speak to a friend or get some work out of the way. This can make them feel happier, which lets them be more available to their child the rest of the time. ¯i½ ( _.::. ) -iA.° .5. ( ­ 1 4 Ji )",
      stem: "Radesky's food-testing exercise shows that mothers' use of devices __",
      options: ["takes away babies' appetite","distracts children's attention","slows down babies' verbal development","reduces mother-child communication"], answer: 3,
      analysis: "精准定位：根据题干中关键名词短语Radesky ’ s food testing exerc i se 定位到第二段。该段②句指 出食物测试发现：使用数字设备的母亲与孩子的语言交流减少了20 % ，非语言交流减少了39% 。 可见， 母亲使用数字设备会减少其与孩子的交流，［DJ 正确。 命题解密：正确项［DJ 是对第二段②句所述“食物测试发现”的概括：r educ es 对应 20 per cent",
      method: "细节事实题" },
    { id: 'en2017_q31', year: 2017, subject: "英语（二）", section: "细节事实题", number: 31,
      passage: "Today, widespread social pressure to immediately go to college in conjunction with increasingly high expectations in a fast-moving world often causes students to completely overlook the possibility of taking a gap year. After all, if everyone you know is going to college in the fall, it seems silly to stay back a year, doesn't it? And after going to school for 12 years, it doesn't feel natural to spend a year doing something that isn't academic. But while this may be true, it's not a good enough reason to condemn gap years. There's always a constant fear of falling behind everyone else on the socially perpetuated \"race to the finish line,\" whether that be toward graduate school, medical school or a lucrative career. But despite common misconceptions, a gap year does not hinder the success of academic pursuits - in fact, it probably enhances it. Studies from the United States and Australia show that students who take a gap year are generally better prepared for and perform better in college than those who do not. Rather than pulling students back, a gap year pushes them ahead by preparing them for independence, new responsibilities and environmental changes - all things that first-year students often struggle with the most. Gap year experiences can lessen the blow when it comes to adjusting to college and being thrown into a brand new environment, making it easier to focus on academics and activities rather than acclimation blunders. If you're not convinced of the inherent value in taking a year off to explore interests, then consider its financial impact on future academic choices. According to the National Center for Education Statistics, nearly 80 percent of college students end up changing their majors at least once. This isn't surprising, considering the basic mandatory high school curriculum leaves students with a poor understanding of the vast academic possibilities that await them in college. Many students find themselves listing one major on their college applications, but switching to another after taking college classes. It's not necessarily a bad thing, but depending on the school, it can be costly to make up credits after switching too late in the game. At Boston College, for example, you would have to complete an extra year were you to switch to the nursing school from another department. Taking a gap year to figure things out initially can help prevent stress and save money later on. ¯i½ ( --=. ) -iA.° .7. ( ­ 1 4 Ji )",
      stem: "One of the reasons for high-school graduates not taking a gap year is that __",
      options: ["they think it academically misleading","they have a lot of fun to expect in college","it feels strange to do differently from others","it seems worthless to take off-campus courses"], answer: 2,
      analysis: "精准定位：首段①句说明“毕业生不选择间隔年”的环境因素，即“尽早入学”的社会压力和快速发 展的世界对个人越来越高的要求；②③句补充主观原因：周围人都直入大学，一意孤行显得愚蠢；连读 1 2 年书突然休整一年感觉“有违常理”，［CJ 正确概括了毕业生这种从众心理（群体压力）。",
      method: "细节事实题" },
    { id: 'en2017_q32', year: 2017, subject: "英语（二）", section: "细节事实题", number: 32,
      passage: "Today, widespread social pressure to immediately go to college in conjunction with increasingly high expectations in a fast-moving world often causes students to completely overlook the possibility of taking a gap year. After all, if everyone you know is going to college in the fall, it seems silly to stay back a year, doesn't it? And after going to school for 12 years, it doesn't feel natural to spend a year doing something that isn't academic. But while this may be true, it's not a good enough reason to condemn gap years. There's always a constant fear of falling behind everyone else on the socially perpetuated \"race to the finish line,\" whether that be toward graduate school, medical school or a lucrative career. But despite common misconceptions, a gap year does not hinder the success of academic pursuits - in fact, it probably enhances it. Studies from the United States and Australia show that students who take a gap year are generally better prepared for and perform better in college than those who do not. Rather than pulling students back, a gap year pushes them ahead by preparing them for independence, new responsibilities and environmental changes - all things that first-year students often struggle with the most. Gap year experiences can lessen the blow when it comes to adjusting to college and being thrown into a brand new environment, making it easier to focus on academics and activities rather than acclimation blunders. If you're not convinced of the inherent value in taking a year off to explore interests, then consider its financial impact on future academic choices. According to the National Center for Education Statistics, nearly 80 percent of college students end up changing their majors at least once. This isn't surprising, considering the basic mandatory high school curriculum leaves students with a poor understanding of the vast academic possibilities that await them in college. Many students find themselves listing one major on their college applications, but switching to another after taking college classes. It's not necessarily a bad thing, but depending on the school, it can be costly to make up credits after switching too late in the game. At Boston College, for example, you would have to complete an extra year were you to switch to the nursing school from another department. Taking a gap year to figure things out initially can help prevent stress and save money later on. ¯i½ ( --=. ) -iA.° .7. ( ­ 1 4 Ji )",
      stem: "Studies from the US and Australia imply that taking a gap year helps __",
      options: ["keep students from being unrealistic","lower risks in choosing careers","ease freshmen's financial burdens","relieve freshmen of pressures"], answer: 3,
      analysis: "精准定位：由题干关键词Studi es from the US and Australi a 定位至第三段，本段借美、澳两国研究 指出间隔年能帮助学生做好准备，更顺利地适应大学环境，更自如地应对多数新生最为头疼的问题，巨11 间隔年相当于大学预演环节，使学生提前受到磨炼，减轻适应新环境的压力，［DJ 正确。 命题解密：正确项［DJ 对应③句 l esse n the blow ，其中 fres hm e n 和 pr ess ures 对应②句 a ll th111gs",
      method: "细节事实题" },
    { id: 'en2018_q21', year: 2018, subject: "英语（二）", section: "例证目的题", number: 21,
      passage: "It is curious that Stephen Koziatek feels almost as though he has to justify his efforts to give his students a better future. Mr. Koziatek is part of something pioneering. He is a teacher at a New Hampshire high school where learning is not something of books and tests and mechanical memorization, but practical. When did it become accepted wisdom that students should be able to name the 13th president of the United States but be utterly overwhelmed by a broken bike chain? As Koziatek knows, there is learning in just about everything. Nothing is necessarily gained by forcing students to learn geometry at a graffitied desk stuck with generations of discarded chewing gum. They can also learn geometry by assembling a bicycle. But he's also found a kind of insidious prejudice. Working with your hands is seen as almost a mark of inferiority. Schools in the family of vocational education \"have that stereotype... that it's for kids who can't make it academically,\" he says. On one hand, that viewpoint is a logical product of America's evolution. Manufacturing is not the economic engine that it once was. The job security that the US economy once offered to high school graduates has largely evaporated. More education is the new principle. We want more for our kids, and rightfully so. But the headlong push into bachelor's degrees for all - and the subtle devaluing of anything less - misses an important point: That's not the only thing the American economy needs. Yes, a bachelor's degree opens more doors. But even now, 54 percent of the jobs in the country are middle-skill jobs, such as construction and high-skill manufacturing. But only 44 percent of workers are adequately trained. In other words, at a time when the working class has turned the country on its political head, frustrated that the opportunity that once defined America is vanishing, one obvious solution is staring us in the face. There is a gap in working-class jobs, but the workers who need those jobs most aren't equipped to do them. Koziatek's Manchester School of Technology High School is trying to fill that gap. Koziatek's school is a wake-up call. When education becomes one-size-fits-all, it risks overlooking a nation's diversity of gifts. *°* ( ..::.. ) -ii(.M • 3 • ( 14 Yi )",
      stem: "A broken bike chain is mentioned to show students' lack of --",
      options: ["practical ability","academic training","pioneering spirit","mechanical memorization"], answer: 0,
      analysis: "命题解密：正确项［A] Clack of) practical ability 是对③句be utterly overwhelmed by a broken bike c h ain 及②句practica l 的概括。 对象” 。［CJ 偷换概念：将“ Ko z i ate k 所在学校的开创精神C pioneer ing）”偷换为“学生的开创精神” 。 干扰方式与［BJ 相似，将“当前教育强调的具体对象C mechanical memori zat i o n）”当做“当前教育忽视的对 象／学生欠缺的能力” 。 技巧总结：本题就涉及多个取舍、借代、指代的内容（第二、三段）考查事例写作目的，解题关键在 于分清其中对应关系。具体来看：第二段①②句以取舍no t A bu t B 说明某所高中Ca New H ampshire high sc h ool) 的开创性，③句以另一取舍结构 s hou l d be. . . but be .. . 说明当前传统教育（accepted w i sdom ）的偏好。 随后将两部分对应发现：［A］契合③句be utterly overwhelmed by a broken bike chain （传统教育中“学生欠缺实际技能” ）以及②句pract i ca l C 开创性教育注重实际），故正确。",
      method: "例证目的题" },
    { id: 'en2018_q22', year: 2018, subject: "英语（二）", section: "细节事实题", number: 22,
      passage: "It is curious that Stephen Koziatek feels almost as though he has to justify his efforts to give his students a better future. Mr. Koziatek is part of something pioneering. He is a teacher at a New Hampshire high school where learning is not something of books and tests and mechanical memorization, but practical. When did it become accepted wisdom that students should be able to name the 13th president of the United States but be utterly overwhelmed by a broken bike chain? As Koziatek knows, there is learning in just about everything. Nothing is necessarily gained by forcing students to learn geometry at a graffitied desk stuck with generations of discarded chewing gum. They can also learn geometry by assembling a bicycle. But he's also found a kind of insidious prejudice. Working with your hands is seen as almost a mark of inferiority. Schools in the family of vocational education \"have that stereotype... that it's for kids who can't make it academically,\" he says. On one hand, that viewpoint is a logical product of America's evolution. Manufacturing is not the economic engine that it once was. The job security that the US economy once offered to high school graduates has largely evaporated. More education is the new principle. We want more for our kids, and rightfully so. But the headlong push into bachelor's degrees for all - and the subtle devaluing of anything less - misses an important point: That's not the only thing the American economy needs. Yes, a bachelor's degree opens more doors. But even now, 54 percent of the jobs in the country are middle-skill jobs, such as construction and high-skill manufacturing. But only 44 percent of workers are adequately trained. In other words, at a time when the working class has turned the country on its political head, frustrated that the opportunity that once defined America is vanishing, one obvious solution is staring us in the face. There is a gap in working-class jobs, but the workers who need those jobs most aren't equipped to do them. Koziatek's Manchester School of Technology High School is trying to fill that gap. Koziatek's school is a wake-up call. When education becomes one-size-fits-all, it risks overlooking a nation's diversity of gifts. *°* ( ..::.. ) -ii(.M • 3 • ( 14 Yi )",
      stem: "There exists the prejudice that vocational education is for kids who __",
      options: ["have a stereotyped mind","have no career motivation","are not academically successful","are financially disadvantaged"], answer: 2,
      analysis: "精准定位：第四段指出一种偏见：认为体力劳动是劣等的，职业教育是面向“无法取得学业成功的 孩子” 。 可见［CJ 正确。 命题解密：正确项［C]are not academically successfu l 是对第四段③句can ’t make it academica ll y 的改写。 [A］将第四段③句“职业教育学校有一种模式化认识（Schools in the family of vocational education “ have that stereotype ... ）”改为“职业教育面向的是思维模式化的学生（vocational education is for kids who have a stereotyped mind ）＂。［BJ对第四段③句voca tional. .. who can’t make it 断章取义为“缺乏职 业动机”，实际文中并未提及孩子们的职业动机。［DJ 将第四段②句 infer i ority （指“体力劳动”被认为不 如“脑力劳动”）曲解为 fi nancia ll y disadvantaged （经济条件差），文中并未提及孩子们的家庭经济条件。",
      method: "细节事实题" },
    { id: 'en2018_q26', year: 2018, subject: "英语（二）", section: "词义句义题", number: 26,
      passage: "While fossil fuels - coal, oil, gas - still generate roughly 85 percent of the world's energy supply, it's clearer than ever that the future belongs to renewable sources such as wind and solar. The move to renewables is picking up momentum around the world: They now account for more than half of new power sources going on line. Some growth stems from a commitment by governments and farsighted businesses to fund cleaner energy sources. But increasingly the story is about the plummeting prices of renewables, especially wind and solar. The cost of solar panels has dropped by 80 percent and the cost of wind turbines by close to one-third in the past eight years. In many parts of the world renewable energy is already a principal energy source. In Scotland, for example, wind turbines provide enough electricity to power 95 percent of homes. While the rest of the world takes the lead, notably China and Europe, the United States is also seeing a remarkable shift. In March, for the first time, wind and solar power accounted for more than 10 percent of the power generated in the US, reported the US Energy Information Administration. President Trump has underlined fossil fuels - especially coal - as the path to economic growth. In a recent speech in Iowa, he dismissed wind power as an unreliable energy source. But that message did not play well with many in Iowa, where wind turbines dot the fields and provide 36 percent of the state's electricity generation - and where tech giants like Microsoft are being attracted by the availability of clean energy to power their data centers. The question \"what happens when the wind doesn't blow or the sun doesn't shine?\" has provided a quick put-down for skeptics. But a boost in the storage capacity of batteries is making their ability to keep power flowing around the clock more likely. The advance is driven in part by vehicle manufacturers, who are placing big bets on battery-powered electric vehicles. Although electric cars are still a rarity on roads now, this massive investment could change the picture rapidly in coming years. While there's a long way to go, the trend lines for renewables are spiking. The pace of change in energy sources appears to be speeding up - perhaps just in time to have a meaningful effect in slowing climate change. What Washington does - or doesn't do - to promote alternative energy may mean less and less at a time of a global shift in thought.",
      stem: "The word \"plummeting\" (Line 3, Para. 2) is closest in meaning to __",
      options: ["stabilizing","changing","falling","nsmg"], answer: 2,
      analysis: "精准定位：将被考词所在句（②句）与其前后文（①③句）结合可知：一、②句借But 表明与①句间转 折关联，即②句意在转承①句“可再生能源发展的部分原因：政府及有远见企业所承诺的资金支持”指 出“更为主要的原因： 的价格，尤其是风能和太阳能飞二、③句借solar pane l s 、wind turbines 照应 ②句renewables ，巳specially wind and solar 形成例证关联，即，③句以“太阳能电板、风力涡轮机成本分 别下降so % 、近三分之一”例证②句“ 的价格”。由此不难得知plummeting 意指“正在下降的，正 在降低的”，即［CJ 正确。 命题解密：正确项是对句间语义关联“②句转①句，③句解释②句，lW The cost. .. has dropped by ... by .. .意在说明p lumme ting”的正确解读。 [A］由①句“获得政府及企业资金支持”捏造出“稳定的”之意，却未看透“③句解释②句”关联；［BJ 虽囊括正确项“下降的”之意，却也藏有“增长的”之意，故总体暗示价格波动“ 时升时降”，与③句所示语 义相悖；［DJ 由段中growt h 、in c r eas ing l y 望文生义而来，并未真实把握文意。 技巧总结：词义推断题考查学生结合上下文推断词义的能力，解题关键在：根据句间语义逻辑揣 摩被考词与上下文“同向”、“反向”关系。如本题，只要抓住段中三句语义逻辑“②句转①句（But〕，③句 解释②句（solar. . . wind ... •",
      method: "词义句义题" },
    { id: 'en2018_q27', year: 2018, subject: "英语（二）", section: "细节事实题", number: 27,
      passage: "While fossil fuels - coal, oil, gas - still generate roughly 85 percent of the world's energy supply, it's clearer than ever that the future belongs to renewable sources such as wind and solar. The move to renewables is picking up momentum around the world: They now account for more than half of new power sources going on line. Some growth stems from a commitment by governments and farsighted businesses to fund cleaner energy sources. But increasingly the story is about the plummeting prices of renewables, especially wind and solar. The cost of solar panels has dropped by 80 percent and the cost of wind turbines by close to one-third in the past eight years. In many parts of the world renewable energy is already a principal energy source. In Scotland, for example, wind turbines provide enough electricity to power 95 percent of homes. While the rest of the world takes the lead, notably China and Europe, the United States is also seeing a remarkable shift. In March, for the first time, wind and solar power accounted for more than 10 percent of the power generated in the US, reported the US Energy Information Administration. President Trump has underlined fossil fuels - especially coal - as the path to economic growth. In a recent speech in Iowa, he dismissed wind power as an unreliable energy source. But that message did not play well with many in Iowa, where wind turbines dot the fields and provide 36 percent of the state's electricity generation - and where tech giants like Microsoft are being attracted by the availability of clean energy to power their data centers. The question \"what happens when the wind doesn't blow or the sun doesn't shine?\" has provided a quick put-down for skeptics. But a boost in the storage capacity of batteries is making their ability to keep power flowing around the clock more likely. The advance is driven in part by vehicle manufacturers, who are placing big bets on battery-powered electric vehicles. Although electric cars are still a rarity on roads now, this massive investment could change the picture rapidly in coming years. While there's a long way to go, the trend lines for renewables are spiking. The pace of change in energy sources appears to be speeding up - perhaps just in time to have a meaningful effect in slowing climate change. What Washington does - or doesn't do - to promote alternative energy may mean less and less at a time of a global shift in thought.",
      stem: "According to Paragraph 3, the use of renewable energy in America __",
      options: ["is progressing notably","is as extensive as in Europe","faces many challenges","has proved to be impractical"], answer: 0,
      analysis: "精准定位：第三段③句指出：在其他国家（尤其中国、欧洲〉领先之际，美国也迎来显著改变；④句 进而解释：3 月美国风能、太阳能发电占比首次超过 1 0% 。由此可见，美国可再生能源的应用也正在取 得显著进步，［A］正确。 命题解密：正确项是对第三段③④句中",
      method: "细节事实题" },
    { id: 'en2018_q31', year: 2018, subject: "英语（二）", section: "细节事实题", number: 31,
      passage: "The power and ambition of the giants of the digital economy is astonishing - Amazon has just announced the purchase of the upmarket grocery chain Whole Foods for $ 13.5bn, but two years ago Facebook paid even more than that to acquire the WhatsApp messaging service, which doesn't have any physical product at all. What WhatsApp offered Facebook was an intricate and finely detailed web of its users' friendships and social lives. Facebook promised the European commission then that it would not link phone numbers to Facebook identities, but it broke the promise almost as soon as the deal went through. Even without knowing what was in the messages, the knowledge of who sent them and to whom was enormously revealing and still could be. What political journalist, what party whip, would not want to know the makeup of the WhatsApp groups in which Theresa May's enemies are currently plotting? It may be that the value of Whole Foods to Amazon is not so much the 460 shops it owns, but the records of which customers have purchased what. Competition law appears to be the only way to address these imbalances of power. But it is clumsy. For one thing, it is very slow compared to the pace of change within the digital economy. By the time a problem has been addressed and remedied it may have vanished in the marketplace, to be replaced by new abuses of power. But there is a deeper conceptual problem, too. Competition law as presently interpreted deals with financial disadvantage to consumers and this is not obvious when the users of these services don't pay for them. The users of their services are not their customers. That would be the people who buy advertising from them - and Facebook and Google, the two virtual giants, dominate digital advertising to the disadvantage of all other media and entertainment companies. The product they're selling is data, and we, the users, convert our lives to data for the benefit of the digital giants. Just as some ants farm the bugs called aphids for the honeydew they produce when they feed, so Google farms us for the data that our digital lives yield. Ants keep predatory insects away from where their aphids feed; Gmail keeps the spammers out of our inboxes. It doesn't feel like a human or democratic relationship, even if both sides benefit. *°* ( ..::.. ) -ii(.M • 7 • ( 14 Yi )",
      stem: "According to Paragraph 1, Facebook acquired WhatsApp for its __",
      options: ["digital products","user information","physical assets","quality service"], answer: 1,
      analysis: "精准定位：首段①句破折号后指出Face b oo k 高价收购没有任何实体产品的WhatsApp ，②句暗示 原因：WhatsApp 能为其提供一张精细的用户朋友关系和社交生活网，也即“用户信息”，［BJ 正确。",
      method: "细节事实题" },
    { id: 'en2018_q32', year: 2018, subject: "英语（二）", section: "细节事实题", number: 32,
      passage: "The power and ambition of the giants of the digital economy is astonishing - Amazon has just announced the purchase of the upmarket grocery chain Whole Foods for $ 13.5bn, but two years ago Facebook paid even more than that to acquire the WhatsApp messaging service, which doesn't have any physical product at all. What WhatsApp offered Facebook was an intricate and finely detailed web of its users' friendships and social lives. Facebook promised the European commission then that it would not link phone numbers to Facebook identities, but it broke the promise almost as soon as the deal went through. Even without knowing what was in the messages, the knowledge of who sent them and to whom was enormously revealing and still could be. What political journalist, what party whip, would not want to know the makeup of the WhatsApp groups in which Theresa May's enemies are currently plotting? It may be that the value of Whole Foods to Amazon is not so much the 460 shops it owns, but the records of which customers have purchased what. Competition law appears to be the only way to address these imbalances of power. But it is clumsy. For one thing, it is very slow compared to the pace of change within the digital economy. By the time a problem has been addressed and remedied it may have vanished in the marketplace, to be replaced by new abuses of power. But there is a deeper conceptual problem, too. Competition law as presently interpreted deals with financial disadvantage to consumers and this is not obvious when the users of these services don't pay for them. The users of their services are not their customers. That would be the people who buy advertising from them - and Facebook and Google, the two virtual giants, dominate digital advertising to the disadvantage of all other media and entertainment companies. The product they're selling is data, and we, the users, convert our lives to data for the benefit of the digital giants. Just as some ants farm the bugs called aphids for the honeydew they produce when they feed, so Google farms us for the data that our digital lives yield. Ants keep predatory insects away from where their aphids feed; Gmail keeps the spammers out of our inboxes. It doesn't feel like a human or democratic relationship, even if both sides benefit. *°* ( ..::.. ) -ii(.M • 7 • ( 14 Yi )",
      stem: "Linking phone numbers to Facebook identities may __",
      options: ["worsen political disputes","mess up customer records","pose a risk to Facebook users","mislead the European commission"], answer: 2,
      analysis: "精准定位：第二段②③句指出Facebook 背弃承诺，将电话号码与Facebook ID 挂钩。其危害是：即 使不了解信息的具体内容，但消息接收者与发送者的信息也会极大程度上泄露内情（enormously r evea l ing ），如此一来用户自然会面临隐私威胁，［CJ 正确。 命题解密：题干L i nking. .. to .. .与［CJ 中的pose a risk to 分别对应文中the knowledge of who sent them and to w hom 以及 e normous l y revealing 0 [A］源于③句“政治相关者们无不想知道首相的政敌正在｜哪个Wh atsA pp 群里活跃”，但此处实为 例证，借助最敏感的政治问题来强调关联后泄密程度之甚，选项属于过度推断。［BJ 利用 r evea l ing 、 records 等词干扰，将“泄露用户信息”偷换为“搞乱用户信息” 。［D J 源于首句“ Fac e book 事先向欧委会 许下承诺，达成目的后又毁约”，但误导欧委会的，是Face book 的承诺内容（不关联），而非题干所述的毁 约之举（关联）。 技巧总结：事实题针对的虽然是文中细节，但也与主旨难脱干系，因此除精准定位、逐一比对选项 之外，还可以借助全文或段落主旨来辅助解题。通读第二段发现作者论述的中心实际在“ Face book 举 措对用户（users ）的影响”（②③句的",
      method: "细节事实题" },
    { id: 'en2019_q21', year: 2019, subject: "英语（二）", section: "细节事实题", number: 21,
      passage: "Unlike so-called basic emotions such as sadness, fear, and anger, guilt emerges a little later, in conjunction with a child's growing grasp of social and moral norms. Children aren't born knowing how to say \"I'm sorry''; rather, they learn over time that such statements appease parents and friends - and their own consciences. This is why researchers generally regard so-called moral guilt, in the right amount, to be a good thing. In the popular imagination, of course, guilt still gets a bad rap. It is deeply uncomfortable - it's the emotional equivalent of wearing a jacket weighted with stones. Yet this understanding is outdated. \"There has been a kind of revival or a rethinking about what guilt is and what role guilt can serve,\" says Amrisha Vaish, a psychology researcher at the University of Virginia, adding that this revival is part of a larger recognition that emotions aren't binary - feelings that may be advantageous in one context may be harmful in another. Jealousy and anger, for example, may have evolved to alert us to important inequalities. Too much happiness can be destructive. And guilt, by prompting us to think more deeply about our goodness, can encourage humans to make up for errors and fix relationships. Guilt, in other words, can help hold a cooperative species together. It is a kind of social glue. Viewed in this light, guilt is an opportunity. Work by Tina Malti, a psychology professor at the University of Toronto, suggests that guilt may compensate for an emotional deficiency. In a number of studies, Malti and others have shown that guilt and sympathy may represent different pathways to cooperation and sharing. Some kids who are low in sympathy may make up for that shortfall by experiencing more guilt, which can rein in their nastier impulses. And vice versa: High sympathy can substitute for low guilt. In a 2014 study, for example, Malti looked at 244 children. Using caregiver . assessments and the children's self-observations, she rated each child's overall sympathy level and his or her tendency to feel negative emotions after moral transgressions. Then the kids were handed chocolate coins, and given a chance to share them with an anonymous child. For the low-sympathy kids, how much they shared appeared to turn on how inclined they were to feel guilty. The guilt-prone ones shared more, even though they hadn't magically become more sympathetic to the other child's deprivation. \"That's good news, \" Malti says. \"We can be prosocial because we caused harm and we feel regret.\" *-i½ ( -=- ) -iáM .3. ( ¦ 14 1f )",
      stem: "Researchers think that guilt can be a good thing because it may help___",
      options: ["regulate a child's basic emotions","improve a child's intellectual ability","foster a child's moral development","intensify a child's positive feelings"], answer: 2,
      analysis: "精准定位：由题干信息 guilt can be a god thing because..定位至首段③句 This is why..moral guilt...to be a good thing，且可明确 This 指代内容即为题目所问。①②句指出，内疚感并非天生，而是 与对社会道德规范的领会相伴相生;孩子并非生来便知道说\"对不起\";而是随时间推移才明白这种表 达可以安抚他人及自己的道德心。概括两句主要内容∶内疚感与道德心相辅相成，【C】正确。 命题解密：正确项【C】是对首段\"因（①②句）——果（③句）关系\"的正确把握，其中 foster a child's",
      method: "细节事实题" },
    { id: 'en2019_q22', year: 2019, subject: "英语（二）", section: "细节事实题", number: 22,
      passage: "Unlike so-called basic emotions such as sadness, fear, and anger, guilt emerges a little later, in conjunction with a child's growing grasp of social and moral norms. Children aren't born knowing how to say \"I'm sorry''; rather, they learn over time that such statements appease parents and friends - and their own consciences. This is why researchers generally regard so-called moral guilt, in the right amount, to be a good thing. In the popular imagination, of course, guilt still gets a bad rap. It is deeply uncomfortable - it's the emotional equivalent of wearing a jacket weighted with stones. Yet this understanding is outdated. \"There has been a kind of revival or a rethinking about what guilt is and what role guilt can serve,\" says Amrisha Vaish, a psychology researcher at the University of Virginia, adding that this revival is part of a larger recognition that emotions aren't binary - feelings that may be advantageous in one context may be harmful in another. Jealousy and anger, for example, may have evolved to alert us to important inequalities. Too much happiness can be destructive. And guilt, by prompting us to think more deeply about our goodness, can encourage humans to make up for errors and fix relationships. Guilt, in other words, can help hold a cooperative species together. It is a kind of social glue. Viewed in this light, guilt is an opportunity. Work by Tina Malti, a psychology professor at the University of Toronto, suggests that guilt may compensate for an emotional deficiency. In a number of studies, Malti and others have shown that guilt and sympathy may represent different pathways to cooperation and sharing. Some kids who are low in sympathy may make up for that shortfall by experiencing more guilt, which can rein in their nastier impulses. And vice versa: High sympathy can substitute for low guilt. In a 2014 study, for example, Malti looked at 244 children. Using caregiver . assessments and the children's self-observations, she rated each child's overall sympathy level and his or her tendency to feel negative emotions after moral transgressions. Then the kids were handed chocolate coins, and given a chance to share them with an anonymous child. For the low-sympathy kids, how much they shared appeared to turn on how inclined they were to feel guilty. The guilt-prone ones shared more, even though they hadn't magically become more sympathetic to the other child's deprivation. \"That's good news, \" Malti says. \"We can be prosocial because we caused harm and we feel regret.\" *-i½ ( -=- ) -iáM .3. ( ¦ 14 1f )",
      stem: "According to Paragraph 2, many people still consider guilt to be___",
      options: ["deceptive","burdensome","addictive","inexcusable"], answer: 1,
      analysis: "精准定位：根据题干中 many people still consider 定位至第二段前两句∶在常人眼中，内疚感是件 坏事（a bad rap）。它令人深感不安（deeply uncomfortable）——它是让人身负重甲的情感（the emotional equivalent of wearing a jacket weighted with stones）。即∶内疚感是沉重的情感负担，【B】正确。",
      method: "细节事实题" },
    { id: 'en2019_q26', year: 2019, subject: "英语（二）", section: "推断题", number: 26,
      passage: "Forests give us shade, quiet and one of the harder challenges in the fight against climate change. Even as we humans count on forests to soak up a good share of the carbon dioxide we produce, we are threatening their ability to do so. The climate change we are hastening could one day leave us with forests that emit more carbon than they absorb. Thankfully, there is a way out of this trap - but it involves striking a subtle balance. Helping forests flourish as valuable \"carbon sinks\" long into the future may require reducing their capacity to absorb carbon now. California is leading the way, as it does on so many climate efforts, in figuring out the details. The state's proposed Forest Carbon Plan aims to double efforts to thin out young trees and clear brush in parts of the forest. This temporarily lowers carbon-carrying capacity. But the remaining trees draw a greater share of the available moisture, so they grow and thrive, restoring the forest's capacity to pull carbon from the air. Healthy trees are also better able to fend off insects. The landscape is rendered less easily burnable. Even in the event of a fire, fewer trees are consumed. The need for such planning is increasingly urgent. Already, since 2010, drought and insects have killed over 100 million trees in California, most of them in 2016 alone, and wildfires have burned hundreds of thousands of acres. California plans to treat 35, 000 acres of forest a year by 2020, and 60,000 by 2030 - financed from the proceeds of the state's emissions-permit auctions. That's only a small share of the total acreage that could benefit, about half a million acres in all, so it will be vital to prioritize areas at greatest risk of fire or drought. The strategy also aims to ensure that carbon in woody material removed from the forests is locked away in the form of solid lumber or burned as biofuel in vehicles that would otherwise run on fossil fuels. New research on transportation biofuels is .. already under way. State governments are well accustomed to managing forests, but traditionally they've focused on wildlife, watersheds and opportunities for recreation. Only recently have they come to see the vital part forests will have to play in storing carbon. California's plan, which is expected to be finalized by the governor next year, should serve as a model. *-i½ ( --=- ) -iáM .5. ( ¦ 14 1f )",
      stem: "By saying \"one of the harder challenges,\" the author implies that ___",
      options: ["global climate change may get out of control","people may misunderstand global warming","extreme weather conditions may arise","forests may become a potential threat"], answer: 3,
      analysis: "精准定位：首段①句指出，森林为应对气候变化的斗争带来一项更严峻的挑战。②③句具体阐释 挑战内涵∶人类活动威胁/削弱森林的吸碳能力，气候变化可能终会导致森林的碳排放量超过吸收量。 可见，作者言及\"一项更大的挑战\"意在表明森林对于对抗气候变化问题的潜在威胁∶从\"碳吸收者\"转 变为\"碳排放源\"（进而进一步加剧气候变化），【D】正确。 命题解密：正确项【D】是对首段③句的正确解读，其中 threat（威胁）是对 emit more carbon than they absorb（碳排放量超过吸收量）的合理推断与归纳。 【A】将挑战的影响对象\"（这一挑战会加剧）气候变化\"偷换为挑战本身，且将\"气候变化加剧\"夸大 为\"气候变化失控\"。【B】由②句\"人们依靠森林吸收二氧化碳，却不断破坏森林的吸碳能力\"曲解而来， 但文意重在说明人类对森林的吸碳能力未加以保护，而非对全球变暖存在误解。【C】由 climate change、 carbon dioxide 等气候、污染相关词汇臆测得出，文中并未涉及\"极端天气\"相关信息。 技巧总结：开篇写作目的题往往与主旨直接相关，考查对象可能是某个例子、谚语、现象、有内涵 的名词或短语等，通常都起到\"引出话题\"的作用，故解题需微观结合宏观。作者开篇以森林的\"好 （shade、quiet）\"反衬其\"引发的挑战（harder challenges）\"，暗示作者很可能要引出森林的\"不好\"，解题先 就近解读下文（②③句）∶人类在威胁森林吸碳能力;森林早晚会变得\"吸\"不抵\"排\";初步判定【D】\"森林 （反成）威胁\"正确，随后纵览文章发现作者聚焦\"重新规划森林、修复森林的吸碳能力\"，【A】、【B】、【D】三 项均脱离主题关键词\"森林\"，核心信息\"失控\"、\"公众误区\"、\"极端天气\"很符合常识，却均未在文中提 及，更未重点论述，最终确定【D】正确。",
      method: "推断题" },
    { id: 'en2019_q27', year: 2019, subject: "英语（二）", section: "细节事实题", number: 27,
      passage: "Forests give us shade, quiet and one of the harder challenges in the fight against climate change. Even as we humans count on forests to soak up a good share of the carbon dioxide we produce, we are threatening their ability to do so. The climate change we are hastening could one day leave us with forests that emit more carbon than they absorb. Thankfully, there is a way out of this trap - but it involves striking a subtle balance. Helping forests flourish as valuable \"carbon sinks\" long into the future may require reducing their capacity to absorb carbon now. California is leading the way, as it does on so many climate efforts, in figuring out the details. The state's proposed Forest Carbon Plan aims to double efforts to thin out young trees and clear brush in parts of the forest. This temporarily lowers carbon-carrying capacity. But the remaining trees draw a greater share of the available moisture, so they grow and thrive, restoring the forest's capacity to pull carbon from the air. Healthy trees are also better able to fend off insects. The landscape is rendered less easily burnable. Even in the event of a fire, fewer trees are consumed. The need for such planning is increasingly urgent. Already, since 2010, drought and insects have killed over 100 million trees in California, most of them in 2016 alone, and wildfires have burned hundreds of thousands of acres. California plans to treat 35, 000 acres of forest a year by 2020, and 60,000 by 2030 - financed from the proceeds of the state's emissions-permit auctions. That's only a small share of the total acreage that could benefit, about half a million acres in all, so it will be vital to prioritize areas at greatest risk of fire or drought. The strategy also aims to ensure that carbon in woody material removed from the forests is locked away in the form of solid lumber or burned as biofuel in vehicles that would otherwise run on fossil fuels. New research on transportation biofuels is .. already under way. State governments are well accustomed to managing forests, but traditionally they've focused on wildlife, watersheds and opportunities for recreation. Only recently have they come to see the vital part forests will have to play in storing carbon. California's plan, which is expected to be finalized by the governor next year, should serve as a model. *-i½ ( --=- ) -iáM .5. ( ¦ 14 1f )",
      stem: "To maintain forests as valuable \"carbon sinks,\" we may need to ___",
      options: ["preserve the diversity of species in them","accelerate the growth of young trees","strike a balance among different plants","lower their present carbon-absorbing capacity"], answer: 3,
      analysis: "精准定位：根据题干关键词 carbon sinks 定位至第二段。该段②句指出，要使森林在未来发 展成为有价值的\"碳汇\"，需要降低它们现有的吸碳能力，【D】正确。 命题解密：正确项【D】是对第二段 ②句 Helping forestsflourish as valuable\"carbon",
      method: "细节事实题" },
    { id: 'en2019_q31', year: 2019, subject: "英语（二）", section: "细节事实题", number: 31,
      passage: "American farmers have been complaining of labor shortages for several years. The complaints are unlikely to stop without an overhaul of immigration rules for farm workers. Congress has obstructed efforts to create a more straightforward visa for agricultural workers that would let foreign workers stay longer in the U.S. and change jobs within the industry. If this doesn't change, American businesses, communities, and consumers will be the losers. Perhaps half of U.S. farm laborers are undocumented immigrants. As fewer such workers enter the country, the characteristics of the agricultural workforce are changing. Today's farm laborers, while still predominantly born in Mexico, are more likely to be settled rather than migrating and more likely to be married than single. They're also aging. At the start of this century, about one-third of crop workers were over the age of 35. Now more than half are. And picking crops is hard on older bodies. One oft-debated cure for this labor shortage remains as implausible as it's been all along: Native U.S. workers won't be returning to the farm. Mechanization isn't the answer, either - not yet, at least. Production of corn, cotton, rice, soybeans, and wheat has been largely mechanized, but many high-value, labor-intensive crops, such as strawberries, need labor. Even dairy farms, where robots do a small share of milking, have a long way to go before they're automated. As a result, farms have grown increasingly reliant on temporary guest workers using the H-2A visa to fill the gaps in the workforce. Starting around 2012, requests for the visas rose sharply; from 2011 to 2016 the number of visas issued more than doubled. The H-2A visa has no numerical cap, unlike the H-2B visa for nonagricultural work, which is limited to 66,000 a year. Even so, employers complain they aren't given all the workers they need. The process is cumbersome, expensive, and unreliable. One survey found that bureaucratic delays led the average H-2A worker to arrive on the job 22 days late. The shortage is compounded by federal immigration raids, which remove some workers and drive others underground. In a 2012 survey, 71 percent of tree-fruit growers and almost 80 percent of raisin and berry growers said they were short of labor. Some western farmers have responded by moving operations to Mexico. From 1998 to 2000, 14.5 percent of the fruit Americans consumed was imported. Little more than a decade later, the share of imports was 25.8 percent. In effect, the U.S. can import food or it can import the workers who pick it. *-i½ ( -=- ) -iáM .7. ( ¦ 14 1f )",
      stem: "What problem should be addressed according to the first two paragraphs?",
      options: ["Discrimination against foreign workers in the U.S","Biased laws in favor of some American businesses","Flaws in U.S. immigration rules for farm workers","Decline of job opportunities in U.S. agriculture"], answer: 2,
      analysis: "精准定位：由首段\"如果没有针对农工移民政策的彻底改革，农户对劳工短缺问题的抱怨将会永 无休止\"可知问题根源在于\"农工移民政策\";再由第二段\"国会阻挠创设更便捷签证的努力，而这一现 状若不改变将后果严重\"可知移民政策问题所在\"签证办理繁琐困难\"，由此因果链条即可推知，当前应 当解决的严峻问题是美国农工移民政策问题，【C】正确。",
      method: "细节事实题" },
    { id: 'en2019_q32', year: 2019, subject: "英语（二）", section: "细节事实题", number: 32,
      passage: "American farmers have been complaining of labor shortages for several years. The complaints are unlikely to stop without an overhaul of immigration rules for farm workers. Congress has obstructed efforts to create a more straightforward visa for agricultural workers that would let foreign workers stay longer in the U.S. and change jobs within the industry. If this doesn't change, American businesses, communities, and consumers will be the losers. Perhaps half of U.S. farm laborers are undocumented immigrants. As fewer such workers enter the country, the characteristics of the agricultural workforce are changing. Today's farm laborers, while still predominantly born in Mexico, are more likely to be settled rather than migrating and more likely to be married than single. They're also aging. At the start of this century, about one-third of crop workers were over the age of 35. Now more than half are. And picking crops is hard on older bodies. One oft-debated cure for this labor shortage remains as implausible as it's been all along: Native U.S. workers won't be returning to the farm. Mechanization isn't the answer, either - not yet, at least. Production of corn, cotton, rice, soybeans, and wheat has been largely mechanized, but many high-value, labor-intensive crops, such as strawberries, need labor. Even dairy farms, where robots do a small share of milking, have a long way to go before they're automated. As a result, farms have grown increasingly reliant on temporary guest workers using the H-2A visa to fill the gaps in the workforce. Starting around 2012, requests for the visas rose sharply; from 2011 to 2016 the number of visas issued more than doubled. The H-2A visa has no numerical cap, unlike the H-2B visa for nonagricultural work, which is limited to 66,000 a year. Even so, employers complain they aren't given all the workers they need. The process is cumbersome, expensive, and unreliable. One survey found that bureaucratic delays led the average H-2A worker to arrive on the job 22 days late. The shortage is compounded by federal immigration raids, which remove some workers and drive others underground. In a 2012 survey, 71 percent of tree-fruit growers and almost 80 percent of raisin and berry growers said they were short of labor. Some western farmers have responded by moving operations to Mexico. From 1998 to 2000, 14.5 percent of the fruit Americans consumed was imported. Little more than a decade later, the share of imports was 25.8 percent. In effect, the U.S. can import food or it can import the workers who pick it. *-i½ ( -=- ) -iáM .7. ( ¦ 14 1f )",
      stem: "One trouble with U.S. agricultural workforce is ___",
      options: ["the rising number of illegal immigrants","the high mobility of crop workers","the lack of experienced laborers","the aging of immigrant farm workers"], answer: 3,
      analysis: "精准定位：由题干关键词 U.S.agricultural workforce 定位至第三段。该段④⑤⑥⑦句指出∶美 国农业劳动力正在老龄化，而庄稼收割对于年纪大的劳工而言很困难。由此可初步判断，美国农业劳 动力存在的一个问题是\"老龄化\"。再根据③句\"当前农工仍主要出生于墨西哥\"以及⑧句\"本土工人不 可能回归农业\"可推断\"当前美国农业劳动力以外籍工人占主导\"，也即\"老龄化问题\"主要指的是\"外籍 劳工的老龄化问题\"，从而敲定【D】。 命题解密：正确项是对第三段④句 They're also aging.、⑦句 And picking crops is hard on older bodies. 所反映出的\"老龄化对农业生产不利\"的正确解读。 【A】与②句\"来美国的这种工人（②句中 such workers 指代首句 undocumented immigrants，与选项 中的 illegal immigrants同义）越来越少\"相悖。【B】与③句\"今天的农业劳动者更有可能定居而非移居， 更可能已婚而非单身\"所体现的\"高稳定性\"相悖。【C】中\"有经验的工人\"在文中无迹可寻。 技巧总结：思路 1∶本题同上题，由设问关键词 trouble 锁定本题解答关键在\"找出定位段中'困难/ 问题表达'\"，即，根据段中负面表达 aging、hard on older bodies 可快速锁定【D】。思路2∶各选项较短，可 利用各选项核心关键词与文中核心关键词的比对快速解题，如【D】中 aging 很明显复现于段中，可初步",
      method: "细节事实题" },
    { id: 'en2020_q21', year: 2020, subject: "英语（二）", section: "细节事实题", number: 21,
      passage: "Rats and other animals need to be highly attuned to social signals from others so they can identify friends to cooperate with and enemies to avoid. To find out if this extends to non-living beings, Laleh Quinn at the University of California, San Diego, and her colleagues tested whether rats can detect social signals from robotic rats. They housed eight adult rats with two types of robotic rat - one social and one asocial - for four days. The robot rats were quite minimalist, resembling a chunkier version of a computer mouse with wheels to move around and colourful markings. During the experiment, the social robot rat followed the living rats around, played with the same toys, and opened cage doors to let trapped rats escape. Meanwhile, the asocial robot simply moved forwards and backwards and side to side. Next, the researchers trapped the robots in cages and gave the rats the opportunity to release them by pressing a lever. Across 18 trials each, the living rats were 52 per cent more likely on average to set the social robot free than the asocial one. This suggests that the rats perceived the social robot as a genuine social being. They may have bonded more with the social robot because it displayed behaviors like communal exploring and playing. This could lead to the rats better remembering having freed it earlier, and wanting the robot to return the favour when they get trapped, says Quinn. \"Rats have been shown to engage in multiple forms of reciprocal help and cooperation, including what is referred to as direct reciprocity - where a rat will help another rat that has previously helped them,\" says Quinn. The readiness of the rats to befriend the social robot was surprising given its minimal design. The robot was the same size as a regular rat but resembled a simple plastic box on wheels. \"We'd assumed we'd have to give it a moving head and tail, facial features, and put a scent on it to make it smell like a real rat, but that wasn't necessary,\" says Janet Wiles at the University of Queensland in Australia, who helped with the research. The finding shows how sensitive rats are to social cues, even when they come from basic robots. Similarly, children tend to treat robots as if they are fellow beings, even when they display only simple social signals. \"We humans seem to be fascinated by robots, and it turns out other animals are too,\" says Wiles.",
      stem: "Quinn and her colleagues conducted a test to see if rats can ___",
      options: ["pick up social signals from non-living rats","distinguish a friendly rat from a hostile one","attain sociable traits through special training","send out warning messages to their fellows"], answer: 0,
      analysis: "精准定位：首段末句介绍奎因等的研究目标（tested whether）：测试老鼠是否能察觉机器鼠发出的 社交信号，［A］正确。 命题解密：“题干+ ［A］”同义改写首段末句,if. . . pick up. . . from non-living rats 替换 whether...",
      method: "细节事实题" },
    { id: 'en2020_q22', year: 2020, subject: "英语（二）", section: "细节事实题", number: 22,
      passage: "Rats and other animals need to be highly attuned to social signals from others so they can identify friends to cooperate with and enemies to avoid. To find out if this extends to non-living beings, Laleh Quinn at the University of California, San Diego, and her colleagues tested whether rats can detect social signals from robotic rats. They housed eight adult rats with two types of robotic rat - one social and one asocial - for four days. The robot rats were quite minimalist, resembling a chunkier version of a computer mouse with wheels to move around and colourful markings. During the experiment, the social robot rat followed the living rats around, played with the same toys, and opened cage doors to let trapped rats escape. Meanwhile, the asocial robot simply moved forwards and backwards and side to side. Next, the researchers trapped the robots in cages and gave the rats the opportunity to release them by pressing a lever. Across 18 trials each, the living rats were 52 per cent more likely on average to set the social robot free than the asocial one. This suggests that the rats perceived the social robot as a genuine social being. They may have bonded more with the social robot because it displayed behaviors like communal exploring and playing. This could lead to the rats better remembering having freed it earlier, and wanting the robot to return the favour when they get trapped, says Quinn. \"Rats have been shown to engage in multiple forms of reciprocal help and cooperation, including what is referred to as direct reciprocity - where a rat will help another rat that has previously helped them,\" says Quinn. The readiness of the rats to befriend the social robot was surprising given its minimal design. The robot was the same size as a regular rat but resembled a simple plastic box on wheels. \"We'd assumed we'd have to give it a moving head and tail, facial features, and put a scent on it to make it smell like a real rat, but that wasn't necessary,\" says Janet Wiles at the University of Queensland in Australia, who helped with the research. The finding shows how sensitive rats are to social cues, even when they come from basic robots. Similarly, children tend to treat robots as if they are fellow beings, even when they display only simple social signals. \"We humans seem to be fascinated by robots, and it turns out other animals are too,\" says Wiles.",
      stem: "What did the asocial robot do during the experiment?",
      options: ["It followed the social robot","It played with some toys","It set the trapped rats free","It moved around alone"], answer: 3,
      analysis: "精准定位：由the asocial robots during the experiment定位至第三段末句。该句介绍试验过程中非 社交机器鼠的表现：只是前后、左右移动。［D ］正确。 What did the asocial robot do during the experiment? 2 2 . 在试验过程中，非社交机器鼠做了什么？ E B : 它玩了一些玩具。 E C ］它释放了被困的老鼠。 C D : 它独自四处移动。 命题解密：正确项［D ］同义改写第三段末句，alone点明了句中simply一词暗含的对比之意：与社 交机器鼠相反，非社交机器鼠不与老鼠们同游同玩儿，而是独自前后左右移动。 目所问“非社交机器鼠（the asocial robot）行为\"。［A ］更是将“社交机器鼠跟随生物鼠走动”窜改为原文 并未出现的信息“非社交机器鼠跟随社交机器鼠走动”。 技巧总结：本题考查试验过程中某一对象（非社交机器鼠）的表现，要求考生辨别不同对象的行 为，避免张冠李戴。具体来说，可借助 During the experiment, the social robot rat. . . Meanwhile, the asocial robot sim ply.. . 以及关键词对social vs asocial明确“社交鼠”和“非社交鼠”的行为截然不同，锁 定②句信息，并警惕①句陷阱。",
      method: "细节事实题" },
    { id: 'en2020_q26', year: 2020, subject: "英语（二）", section: "细节事实题", number: 26,
      passage: "It is true that CEO pay has gone up - top ones may make 300 times the pay of typical workers on average, and since the mid-1970s, CEO pay for large publicly traded American corporations has, by varying estimates, gone up by about 500%. The typical CEO of a top American corporation now makes about $18.9 million a year. The best model for understanding the growth of CEO pay is that of limited CEO talent in a world where business opportunities for the top firms are growing rapidly. The efforts of America's highest-earning 1% have been one of the more dynamic elements of the global economy. It's not popular to say, but one reason their pay has gone up so much is that CEOs really have upped their game relative to many other workers in the U.S. economy. Today's CEO, at least for major American firms, must have many mere skills than simply being able to \"run the company.\" CEOs must have a good sense of financial markets and maybe even how the company should trade in them .They also need better public relations skills than their predecessors, as the costs of even a minor slipup can be significant. Then there's the fact that large American companies are much more globalized than ever before, with supply chains spread across a larger number of countries. To lead in that system requires knowledge that is fairly mind-boggling. Plus, virtually all major American companies are becoming tech companies, often with their own research and development. And beyond this, major CEOs still have to do all the day-to-day work they have always done. The common idea that high CEO pay is mainly about ripping people off doesn't explain history very well. By most measures, corporate governance has become a lot tighter and more rigorous since the 1970s. Yet it is principally during this period of stronger governance that CEO pay has been high and rising. That suggests it is in the broader corporate interest to recruit top candidates for increasingly tough jobs. Furthermore, the highest CEO salaries are paid to outside candidates, not to the cozy insider picks, another sign that high CEO pay is not some kind of depredation at the expense of the rest of the company. And the stock market reacts positively when companies tie CEO pay to, say, stock prices, a sign that those practices build up corporate value not just for the CEO.",
      stem: "Which of the following has contributed to CEO pay rise?",
      options: ["The growth in the number of corporations","The general pay rise with a better economy","Increased business opportunities for top firms","Close cooperation among leading economies"], answer: 2,
      analysis: "精准定位：［第二段解释C E O 薪酬上涨的原因（①句The best model及③句one reason. ..）：全球 顶级公司的商业机会在迅速增长，而C E O 人才紧缺，可推知商业机会的增加扩大了顶级公司对C E O 的 需求，由此C E O 薪酬上涨。故［C ］正确。 命题解密：题干+正确项［C ］是对第二段①句的合理推断，其中Increased对应原文are growing rapidlyo 如今的C E O ,至少对于美国的大公 司来说，必须拥有更多技能，而不仅仅是 会“经营公司”而已」C E O 必须对金融市 场有良好的判断力，甚至可能要熟知公司 应该如何在这些市场中从事交易。相比 前任们，他们还需要更厉害的公关能力， 因为即使是一个小小的失误，也可能代价 惨重。而且，美国大公司的全球化程度空 前，供应链遍布更多的国家。要在这样的 体系中发挥领导作用，必须有相当惊人的 知识才行。此外，几乎所有的美国大公司 都在向科技公司转变，这些公司通常都要 自主研发。除此之外，大C E O 仍然要做 他们一直在做的所有日常工作。 [ A [ 将①句中“迅速增长”的主体“顶级公司的商业机会”偷换为“公司数量”。 由①句\"商业 机会增多”及后几句global economy.U. S. economy等词捏造出原文并未提及的“经济好转（导致工资普 遍上涨）”“经济体之间密切合作 技巧总结：结合题文同序原则可把解题范围锁定集中论述CEO pay rise的前两段，解题关键是在 两段中找寻因果表达。第二段③句显性因果词one reason将原因指向“ C E O 的个人表现”，但没有选项 可匹配；再进一步分析发现①②句出现了隐性因果表达The best model for understanding. . . （model指 “分析阐明事物的理论模型\"）,dynamic elements（导致某情况或变化的动力），两者分别指向“顶级企业 商机暴增，C E O 稀缺（故涨薪）”“ C E O 人少，却是推动全球经济的主力之一（故涨薪实至名归）”，前者与 [。契合,后者与[B ]似有交集，但偷换因果：文中经济情况为果，C E O 努力付出为因（从而说明其价值）， 选项则将经济情况作为因，并捏造结果“社会总体薪酬上涨”，且与段末“ C E O 出类拔萃，好过其他工作 者”以及第四段首句“人们认为C E O 工资上涨是对普通员工的录峭V 矛盾，故排除。",
      method: "细节事实题" },
    { id: 'en2020_q27', year: 2020, subject: "英语（二）", section: "细节事实题", number: 27,
      passage: "It is true that CEO pay has gone up - top ones may make 300 times the pay of typical workers on average, and since the mid-1970s, CEO pay for large publicly traded American corporations has, by varying estimates, gone up by about 500%. The typical CEO of a top American corporation now makes about $18.9 million a year. The best model for understanding the growth of CEO pay is that of limited CEO talent in a world where business opportunities for the top firms are growing rapidly. The efforts of America's highest-earning 1% have been one of the more dynamic elements of the global economy. It's not popular to say, but one reason their pay has gone up so much is that CEOs really have upped their game relative to many other workers in the U.S. economy. Today's CEO, at least for major American firms, must have many mere skills than simply being able to \"run the company.\" CEOs must have a good sense of financial markets and maybe even how the company should trade in them .They also need better public relations skills than their predecessors, as the costs of even a minor slipup can be significant. Then there's the fact that large American companies are much more globalized than ever before, with supply chains spread across a larger number of countries. To lead in that system requires knowledge that is fairly mind-boggling. Plus, virtually all major American companies are becoming tech companies, often with their own research and development. And beyond this, major CEOs still have to do all the day-to-day work they have always done. The common idea that high CEO pay is mainly about ripping people off doesn't explain history very well. By most measures, corporate governance has become a lot tighter and more rigorous since the 1970s. Yet it is principally during this period of stronger governance that CEO pay has been high and rising. That suggests it is in the broader corporate interest to recruit top candidates for increasingly tough jobs. Furthermore, the highest CEO salaries are paid to outside candidates, not to the cozy insider picks, another sign that high CEO pay is not some kind of depredation at the expense of the rest of the company. And the stock market reacts positively when companies tie CEO pay to, say, stock prices, a sign that those practices build up corporate value not just for the CEO.",
      stem: "Compared with their predecessors, today's CEOs are required to____",
      options: ["foster a stronger sense of teamwork","finance more research and development","establish closer ties with tech companies","operate more globalized companies"], answer: 3,
      analysis: "精准定位：［第三段首句总领整段：C E O 必须拥有更多的技能。随后各句以C E O s must... .They also... 、T h e n . .. 、Plus. . . 、Beyond this...分述C E O 所需的技能。其中④⑤句指出“美国大公司的全球 化程度空前，胜任C E O 需要异常广博的知识”，由此可知，C E O 需要经营更加全球化的公司。［D ］正确。 required to . 2 7 . 相比前辈们，如今的C E O 被要求 _________ o E D ］经营更加全球化的公司 命题解密：［D ］ operate more globalized companies 对应⑤句 C E O 的职责之一 T o lead in that system（其中that s ystem指向④句信息”供应链遍布更多国家的全球化程度空前的大公司。 分别利用have a good sense oftech companies设置干扰，［A ］将原文“金融市场意识”曲解 为“团队意识”，［C ］将原文“大公司在向科技公司转变（暗示C E O 需具备领导科技公司的技能）”曲解为 “C E O 与科技公司建立更紧密的联系”。［B ］由文中financial（指向“金融市场”）捏造出动词finance（给 ... 提供资金），并与research and development杂糅，原文指“大公司在向科技公司转变，它们通常都要 自主研发”，并未提到大公司资助研发工作。 技巧总结：由题干关键词不难定位到第三段，借表列举的逻辑词（also、T h e n 、Plus、Beyond this）以 人们普遍认为C EO 的高薪很大程度上是 对员工的剥削，但这并不能很好地解释历史。 从大多数方面来看，公司治理自上世纪7 0 年 代以来大幅度收紧趋严。然而，CEO薪酬一直 处于高位且持续上涨的趋势恰恰主要出现于 强化治理的这段时期。这表明，招聘顶尖候选 人从事日益艰难的工作符合公司的更广泛 利益。 及相关近义表述（①句概述词 many more skills 引领后文 a good sense of… 、better... skills> requires knowledge.have to do等具体技能/知识）可推知该段呈总分结构。可将各项与②至⑦句分述的各项技能/ 职责逐一比对:原文未涉及“团队”“研发”，但出现了“科技公司”和“全球化公司”，故需理清CEO与两类公 司的逻辑关系，[D]“（CEO）经营全球化公司”近义对应⑤句\"（CEO）领导全球化公司”，故该项正确，而[C] 暗示CEO领导的公司本身并非科技公司，与⑥句“CEO领导的美国大公司正逐渐成为科技公司”相悖。",
      method: "细节事实题" },
    { id: 'en2020_q31', year: 2020, subject: "英语（二）", section: "细节事实题", number: 31,
      passage: "Madrid was hailed as a public health guiding light last November when it rolled out ambitious restrictions on the most polluting cars. Seven months and one election day later, a new conservative city council suspended enforcement of the clean air zone, a first step toward its possible termination. Mayor Jose Luis Martinez-Almeida made opposition to the zone a centrepiece of his election campaign, despite its success in improving air quality. A judge has now overruled the city's decision to stop levying fines, ordering them restored. But with legal battles ahead, the zone's future looks uncertain at best. Madrid's back and forth on clean air is a pointed reminder of the limits to the patchwork, city-by-city approach that characterises efforts on air pollution across Europe, Britain very much included. Among other weaknesses, the measures cities must employ when left to tackle dirty air on their own are politically controversial, and therefore vulnerable. That's because they inevitably put the costs of cleaning the air on to individual drivers-who must pay fees or buy better vehicles-rather than on to the car manufacturers whose cheating is the real cause of our toxic pollution. It's not hard to imagine a similar reversal happening in London. The new ultra-low emission zone (Ulez) is likely to be a big issue in next year's mayoral election. And if Sadiq khan wins and extends it to the North and South Circular roads in 2021 as he intends, it is sure to spark intense opposition from the far larger number of motorists who will then be affected. It's not that measures such as London's Ulez are useless. Far from it. Local officials are using the levers that are available to them to safeguard residents' health in the face of a serious threat. The zones do deliver some improvements to air quality, and the science tells us that means real health benefits. But mayors and councilors can only do so much about a problem that is far bigger than any one city or town. They are acting because national governments - Britain's and others across Europe -have failed to do so. Restrictions that keep highly polluting cars out of certain areas - city centres, \"school streets\", even individual roads - are a response to the absence of a larger effort to properly enforce existing regulations and require auto companies to bring their vehicles into compliance. Wales has introduced special low speed limits to minimise pollution. We're doing everything but insist that manufacturers clean up their cars.",
      stem: "Which of the following is true about Madrid's clean air zone?",
      options: ["Its effects are questionable","It has been opposed by a judge","It needs tougher enforcement","Its fate is yet to be decided"], answer: 3,
      analysis: "精准定位：首段末句明确指出：马德里“清洁空气区”的未来看起来很不明朗。也即，它的命运尚 未确定。故［D ］正确。 air zone? 3 1 . 关于马德里“清洁空气区，以下哪种说 法正确？ ：A ］它的效果值得怀疑。 L B ］它已遭到某位法官的反对。 r c : 它需要更严厉的执行。 命题解密：正确项［D ］ fate. . . yet to be decided 同义改写首段末句 future looks uncertain0 但很明显与③句despite所引出的客观事实its success in improving air quality\"'清洁空气区，在改善 空气质量方面取得良好效果”相悖；［C ］则根据②句“暂停实施”、③句客观事实“在改善空气质量 方面取得良好效果”杂糅臆造出\"清洁空气区，效果良好，市议会不应该暂停实施，理应得到更严 厉的执行”，且由④句“市政府中止实施v s 法官责令恢复”可知“马德里清洁空气区”面临的问题并 非“执行不力”，而是“能否继续实施\"。［B ］将反对“清洁空气区”的主体由③句中的“市长”偷换为 ④句中的“法官”，而④句明确指出“法官推翻市议会决定，并责令恢复收取罚金（也即，支持“清洁 空气区 技巧总结：W h i c h 型事实细节题的典型解题思路是“利用选项关键词回文对应— 比对判别对 错”。如本题，首先根据试题命制顺序按照文章由前至后原则以及题干关键词将范围限定至第一段，再根 据选项关键词（核心名词/动词）将各选项回文定位：［A ］ effects对应③句its success in improving、［B ］ a",
      method: "细节事实题" },
    { id: 'en2020_q32', year: 2020, subject: "英语（二）", section: "细节事实题", number: 32,
      passage: "Madrid was hailed as a public health guiding light last November when it rolled out ambitious restrictions on the most polluting cars. Seven months and one election day later, a new conservative city council suspended enforcement of the clean air zone, a first step toward its possible termination. Mayor Jose Luis Martinez-Almeida made opposition to the zone a centrepiece of his election campaign, despite its success in improving air quality. A judge has now overruled the city's decision to stop levying fines, ordering them restored. But with legal battles ahead, the zone's future looks uncertain at best. Madrid's back and forth on clean air is a pointed reminder of the limits to the patchwork, city-by-city approach that characterises efforts on air pollution across Europe, Britain very much included. Among other weaknesses, the measures cities must employ when left to tackle dirty air on their own are politically controversial, and therefore vulnerable. That's because they inevitably put the costs of cleaning the air on to individual drivers-who must pay fees or buy better vehicles-rather than on to the car manufacturers whose cheating is the real cause of our toxic pollution. It's not hard to imagine a similar reversal happening in London. The new ultra-low emission zone (Ulez) is likely to be a big issue in next year's mayoral election. And if Sadiq khan wins and extends it to the North and South Circular roads in 2021 as he intends, it is sure to spark intense opposition from the far larger number of motorists who will then be affected. It's not that measures such as London's Ulez are useless. Far from it. Local officials are using the levers that are available to them to safeguard residents' health in the face of a serious threat. The zones do deliver some improvements to air quality, and the science tells us that means real health benefits. But mayors and councilors can only do so much about a problem that is far bigger than any one city or town. They are acting because national governments - Britain's and others across Europe -have failed to do so. Restrictions that keep highly polluting cars out of certain areas - city centres, \"school streets\", even individual roads - are a response to the absence of a larger effort to properly enforce existing regulations and require auto companies to bring their vehicles into compliance. Wales has introduced special low speed limits to minimise pollution. We're doing everything but insist that manufacturers clean up their cars.",
      stem: "Which is considered a weakness of the city-level measures to tackle dirty air?",
      options: ["They are biased against car manufacturers","They prove impractical for city councils","They are deemed too mild by politicians","They put the burden on individual motorists"], answer: 3,
      analysis: "精准定位：［第三段①句指出市级污浊空气治理措施的一个薄弱之处：引发政治争议，易招致抨击； ②句阐释原因：市级措施将空气清洁成本加诸车主个人而非引发有毒污染的真正“凶手”汽车生产商。 可见，车主个人被迫承担了本不属于自己而应属于汽车生产商的责任，故［D］正确。 3 2 . 以下哪项被认为是市级污浊空气治理措 施的一个薄弱之处？ 命题解密：题干+ ［D］ put too much burden on individual m otorists是对第三段段落主旨的",
      method: "细节事实题" },
    { id: 'en2021_q21', year: 2021, subject: "英语（二）", section: "推断题", number: 21,
      passage: "Reskilling is something that sounds like a buzzword but is actually a requirement if we plan to have a future where a lot of would-be workers do not gget left behind. We know we are moving into a period where the jobs in demand will change rapidly, as will the requirements of the jobs that remain. Research by the World Economic Forum finds that on average 42 percent of the “core skills” within job roles will change by 2022. That is a very short timeline, so we can only imagine what the changes will be further in the future. The question of who should pay for reskilling is a thorny one. For individual companies, the temptation is always to let go of workers whose skills are no longer in demand and replace them with those whose skills are. That does not always happen. AT&T is often given as the gold standard of a company that decided to do a massive reskilling program rather than ggo with a fire-and-hire strategy， ultimately retraining 18, 000 employees. Prepandemic, other companies including Amazon and Disney had also pledged to create their own plans. When the skills mismatch is in the broader economy though, the focus usually turns to goverment to handle. Efforts in Canada and elsewhere have been arguably languid at best, and have given us a situation where we frequently hear of employers begging for workers even at times and in regions where unemployment is high. With the pandemic, unemployment is very high indeed. In February, at 3. 5 percent and 5.5 percent respectively, unemployment rates in Canada and the United States were at generational lows and worker shortages were everywhere. As of May, those rates had spiked up to 13.3 percent and 13.7 percent, and although many worker shortages had disappeared, not all had done so. In the medical field, to take an obvious example, the pandemic meant that there were still clear shortages of doctors, nurses and other medical personnel. 2— Of course, it is not like you can take an unemployed waiter and train him to be a doctor in few weeks, no matter who pays for it. But even if you cannot close that gap, maybe you can close others， and doing so would be to the benefit of all concerned. That seems to be the case in Sweden: when forced to furlough 90 percent of their cabin staff, Scandinavian Airline decided to start up a short retraining program that reskilled the laid-off workers to support hospital staff. The effort was a collective one and involved other companies as well as a Swedish university. Reskilling in this way would be challenging in a North American context. You can easily imagine a chorus of “you can't do that” because teachers or nurses or whoever have special skills, and using any support staff who has been quickly trained is bound to end in disaster. Maybe. Or maybe it is something that can work well in Sweden, with its history of cooperation between business, labour and government, but not in North America where our history is very different. Then again, maybe it is akin to wartime, when extraordinary things take place, but it is business as usual after the fact. And yet, as in war the pandemic is teaching us that many things, including rapid reskilling, can be done if there is a will to do them. In any case, Swedens' work force is now more skilled, in more things， and more flexible than it was before. Of course, reskilling programs, whether for pandemic needs or the postpandemic world, are expensive and at a time when everyone's budgets are lean， this may not be the time to implement them. Then again, extending income support programs to gget us through the next months is expensive, too, to say nothing of the cost of having a swath of long-term unemployed in the POST-COVID years. Given that, perhaps we should think hard about whether the pandemic can jump-start us to a place where reskilling becomes much more than a buzzword.",
      stem: "Research by the World Economic forum suggests",
      options: ["an increase in full-time employment","an urgent demand for new job skills","a steady growth of job opportunities","a controversy about the “core skills”"], answer: 1,
      analysis: "根据题干关键词 Research by the World Economic Forum suggests 定位到第一 段第三句，“Research by the World Economic Forum finds that on average 42 percent of the ‘core 2— skills’within job roles will change by 2022” ’，世界经济论坛（World Economic Forum）的研究发现， 到2022年，工作岗位中平均有42%的“核心技能”将发生变化。B项“对于新工作技能需求紧 迫”与文章表述一致，故选B。A 项“全职工作的增加”、C项“工作机会的增加”、D项“核心技 能的争议”在原文均未提及，故均排除。",
      method: "推断题" },
    { id: 'en2021_q22', year: 2021, subject: "英语（二）", section: "细节事实题", number: 22,
      passage: "Reskilling is something that sounds like a buzzword but is actually a requirement if we plan to have a future where a lot of would-be workers do not gget left behind. We know we are moving into a period where the jobs in demand will change rapidly, as will the requirements of the jobs that remain. Research by the World Economic Forum finds that on average 42 percent of the “core skills” within job roles will change by 2022. That is a very short timeline, so we can only imagine what the changes will be further in the future. The question of who should pay for reskilling is a thorny one. For individual companies, the temptation is always to let go of workers whose skills are no longer in demand and replace them with those whose skills are. That does not always happen. AT&T is often given as the gold standard of a company that decided to do a massive reskilling program rather than ggo with a fire-and-hire strategy， ultimately retraining 18, 000 employees. Prepandemic, other companies including Amazon and Disney had also pledged to create their own plans. When the skills mismatch is in the broader economy though, the focus usually turns to goverment to handle. Efforts in Canada and elsewhere have been arguably languid at best, and have given us a situation where we frequently hear of employers begging for workers even at times and in regions where unemployment is high. With the pandemic, unemployment is very high indeed. In February, at 3. 5 percent and 5.5 percent respectively, unemployment rates in Canada and the United States were at generational lows and worker shortages were everywhere. As of May, those rates had spiked up to 13.3 percent and 13.7 percent, and although many worker shortages had disappeared, not all had done so. In the medical field, to take an obvious example, the pandemic meant that there were still clear shortages of doctors, nurses and other medical personnel. 2— Of course, it is not like you can take an unemployed waiter and train him to be a doctor in few weeks, no matter who pays for it. But even if you cannot close that gap, maybe you can close others， and doing so would be to the benefit of all concerned. That seems to be the case in Sweden: when forced to furlough 90 percent of their cabin staff, Scandinavian Airline decided to start up a short retraining program that reskilled the laid-off workers to support hospital staff. The effort was a collective one and involved other companies as well as a Swedish university. Reskilling in this way would be challenging in a North American context. You can easily imagine a chorus of “you can't do that” because teachers or nurses or whoever have special skills, and using any support staff who has been quickly trained is bound to end in disaster. Maybe. Or maybe it is something that can work well in Sweden, with its history of cooperation between business, labour and government, but not in North America where our history is very different. Then again, maybe it is akin to wartime, when extraordinary things take place, but it is business as usual after the fact. And yet, as in war the pandemic is teaching us that many things, including rapid reskilling, can be done if there is a will to do them. In any case, Swedens' work force is now more skilled, in more things， and more flexible than it was before. Of course, reskilling programs, whether for pandemic needs or the postpandemic world, are expensive and at a time when everyone's budgets are lean， this may not be the time to implement them. Then again, extending income support programs to gget us through the next months is expensive, too, to say nothing of the cost of having a swath of long-term unemployed in the POST-COVID years. Given that, perhaps we should think hard about whether the pandemic can jump-start us to a place where reskilling becomes much more than a buzzword.",
      stem: "AT&T is cited to show",
      options: ["an alternative to the fire-and-hire strategy","an immediate need for government support","the importance of staff appraisal standards","the characteristics of reskilling programs"], answer: 0,
      analysis: "根据题干关键词 AT&T 定位到第二段第二句、第三句“For individual companies, the temptation is always to let go of workers whose skills are no longer in demand and replace them with those whose skills are. That does not always happen” ，对于个别公司来说，诱惑总是让那 些技能不再受欢迎的员工离开，取而代之的是那些技能受欢迎的员工。这种情况并不总是发 生。不是所有公司采用解雇雇佣政策。AT&T 是一个例子，他们采用了大规模恢复工作作为解 雇雇佣政策的替代品，所以下面举出AT&T的例子印证了并不是所有公司都会选择辞退工人， A项“解雇雇佣政策以外的其他选择”与文章表述一致，故选A。B项“迫切需要政府支持” AT&T例子所支持的观点与政府并无关联，故B项错误。C项“评估标准的重要性” ，AT&T例子 所支持的观，点并未提及评估标准，故C项错误。D项“再培训项目的特征”，虽然AT&T例子是 印证再培训项目的实例，但是文中并未提及其特征，故D项错误。",
      method: "细节事实题" },
    { id: 'en2021_q26', year: 2021, subject: "英语（二）", section: "细节事实题", number: 26,
      passage: "With the global population predicted to hit close to 10 billion by 2050, and forecasts that agricultural production in some regions will need to nearly double to keep pace, food security is increasingly making headlines. In the UK, it has become a big talking point recently too, for a rather particular reason: Brexit. Brexit is seen by some as an opportunity to reverse a recent trend towards the UK importing food. The country produces only about 60 percent of the food it eats, down from almost three-quarters in the late 1980s. A move back to self-sufficiency, the argument goes, would boost the farming industry， political sovereignty and even the nation's health. Sounds great—but how feasible is this vision？ According to a report on UK food production from the University of Leeds, UK, 85 percent of the country's total land area is associated with meat and dairy production. That supplies 80 percent of what is consumed, so even covering the whole country in livestock farms wouldn't allow us to cover all our meat and dairy needs. There are many caveats to those figures, but they are still grave. To become much more self-sufficient， the UK would need to drastically reduce its consumption of animal foods, and probably also farm more intensively—meaning fewer green fields, and more factory-style production. But switching to a mainly plant-based diet wouldn't help. There is a good reason why the UK is dominated by animal husbandry: most of its terrain doesn' have the right soil or climate to grow crops on a commercial basis. Just 25 percent of the county’'s land is suitable for crop-growing, most of which is already occupied by arable fields. Even if we converted all the suitable land to fields of fruit and vegetable—which would involve taking out all the nature reserves and removing thousands of people from their homes—we would achieve only a 30 percent boost in crop production. Just 23 percent of the fruit and vegetables consumed in the UK are currently home-grown, so even with the most extreme measures we could meet only 30 percent of our fresh produce needs. That is before we look for the space to grow the grains, sugars, seeds and oils that provide us with the vast bulk of our current calorie intake.",
      stem: "Some people argue that food self-sufficiency in UK would",
      options: ["be hindered by its population growth","become a priority of the government","pose a challenge to its farming industry","contribute to the nation's well-being"], answer: 3,
      analysis: "根据题干关键词 self-sufficiency 定位到第二段倒数第二句“A move back to self-sufficiency, the argument goes, would boost the farming industry , political sovereignty and even the nations health” ，有人认为，恢复自给自足将促进农业、政治主权乃至国家健康。D项“有助 于英国的良好发展”与文章表述一致，故选D。A项“被人口数量所阻碍”，原文中提及人口增 长是带来了农业难题，并非阻碍了自给自足的发展策略，故A项错误。B 项“成为政府优先考 虑的事”、C项“对农业提出挑战”在文中均未提及，故均排除。",
      method: "细节事实题" },
    { id: 'en2021_q27', year: 2021, subject: "英语（二）", section: "细节事实题", number: 27,
      passage: "With the global population predicted to hit close to 10 billion by 2050, and forecasts that agricultural production in some regions will need to nearly double to keep pace, food security is increasingly making headlines. In the UK, it has become a big talking point recently too, for a rather particular reason: Brexit. Brexit is seen by some as an opportunity to reverse a recent trend towards the UK importing food. The country produces only about 60 percent of the food it eats, down from almost three-quarters in the late 1980s. A move back to self-sufficiency, the argument goes, would boost the farming industry， political sovereignty and even the nation's health. Sounds great—but how feasible is this vision？ According to a report on UK food production from the University of Leeds, UK, 85 percent of the country's total land area is associated with meat and dairy production. That supplies 80 percent of what is consumed, so even covering the whole country in livestock farms wouldn't allow us to cover all our meat and dairy needs. There are many caveats to those figures, but they are still grave. To become much more self-sufficient， the UK would need to drastically reduce its consumption of animal foods, and probably also farm more intensively—meaning fewer green fields, and more factory-style production. But switching to a mainly plant-based diet wouldn't help. There is a good reason why the UK is dominated by animal husbandry: most of its terrain doesn' have the right soil or climate to grow crops on a commercial basis. Just 25 percent of the county’'s land is suitable for crop-growing, most of which is already occupied by arable fields. Even if we converted all the suitable land to fields of fruit and vegetable—which would involve taking out all the nature reserves and removing thousands of people from their homes—we would achieve only a 30 percent boost in crop production. Just 23 percent of the fruit and vegetables consumed in the UK are currently home-grown, so even with the most extreme measures we could meet only 30 percent of our fresh produce needs. That is before we look for the space to grow the grains, sugars, seeds and oils that provide us with the vast bulk of our current calorie intake.",
      stem: "The report by the University of Leeds shows that in the UK",
      options: ["farmland has been inefficiently utilized","factory-style production needs reforming","most land is used for meat and dairy production","more green fields will be converted for farming"], answer: 2,
      analysis: "根据题干关键词 University of Leeds 定位到第三段第一句“According to a report on UK food production from the University of Leeds, UK, 85 percent of the country’s total land area is associated with meat and dairy production” ，根据英国利兹大学的一份有关英国食品生产的 报告，英国85%的土地面积与肉类和奶制品生产有关。C项“大部分土地被用来生产肉制品和 奶制品”与文章表述一致，故选C。A项“耕地未被有效利用”，B项“工厂式生产需要改革”、D 项“更多的绿地将被改造用于耕种”在原文均未提及，故均排除。",
      method: "细节事实题" },
    { id: 'en2021_q31', year: 2021, subject: "英语（二）", section: "细节事实题", number: 31,
      passage: "When Microsoft bought task management app Wunderlist and mobile calendar Sunrise in 2015,it picked up two newcomers that were attracting considerable buzz in Silicon Valley. Microsoft's own Office dominates the market for “productivity”software, but the start-ups represented a new wave of technology designed from the ground up for the smartphone world. Both apps, however, were Later scrapped after Microsoft said it had used their best features in its own products. Their teams of engineers stayed on, making them two of the many “acqui-hires”that the biggest companies have used to feed their insatiable hunger for tech talent. To Microsoft's critics, the fates of Wunderlist and Sunrise are examples of a remorseless drive by Big Tech to chew up any innovative companies that lie in their path. “They bought the seedlings and closed them down， ” complained Paul Arnold, a partner at San Francisco-based Switch Ventures, putting an end to businesses that might one day turn into competitors. Microsoft declined to comment. Like other start-up investors, Mr. Arnold's own business often depends on selling start-ups to larger tech companies, though he admits to mixed feelings about the result： “I think these things are ggood for me, if I put my selfish hat on. But are they gqood for the American economy?I don' know.” The US Federal Trade Commission says it wants to find the answer to that question. This week， it asked the five most valuable US tech companies for information about their many small acquisitions over the past decade. Although only a research project at this stage, the request has raised the prospect of regulators wading into early-stage tech markets that until now have been beyond their reach. Given their combined market value of more than $5. 5bn, rifling through such small deals一 many of them much less prominent than Wunderlist and Sunrise—might seem beside the point. Between them, the five companies （Apple, Microsoft, Google, Amazon and Facebook） have spent an average of only $3.4bn a year on sub-$1bn acquisitions over the past five years—a drop in the ocean compared with their massive financial reserves, and the more than $ 130bn of venture capital that was invested in the US last year. However, critics say that the big companies use such deals to buy their most threatening potential competitors before their businesses have a chance to gain momentum, in some cases as part of a “buy and kill” tactic to simply close them down.",
      stem: "What is true about Wunderlist and Sunrise after their acquisitions？",
      options: ["Their market values declined.","Their tech features improved.","Their engineers were retained.","Their products were re-priced."], answer: 2,
      analysis: "根据题干关键词 Wuderlist and Sunrise after their acquisitions 定位到原文第二 段“Both apps, however, were later scrapped after Microsoft said it had used their best features in its own products. Their teams of engineers stayed on, making them two of the many “acqui-hires” that the biggest companies have used to feed their insatiable hunger for tech talent” '，这两款应用程序后 来都被取消了，因为微软表示在自己的产品中使用了它们最好的功能。他们的工程师团队留下 来，使他们成为大型公司用来满足他们对科技人才永不满足的渴望中的众多“聘用人员”中的 两个。A项“市场价值下降了”、B项“技术特点改善了”、D项“产品重新定价”在原文中均未提 及，故均排除。",
      method: "细节事实题" },
    { id: 'en2021_q32', year: 2021, subject: "英语（二）", section: "细节事实题", number: 32,
      passage: "When Microsoft bought task management app Wunderlist and mobile calendar Sunrise in 2015,it picked up two newcomers that were attracting considerable buzz in Silicon Valley. Microsoft's own Office dominates the market for “productivity”software, but the start-ups represented a new wave of technology designed from the ground up for the smartphone world. Both apps, however, were Later scrapped after Microsoft said it had used their best features in its own products. Their teams of engineers stayed on, making them two of the many “acqui-hires”that the biggest companies have used to feed their insatiable hunger for tech talent. To Microsoft's critics, the fates of Wunderlist and Sunrise are examples of a remorseless drive by Big Tech to chew up any innovative companies that lie in their path. “They bought the seedlings and closed them down， ” complained Paul Arnold, a partner at San Francisco-based Switch Ventures, putting an end to businesses that might one day turn into competitors. Microsoft declined to comment. Like other start-up investors, Mr. Arnold's own business often depends on selling start-ups to larger tech companies, though he admits to mixed feelings about the result： “I think these things are ggood for me, if I put my selfish hat on. But are they gqood for the American economy?I don' know.” The US Federal Trade Commission says it wants to find the answer to that question. This week， it asked the five most valuable US tech companies for information about their many small acquisitions over the past decade. Although only a research project at this stage, the request has raised the prospect of regulators wading into early-stage tech markets that until now have been beyond their reach. Given their combined market value of more than $5. 5bn, rifling through such small deals一 many of them much less prominent than Wunderlist and Sunrise—might seem beside the point. Between them, the five companies （Apple, Microsoft, Google, Amazon and Facebook） have spent an average of only $3.4bn a year on sub-$1bn acquisitions over the past five years—a drop in the ocean compared with their massive financial reserves, and the more than $ 130bn of venture capital that was invested in the US last year. However, critics say that the big companies use such deals to buy their most threatening potential competitors before their businesses have a chance to gain momentum, in some cases as part of a “buy and kill” tactic to simply close them down.",
      stem: "Microsoft's critics believe that the big tech companies tend to",
      options: ["ignore public opinions","treat new tech talent unfairly","exaggerate their product quality","eliminate their potential competitors 一5一"], answer: 3,
      analysis: "根据题干关键词 Microsoft's critics 和 big tech companies 可定位到原文第三 段第一句“To Microsoft's critics, the fates of Wunderlist and Sunrise are examples of a remorseless drive by Big Tech to chew up any innovative companies that lie in their path” ，对微软的批评者来 说，Wunderlist 和 Sunrise 的命运就是一个例子，说明了大科技公司无情地试图扼杀任何处在他 们道路上的创新公司。D项“清除他们潜在的竞争者”与文章表述一致，故选D。A项“忽视了 公众意见”、C项“夸大产品质量”，原文并未提及，故均排除。B项“不公正地对待新技术人才， 原文之前说到保留并重用了工程师，所以并没有不公正对待人才，故B项错误。",
      method: "细节事实题" },
    { id: 'en2022_q21', year: 2022, subject: "英语（二）", section: "细节事实题", number: 21,
      passage: "On a recent sunny day, 13,000 chickens roam over Larry Brown's 40 windswept acres in Shiner, Texas. Some rest in the shade of a parked car. Others drink water with the cows. This all seems random, but it's by design, part of what the $ 6.1 billion U.S. egg industry bets will be its next big thing: climate-friendly eggs. These eggs, which are making their debut now on shelves for as much as $ 8 a dozen, are still labeled organic and animal-friendly, but they're also from birds that live on farms using regenerative agriculture- special techniques to cultivate rich soils that can trap green-house gases. Such eggs could be marketed as helping to fight climate change. 'Tm excited about our progress,5, says Brown, who is adding more cover crops that draw worms and crickets for the chickens to eat. The birds' waste then fertilizes fields. Such improvements “allow our hens to forage for higher-quality natural feed that will be good for the land, the hens, and the eggs that we supply to our customers.^^ The egg industry's push is the first major test of whether animal products from regenerative farms can become the next premium offering. In barely more than a decade, organic eggs went from being dismissed as a niche product in natural foods stores to being sold at Walmart. More recently there were similar doubts about probiotics and plant-based meats, but both have exploded into major supermarket categories. If the sustainable-egg rollout is successful, it could open the floodgates for regenerative beef, broccoli, and beyond. Regenerative products could be a hard sell, because the concept is tough to define quickly, says Julie Stanton, associate professor of agricultoal economics at Pennsylvania State University Brandywine. Such farming also brings minimal, if any, improvement to the food products (though some producers say their eggs have more protein). The industry is betting that the same consumers paying more for premium attributes such as free-range, non-GMO, and pasture-raised eggs will embrace sustainability. Surveys show that younger generations are more concerned about climate change, and some of the success of plant-based meat can be chalked up to shoppers wanting to signal their desire to protect the environment. Young adults “really care about the planet,“ says John Brunnquell, president of Egg Innovations. \" They are absolutely altering the food chain beyond what I think even they understand what they're doing.^^ 2022年考研英语二试题第3 页共14页",
      stem: "The climate-friendly eggs are produced",
      options: ["ata considerably low cost","at the demand of regular shoppers","as a replacement for organic eggs","on specially designed farms"], answer: 3,
      analysis: "根据题干关键词 climate-friendly eggs 定位到文中第一段最后一句“This all seems random,but it's by design, part of what the $ 6.1 billion U.S. egg industry bets will be its next big thing: climate-friendly eggs.”这一切看起来都是随机的，但这是有意为之，这是美国鸡蛋 行业投资61 亿美元的下一件大事：气候友好型鸡蛋。由此可知，生产气候友好型鸡蛋是被有意 为之，是特意被设计的一种模式，故选D。A项“以相当低的成本”、B项“按固定消费者的需 求”、C项“作为有机鸡蛋的替代品”在原文中均未提及，故均排除。",
      method: "细节事实题" },
    { id: 'en2022_q22', year: 2022, subject: "英语（二）", section: "细节事实题", number: 22,
      passage: "On a recent sunny day, 13,000 chickens roam over Larry Brown's 40 windswept acres in Shiner, Texas. Some rest in the shade of a parked car. Others drink water with the cows. This all seems random, but it's by design, part of what the $ 6.1 billion U.S. egg industry bets will be its next big thing: climate-friendly eggs. These eggs, which are making their debut now on shelves for as much as $ 8 a dozen, are still labeled organic and animal-friendly, but they're also from birds that live on farms using regenerative agriculture- special techniques to cultivate rich soils that can trap green-house gases. Such eggs could be marketed as helping to fight climate change. 'Tm excited about our progress,5, says Brown, who is adding more cover crops that draw worms and crickets for the chickens to eat. The birds' waste then fertilizes fields. Such improvements “allow our hens to forage for higher-quality natural feed that will be good for the land, the hens, and the eggs that we supply to our customers.^^ The egg industry's push is the first major test of whether animal products from regenerative farms can become the next premium offering. In barely more than a decade, organic eggs went from being dismissed as a niche product in natural foods stores to being sold at Walmart. More recently there were similar doubts about probiotics and plant-based meats, but both have exploded into major supermarket categories. If the sustainable-egg rollout is successful, it could open the floodgates for regenerative beef, broccoli, and beyond. Regenerative products could be a hard sell, because the concept is tough to define quickly, says Julie Stanton, associate professor of agricultoal economics at Pennsylvania State University Brandywine. Such farming also brings minimal, if any, improvement to the food products (though some producers say their eggs have more protein). The industry is betting that the same consumers paying more for premium attributes such as free-range, non-GMO, and pasture-raised eggs will embrace sustainability. Surveys show that younger generations are more concerned about climate change, and some of the success of plant-based meat can be chalked up to shoppers wanting to signal their desire to protect the environment. Young adults “really care about the planet,“ says John Brunnquell, president of Egg Innovations. \" They are absolutely altering the food chain beyond what I think even they understand what they're doing.^^ 2022年考研英语二试题第3 页共14页",
      stem: "Larry Brown is excited about his progress in",
      options: ["reducing the damage of worms","accelerating the disposal of waste","creating a sustainable system","attracting customers to his products"], answer: 2,
      analysis: "根据题干关键词 Larry Brown 定位到文中第二段最后一句“Such eggs could be marketed as helping to fight climate change. ” 和第三段第一句“I'm excited about our progress， says Brown。这种鸡蛋可以作为有助于对抗气候变化的产品进行销售。布朗说：“我对我们的进 步感到兴奋，而且后文表述的是他的工程“正在增加更多的覆盖作物，这些作物可以吸引蠕虫和 蟋蟀供鸡食用，然后鸟类的排泄物为田地施肥”如此形成一个可持续系统。C项“创建可持续的 —2 — 系统”符合文意，故选C。原文对于减少蠕虫的伤害不得而知，故A 项“减少蠕虫的伤害”错误； 原文只是说用鸟类的粪便给田地施肥，但是否加速废物处理无从判断，故B项“加速废物处理” 错误；D项“吸引顾客购买他的产品”原文未提及，故D项错误。",
      method: "细节事实题" },
    { id: 'en2022_q26', year: 2022, subject: "英语（二）", section: "推断题", number: 26,
      passage: "More Americans are opting to work well into retirement, a growing trend that threatens to upend the old workforce model. One in three Americans who are at least 40 have, or plan to have a job in retirement to prepare for a longer life, according to a survey conducted by Harris Poll for TD Ameritrade. Even more surprising is that more than half of “unretirees”- those who plan to work in retirement or went back to work after retiring- said they would be employed in their later years even if they had enough money to settle down, the survey showed. Financial needs aren't the only culprit for the “unretirement“ trend. Other reasons, according to the study, include personal fulfillment such as staying mentally fit, preventing boredom or avoiding depression. “The concept of retirement is evolving,said Christine Russell, senior manager of retirement at TD Ameritrade. \"It's not just about finances. The value of work is also driving folks to continue working past retirement. One reason for the change in retirement patterns: Americans are living longer. Older Americans are also the fastest-growing segment of the U.S. workforce. The percentage of retirement-age people in the labor force has doubled over the past three decades. About 20% of people 65 and older were in the workforce in February 2019, up from an all-time low of 10% in January 1985, according to money manager United Income. Because of longer life spans, Americans are also boosting their savings to preserve their nest eggs, the TD Ameritrade study showed, which surveyed 2,000 adults between 40 to 79. Six in 10 \"unretirees“ are increasing their savings in anticipation of a longer life. Among the most popular ways they are doing this, the company said, is by reducing their overall expenses, securing life insurance or maximizing their contributions to retirement accounts. Unfortunately, many people who are opting to work in retirement are preparing to do so because they are worried about making ends meet in their later years, said Brent Weiss, a co-founder at Baltimore-based financial-planning firm Facet Wealth. He suggested that preretirees should speak with a financial adviser to set long-term financial goals. “The most challenging moments in life are getting married, starting a family and ultimately retiring,W eiss said. \"It's not just a financial decision, but an emotional one. Many people believe they can't retire. 2022年考研英语二试题第5 页共14页",
      stem: "The survey conducted by Harris Poll indicates that",
      options: ["over half of the retirees are physically fit for work","the old workforce is as active as the younger one","one in three Americans enjoy earlier retirement","more Americans are willing to work in retirement"], answer: 3,
      analysis: "根据题干关键词 Harris Poll 定位到第一段和第二段。第一段提到“More A- mericans are opting to work well into retirement. ”越来越多的美国人选择工作到退休。因此D项 “更多的美国人愿意工作到退休”符合题意，故选D。A项“超过一半的退休人员身体健康适合 工作”文中并未谈及，故A项错误。B项“老年劳动力和年轻劳动力一样活跃”原文中也无提 到，故B项错误。C项“三分之一的美国人享受提前退休”与原文“每三个至少40 岁的美国人 中就有一个已经或许计划在退休后找到一份工作，为长寿做准备”表述相反，故C项错误。",
      method: "推断题" },
    { id: 'en2022_q27', year: 2022, subject: "英语（二）", section: "推断题", number: 27,
      passage: "More Americans are opting to work well into retirement, a growing trend that threatens to upend the old workforce model. One in three Americans who are at least 40 have, or plan to have a job in retirement to prepare for a longer life, according to a survey conducted by Harris Poll for TD Ameritrade. Even more surprising is that more than half of “unretirees”- those who plan to work in retirement or went back to work after retiring- said they would be employed in their later years even if they had enough money to settle down, the survey showed. Financial needs aren't the only culprit for the “unretirement“ trend. Other reasons, according to the study, include personal fulfillment such as staying mentally fit, preventing boredom or avoiding depression. “The concept of retirement is evolving,said Christine Russell, senior manager of retirement at TD Ameritrade. \"It's not just about finances. The value of work is also driving folks to continue working past retirement. One reason for the change in retirement patterns: Americans are living longer. Older Americans are also the fastest-growing segment of the U.S. workforce. The percentage of retirement-age people in the labor force has doubled over the past three decades. About 20% of people 65 and older were in the workforce in February 2019, up from an all-time low of 10% in January 1985, according to money manager United Income. Because of longer life spans, Americans are also boosting their savings to preserve their nest eggs, the TD Ameritrade study showed, which surveyed 2,000 adults between 40 to 79. Six in 10 \"unretirees“ are increasing their savings in anticipation of a longer life. Among the most popular ways they are doing this, the company said, is by reducing their overall expenses, securing life insurance or maximizing their contributions to retirement accounts. Unfortunately, many people who are opting to work in retirement are preparing to do so because they are worried about making ends meet in their later years, said Brent Weiss, a co-founder at Baltimore-based financial-planning firm Facet Wealth. He suggested that preretirees should speak with a financial adviser to set long-term financial goals. “The most challenging moments in life are getting married, starting a family and ultimately retiring,W eiss said. \"It's not just a financial decision, but an emotional one. Many people believe they can't retire. 2022年考研英语二试题第5 页共14页",
      stem: "It can be inferred from Paragraph 3 that Americans tend to think that",
      options: ["retirement may cause problems for them","boredom can be relieved after retirement","the mental health of retirees is overlooked","\"unretirement“ contributes to the economy"], answer: 0,
      analysis: "根据题干关键词 paragraph 3 定位到第三段前两句“Financial needs aren't the only culprit for the “unretirement” trend. Other reasons, according to the study, include personal fulfillment such as staying mentally fit,preventing boredom or avoiding depression. ”经济需求并不 是“不退休”趋势的唯一原因。根据这项研究，其他原因还包括个人成就感，如保持精神健康， 防止无聊或避免抑郁。由此可知，A项“退休可能会给他们带来问题”是对原文的高度概括，故 选A。B项“退休后无聊感可以减轻”和C项“退休人员的心理健康被忽视”仅仅是原文中的纸 节，故B、C项错误。D项“不退休对经济有贡献”在原文中未提及，故排除。",
      method: "推断题" },
    { id: 'en2022_q31', year: 2022, subject: "英语（二）", section: "推断题", number: 31,
      passage: "We have all encountered them, in both our personal and professional lives. Think about the times you felt tricked or fhistrated by a membership or subscription that had a seamless sign-up process but was later difficult to cancel. Something that should be simple and transparent can be complicated, intentionally or unintentionally, in ways that impair consumer choice. These are examples of dark patterns. First coined in 2010 by user experience expert Harry Brignull, \"'dark patterns” is a catch-all term for practices that manipulate user interfaces to influence the decision­ making ability of users. Brignull identifies 12 types of common dark patterns, ranging from misdirection and hidden costs to \"roach motel,“ where a user experience seems easy and intuitive at the start, but turns difficult when the user tries to get out. In a 2019 study of 53,000 product pages and 11,000 websites, researchers found that about one in 10 employs these design practices. Though widely prevalent, the concept of dark patterns is still not well understood. Business and nonprofit leaders should be aware of dark patterns and try to avoid the gray areas they engender. Where is the line between ethical, persuasive design and dark patterns? Businesses should engage in conversations with IT, compliance, risk, and legal teams to review their privacy policy, and include in the discussion the customer/user experience designers and coders responsible for the company's user interface, as well as the marketers and advertisers responsible for sign-ups, checkout baskets, pricing, and promotions. Any or all these teams can play a role in creating or avoiding \"digital deception. Lawmakers and regulators are slowly starting to address the ambiguity around dark patterns, most recently at the state level. In March, the California Attorney General announced the approval of additional regulations under the California Consumer Privacy Act (CCPA) that \"ensure that consumers will not be confused or misled when seeking to exercise their data privacy rights.\" The regulations aim to ban dark patterns- this means prohibiting companies from using confusing language or unnecessary steps such as forcing them to click through multiple screens or listen to reasons why they shouldn't opt out.” As more states consider promulgating additional regulations, there is a need for greater accountability from within the business community. Dark patterns also can be addressed on a self-regulatory basis, but only if organizations hold themselves accountable, not just to legal requirements but also to industry best practices and standards. 2022年考研英语二试题第7 页共14页",
      stem: "It can be learned from the first two paragraphs that dark patterns",
      options: ["improve user experiences","leak user information for profit","undermine users9 decision-making","remind users of hidden costs"], answer: 2,
      analysis: "根据题干定位到原文第二段第一句“First coined in 2010 by user experience expert Harry Brignull， ‘dark patterns’is catch-all term for practices that manipulate user interfaces to influence the decision-making ability of users. ”2010年，用户体验专家 Harry Brignull 首次提出 黑暗模式，“黑暗模式”是一个涵盖一切的术语，用来描述操纵用户界面以影响用户决策能力的 实践。由此可知，C项“削减用户的决策能力”符合文意，故选C。A项“提升用户体验”与文章 表述不一致、B项“为了牟利泄露用户信息”和D项“提醒用户隐藏费用”在原文中均未提及，故 均排除。",
      method: "推断题" },
    { id: 'en2022_q32', year: 2022, subject: "英语（二）", section: "例证目的题", number: 32,
      passage: "We have all encountered them, in both our personal and professional lives. Think about the times you felt tricked or fhistrated by a membership or subscription that had a seamless sign-up process but was later difficult to cancel. Something that should be simple and transparent can be complicated, intentionally or unintentionally, in ways that impair consumer choice. These are examples of dark patterns. First coined in 2010 by user experience expert Harry Brignull, \"'dark patterns” is a catch-all term for practices that manipulate user interfaces to influence the decision­ making ability of users. Brignull identifies 12 types of common dark patterns, ranging from misdirection and hidden costs to \"roach motel,“ where a user experience seems easy and intuitive at the start, but turns difficult when the user tries to get out. In a 2019 study of 53,000 product pages and 11,000 websites, researchers found that about one in 10 employs these design practices. Though widely prevalent, the concept of dark patterns is still not well understood. Business and nonprofit leaders should be aware of dark patterns and try to avoid the gray areas they engender. Where is the line between ethical, persuasive design and dark patterns? Businesses should engage in conversations with IT, compliance, risk, and legal teams to review their privacy policy, and include in the discussion the customer/user experience designers and coders responsible for the company's user interface, as well as the marketers and advertisers responsible for sign-ups, checkout baskets, pricing, and promotions. Any or all these teams can play a role in creating or avoiding \"digital deception. Lawmakers and regulators are slowly starting to address the ambiguity around dark patterns, most recently at the state level. In March, the California Attorney General announced the approval of additional regulations under the California Consumer Privacy Act (CCPA) that \"ensure that consumers will not be confused or misled when seeking to exercise their data privacy rights.\" The regulations aim to ban dark patterns- this means prohibiting companies from using confusing language or unnecessary steps such as forcing them to click through multiple screens or listen to reasons why they shouldn't opt out.” As more states consider promulgating additional regulations, there is a need for greater accountability from within the business community. Dark patterns also can be addressed on a self-regulatory basis, but only if organizations hold themselves accountable, not just to legal requirements but also to industry best practices and standards. 2022年考研英语二试题第7 页共14页",
      stem: "The 2019 study on dark patterns is mentioned to show",
      options: ["their major flaws","their complex designs","their severe damage","their strong presence"], answer: 3,
      analysis: "根据题干定位到原文第三段第二句“Though widely prevalent, the concept of dark patterns is still not well understood. ”虽然黑暗模式的概念广泛流行，但人们对于这个概念仍 然没有很好地理解。由此可知，D项“它们强势的存在感”最接近原文中广泛流行的意思，故选 D。A项“它们的主要缺陷”、B项“它们的复杂设计”、C项“它们的严重破坏性”在原文中并未 提，故均排除。",
      method: "例证目的题" },
    { id: 'en2023_q21', year: 2023, subject: "英语（二）", section: "细节事实题", number: 21,
      passage: "In the quest for the perfect lawn, homeowners across the country are taking a shortcut- and it is the environment that is paying the price. About eight million square metres of plastic grass is sold each year but opposition has now spread to the highest gardening circles. The Chelsea Flower Show has banned fake grass from this year's event, declaring it to be not part of its ethos. The Royal Horticultural Society (RHS), which runs the annual show in west London, says it has introduced the ban because of the damage plastic grass does to the environment and biodiversity. Ed Home, of the RHS, said: \"We launched our sustainability strategy last year and fake grass is just not in line with our ethos and views on plastic. We recommend using real grass because of its environmental benefits, which include supporting wildlife, alleviating flooding and cooling the environment.,, The RHS's decision comes as campaigners try to raise awareness of the problems fake grass causes. A Twitter account, which claims to “cut through the greenwash,, of artificial grass, already has more than 20,000 followers. It is trying to encourage people to sign two petitions, one calling for a ban on the sale of plastic grass and another calling for an u ecological damage” tax on such lawns. They have gathered 7,276 and 11,282 signatures. However, supporters of fake grass point out that there is also an environmental impact with natural lawns, which need mowing and therefore usually consume electricity or petrol. The industry also points out that real grass requires considerable amounts of water, weed killer or other treatments and that people who lay fake grass tend to use their garden more. The industry also claims that people who lay fake grass spend an average of £500 on trees or shrubs for their garden, which provides habitat for insects. In response to another petition last year about banning fake lawns, which gathered 30,000 signatures, the government responded that it has “no plans to ban the use of artificial grass” . It added: \"We prefer to help people and organisations make the right choice rather than legislating on such matters. However, the use of artificial grass must comply with the legal and policy safeguards in place to protect biodiversity and ensure sustainable drainage, while measures such as the strengthened biodiversity duty should serve to encourage public authorities to consider sustainable alternatives.n",
      stem: "The RHS thinks that plastic g r a s s .",
      options: ["is harmful to the environment","is a hot topic in gardening circles","is overpraised in the annual show","is ruining the view of west London"], answer: 0,
      analysis: "根据题干关键词 RHS 和 plastic grass 定位到文中第一段最后一句，在伦敦西 部举办年度展览的英国皇家园艺学会（RHIS）表示，他们之所以出台禁令，是因为塑料草会对环 境和生物多样性造成破坏。由此可知，RHS 认为塑料草对环境有害。故选A。B项“在园艺界 是一个热门话题”、C项“在年度展览中被过分赞扬” 、D 项“正在破坏西伦敦的景观”在原文中 均未提及，故均排除。",
      method: "细节事实题" },
    { id: 'en2023_q22', year: 2023, subject: "英语（二）", section: "细节事实题", number: 22,
      passage: "In the quest for the perfect lawn, homeowners across the country are taking a shortcut- and it is the environment that is paying the price. About eight million square metres of plastic grass is sold each year but opposition has now spread to the highest gardening circles. The Chelsea Flower Show has banned fake grass from this year's event, declaring it to be not part of its ethos. The Royal Horticultural Society (RHS), which runs the annual show in west London, says it has introduced the ban because of the damage plastic grass does to the environment and biodiversity. Ed Home, of the RHS, said: \"We launched our sustainability strategy last year and fake grass is just not in line with our ethos and views on plastic. We recommend using real grass because of its environmental benefits, which include supporting wildlife, alleviating flooding and cooling the environment.,, The RHS's decision comes as campaigners try to raise awareness of the problems fake grass causes. A Twitter account, which claims to “cut through the greenwash,, of artificial grass, already has more than 20,000 followers. It is trying to encourage people to sign two petitions, one calling for a ban on the sale of plastic grass and another calling for an u ecological damage” tax on such lawns. They have gathered 7,276 and 11,282 signatures. However, supporters of fake grass point out that there is also an environmental impact with natural lawns, which need mowing and therefore usually consume electricity or petrol. The industry also points out that real grass requires considerable amounts of water, weed killer or other treatments and that people who lay fake grass tend to use their garden more. The industry also claims that people who lay fake grass spend an average of £500 on trees or shrubs for their garden, which provides habitat for insects. In response to another petition last year about banning fake lawns, which gathered 30,000 signatures, the government responded that it has “no plans to ban the use of artificial grass” . It added: \"We prefer to help people and organisations make the right choice rather than legislating on such matters. However, the use of artificial grass must comply with the legal and policy safeguards in place to protect biodiversity and ensure sustainable drainage, while measures such as the strengthened biodiversity duty should serve to encourage public authorities to consider sustainable alternatives.n",
      stem: "The petitions mentioned in Paragraph 3 reveal the campaigners9",
      options: ["disappointment with the RHS","resistance to fake grass use","anger over the proposed tax","concern about real grass supply"], answer: 1,
      analysis: "根据题干关键词 petitions 和 Paragraph 3定位到文中第三段第三句，该组织 正试图鼓励人们签署两份请愿书，一份要求禁止销售塑料草，另一份要求对这种草坪征收“生 态破坏”税。由此可知，请愿书揭示了运动人士对假草使用的抵抗。故选B。A项“对 RHIS的 、C项“对提议征税的愤怒”",
      method: "细节事实题" },
    { id: 'en2023_q26', year: 2023, subject: "英语（二）", section: "细节事实题", number: 26,
      passage: "It's easy to dismiss as absurd the federal govemmenfs ideas for plugging the chronic funding gap of our national parks. Can anyone really think ifs a good idea to allow Amazon deliveries to your tent in Yosemite or food trucks to line up under the redwood trees at Sequoia National Park? But the government is right about one thing: U. S. national parks are in crisis. Collectively, they have a maintenance backlog of more than $ 12 billion. Roads, trails, restrooms, visitor centers and other infrastructure are crumbling. But privatizing and commercializing the campgrounds would not be a cure-all. Campgrounds are a tiny portion of the overall infrastructure backlog, and businesses in the parks hand over, on average, only about 5% of their revenues to the National Park Service. Moreover, increased privatization would certainly undercut one of the major reasons why 300 million visitors come to the parks each year: to enjoy nature and get a break from the commercial drumbeat that overwhelms daily life. The real problem is that the parks have been chronically starved of funding. An economic survey of 700 U.S. taxpayers found that people would be willing to pay a significant amount of money to make sure the parks and their programs are kept intact. Some 81% of respondents said they would be willing to pay additional taxes for the next 10 years to avoid any cuts to the national parks. The national parks provide great value to U.S. residents both as places to escape and as symbols of nature. On top of this, they produce value from their extensive educational programs, their positive impact on the climate through carbon sequestration, their contribution to our cultural and artistic life, and of course through tourism. The parks also help keep America's past alive, working with thousands of local jurisdictions around the country to protect historical sites and to bring the stories of these places to life. The parks do all this on a shoestring. Congress allocates only $ 3 billion a year to the national park system—an amount that has been flat since 2001 (in inflation-adjusted dollars) with the exception of a onetime boost in 2009. Meanwhile, the number of annual visitors has increased by more than 50% since 1980, and now stands at 330 million visitors per year.",
      stem: "What problem are U.S. national parks faced with?",
      options: ["Decline of business profits","Inadequate commercialization","Lack of transportation services","Poorly maintained infrastructure"], answer: 3,
      analysis: "根据题干关键词 problem 和 U. S. national parks 定位到文中第二段第一、二 句，但政府在一件事上是正确的：美国国家公园正处于危机之中。他们总共有超过120亿美元 的维护费用积压下来没有拨款。由此可知，美国国家公园面临看维护缺钱的问题，即基础设施 维护不良。故选D。A项“商业利润下降” 、B项“商业化不足”在原文中均未提及，故均排除；C 项“缺乏交通服务”原文中说道路、小径、洗手间、游客中心和其他基础设施正在崩溃，而交通只 是基础设施的一部分，故排除。",
      method: "细节事实题" },
    { id: 'en2023_q27', year: 2023, subject: "英语（二）", section: "细节事实题", number: 27,
      passage: "It's easy to dismiss as absurd the federal govemmenfs ideas for plugging the chronic funding gap of our national parks. Can anyone really think ifs a good idea to allow Amazon deliveries to your tent in Yosemite or food trucks to line up under the redwood trees at Sequoia National Park? But the government is right about one thing: U. S. national parks are in crisis. Collectively, they have a maintenance backlog of more than $ 12 billion. Roads, trails, restrooms, visitor centers and other infrastructure are crumbling. But privatizing and commercializing the campgrounds would not be a cure-all. Campgrounds are a tiny portion of the overall infrastructure backlog, and businesses in the parks hand over, on average, only about 5% of their revenues to the National Park Service. Moreover, increased privatization would certainly undercut one of the major reasons why 300 million visitors come to the parks each year: to enjoy nature and get a break from the commercial drumbeat that overwhelms daily life. The real problem is that the parks have been chronically starved of funding. An economic survey of 700 U.S. taxpayers found that people would be willing to pay a significant amount of money to make sure the parks and their programs are kept intact. Some 81% of respondents said they would be willing to pay additional taxes for the next 10 years to avoid any cuts to the national parks. The national parks provide great value to U.S. residents both as places to escape and as symbols of nature. On top of this, they produce value from their extensive educational programs, their positive impact on the climate through carbon sequestration, their contribution to our cultural and artistic life, and of course through tourism. The parks also help keep America's past alive, working with thousands of local jurisdictions around the country to protect historical sites and to bring the stories of these places to life. The parks do all this on a shoestring. Congress allocates only $ 3 billion a year to the national park system—an amount that has been flat since 2001 (in inflation-adjusted dollars) with the exception of a onetime boost in 2009. Meanwhile, the number of annual visitors has increased by more than 50% since 1980, and now stands at 330 million visitors per year.",
      stem: "Increased privatization of the campgrounds m a y .",
      options: ["spoil visitor experience","help preserve nature","bring operational pressure","boost visits to parks"], answer: 0,
      analysis: "根据题干关键词 privatization 和 the campgrounds 定位到文中第四段，此外， 进一步的私有化肯定会削弱每年3亿游客来公园的一个主要原因：享受自然，从淹没日常生活 的商业鼓声中得到喘息。由此可知，增加露营地的私有化可能会让游客仍然受到商业的影响， 不能更好地享受自然，即破坏游客体验，故选A。B 项“有助于保护自然”、C项“带来经营压力” 在原文中均未提及，故均排除；D项“增加公园的访问量”与原文“进一步的私有化肯定会削弱 每年3亿游客来公园”意思相反，故排除。",
      method: "细节事实题" },
    { id: 'en2023_q31', year: 2023, subject: "英语（二）", section: "细节事实题", number: 31,
      passage: "The Internet may be changing merely what we remember, not our capacity to do so, suggests Columbia University psychology professor Betsy Sparrow. In 2011, Sparrow led a study in which participants were asked to record 40 factoids in a computer (\" an ostrich's eye is bigger than its brain/J for example). Half of the participants were told the information would be erased, while the other half were told it would be saved. Guess what? The latter group made no effort to recall the information when quizzed on it later, because they knew they could find it on their computers. In the same study, a group was asked to remember both the information and the folders it was stored in. They didn't remember the information, but they remembered how to find the folders. In other words, human memory is not deteriorating but “ adapting to new communications technology,“ Sparrow says. In a very practical way, the Internet is becoming an external hard drive for our memories, a process known as “ cognitive offloading.\" Traditionally, this role was fulfilled by data banks, libraries, and other humans. Your father may never remember birthdays because your mother does, for instance. Some worry that this is having a destructive effect on society, but Sparrow sees an upside. Perhaps, she suggests, the trend will change our approach to learning from a focus on individual facts and memorization to an emphasis on more conceptual thinking- something that is not available on the Internet. UI personally have never seen all that much intellectual value in memorizing things,“ Sparrow says, adding that we haven't lost our ability to do it. Still other experts say it's too soon to understand how the Internet affects our brains. There is no experimental evidence showing that it interferes with our ability to focus, for instance, wrote psychologists Christopher Chabris and Daniel J. Simons. And surfing the web exercised the brain more than reading did among computer-savvy older adults in a 2008 study involving 24 participants at the Semel Institute for Neuroscience and Human Behavior at the University of California, Los Angeles. “ There may be costs associated with our increased reliance on the Internet, but I'd have to imagine that overall the benefits are going to outweigh those costs,“ observes psychology professor Benjamin Storm. \"It seems pretty clear that memory is changing, but is it changing for the better? At this point, we don't know.”",
      stem: "Sparrow's study shows that with the Internet, the human brain will",
      options: ["analyze information in detail","collect information efficiently","switch its focus of memory","extend its memory duration"], answer: 2,
      analysis: "根据题干关键词 Sparrow 定位到第一段第一句“The Internet may be changing sor Betsy Sparrow. ”和最后一句“In other words, human memory is not deteriorating but ‘adapting to new communications technology，”哥伦比亚大学心理学教授贝琪•斯派洛认为，互联网可能只是 “适应了新的通信技术” 改变了我们记忆的内容，而不是我们的记忆能力。换句话说，人类的记忆力并没有退化，而是 ，由此可知，斯派洛的研究表明，有了互联网，人类的大脑将会改变记忆 的集点，故选C，A项“详细分析信息” 、B项“有效收集信息” 、D 项“延长记忆时间”在原文中 均未提及，故均排除。",
      method: "细节事实题" },
    { id: 'en2023_q32', year: 2023, subject: "英语（二）", section: "细节事实题", number: 32,
      passage: "The Internet may be changing merely what we remember, not our capacity to do so, suggests Columbia University psychology professor Betsy Sparrow. In 2011, Sparrow led a study in which participants were asked to record 40 factoids in a computer (\" an ostrich's eye is bigger than its brain/J for example). Half of the participants were told the information would be erased, while the other half were told it would be saved. Guess what? The latter group made no effort to recall the information when quizzed on it later, because they knew they could find it on their computers. In the same study, a group was asked to remember both the information and the folders it was stored in. They didn't remember the information, but they remembered how to find the folders. In other words, human memory is not deteriorating but “ adapting to new communications technology,“ Sparrow says. In a very practical way, the Internet is becoming an external hard drive for our memories, a process known as “ cognitive offloading.\" Traditionally, this role was fulfilled by data banks, libraries, and other humans. Your father may never remember birthdays because your mother does, for instance. Some worry that this is having a destructive effect on society, but Sparrow sees an upside. Perhaps, she suggests, the trend will change our approach to learning from a focus on individual facts and memorization to an emphasis on more conceptual thinking- something that is not available on the Internet. UI personally have never seen all that much intellectual value in memorizing things,“ Sparrow says, adding that we haven't lost our ability to do it. Still other experts say it's too soon to understand how the Internet affects our brains. There is no experimental evidence showing that it interferes with our ability to focus, for instance, wrote psychologists Christopher Chabris and Daniel J. Simons. And surfing the web exercised the brain more than reading did among computer-savvy older adults in a 2008 study involving 24 participants at the Semel Institute for Neuroscience and Human Behavior at the University of California, Los Angeles. “ There may be costs associated with our increased reliance on the Internet, but I'd have to imagine that overall the benefits are going to outweigh those costs,“ observes psychology professor Benjamin Storm. \"It seems pretty clear that memory is changing, but is it changing for the better? At this point, we don't know.”",
      stem: "The process of u cognitive offloading“ .",
      options: ["helps us identify false information","keeps our memory from failing","enables us to classify trivial facts","lessens our memory burdens"], answer: 3,
      analysis: "根据题干关键词 cognitive offloading 定位到第二段前三句，以一种非常实际 的方式，互联网正在成我们记忆的外部硬盘，这个过程被称为“cognitive offloading” ’。传统上， 这个角色是由数据库、图书馆和其他人来完成的。例如，你的父亲可能从来不记得生日，因为你 碎的事实进行分类”在原文中均未提及，故均排除。",
      method: "细节事实题" },
    { id: 'en2024_q21', year: 2024, subject: "英语（二）", section: "细节事实题", number: 21,
      passage: "In her new book Cogs and Monsters: What Economics Is, and What It Should Be, Diane Coyle, an economist at Cambridge University, argues that the digital economy requires new ways of thinking about progress. \"Whatever we mean by the economy growing, by things getting better, the gains will have to be more evenly shared than in the recent past,\" she writes. uAn economy of tech millionaires or billionaires and gig workers, with middle-income jobs undercut by automation, will not be politically sustainable.^^ Improving living standards and increasing prosperity for more people will require greater use of digital technologies to boost productivity in various sectors, including health care and construction, says Coyle. But people can't be expected to embrace the changes if they're not seeing the benefits- if they're just seeing good jobs being destroyed. In a recent interview, Coyle said she fears that tech's inequality problem could be a roadblock to deploying AI. \"We're talking about disruption,9, she says. \"These are transformative technologies that change the ways we spend our time every day, that change business models that succeed.99 To make such \"tremendous changes,,9 she adds, you need social buy-in. Instead, says Coyle, resentment is simmering among many as the benefits are perceived to go to elites in a handful of prosperous cities. According to the Brookings Institution, a short list of eight American cities that included San Francisco, San Jose, Boston, and Seattle had roughly 38% of all tech jobs by 2019. New AI technologies are particularly concentrated: Brookings's Mark Muro and Sifan Liu estimate that just 15 cities account for two-thirds of the AI assets and capabilities in the United States. The dominance of a few cities in the invention and commercialization of AI means that geographical disparities in wealth will continue to soar. Not only will this foster political and social unrest, but it could, as Coyle suggests, hold back the sorts of AI technologies needed fbr regional economies to grow. Part of the solution could lie in somehow loosening the stranglehold that Big Tech has on defining the AI agenda. That will likely take increased federal funding fbr research independent of the tech giants. A more immediate response is to broaden our digital imaginations to conceive of AI technologies that don't simply replace jobs but expand opportunities in the sectors that different parts of the country care most about, like health care, education, and manufacturing. 2024-4",
      stem: "Coyle argues in her new book that economic growth should",
      options: ["give rise to innovations","diversify career choices","benefit people equally","be promoted forcefully"], answer: 2,
      analysis: "根据题干关键词 economic growth 定位到文中第一段第三句 “Whatever we mean by the economy growing, by things getting better, the gains will have to be more evenly shared than in the recent past，’she writes.”她写道：“无论我们所说的经济增长、情况好转是什么意思，收益的分配都必须比最近 几年更加平均。”由此可知，科伊尔认为经济增长应该公平地让人人受益，故选C。A项“促进创新” B项“使职业选择多样化” D项“被大力推动”在原文中均未提及，故均排除。",
      method: "细节事实题" },
    { id: 'en2024_q22', year: 2024, subject: "英语（二）", section: "细节事实题", number: 22,
      passage: "In her new book Cogs and Monsters: What Economics Is, and What It Should Be, Diane Coyle, an economist at Cambridge University, argues that the digital economy requires new ways of thinking about progress. \"Whatever we mean by the economy growing, by things getting better, the gains will have to be more evenly shared than in the recent past,\" she writes. uAn economy of tech millionaires or billionaires and gig workers, with middle-income jobs undercut by automation, will not be politically sustainable.^^ Improving living standards and increasing prosperity for more people will require greater use of digital technologies to boost productivity in various sectors, including health care and construction, says Coyle. But people can't be expected to embrace the changes if they're not seeing the benefits- if they're just seeing good jobs being destroyed. In a recent interview, Coyle said she fears that tech's inequality problem could be a roadblock to deploying AI. \"We're talking about disruption,9, she says. \"These are transformative technologies that change the ways we spend our time every day, that change business models that succeed.99 To make such \"tremendous changes,,9 she adds, you need social buy-in. Instead, says Coyle, resentment is simmering among many as the benefits are perceived to go to elites in a handful of prosperous cities. According to the Brookings Institution, a short list of eight American cities that included San Francisco, San Jose, Boston, and Seattle had roughly 38% of all tech jobs by 2019. New AI technologies are particularly concentrated: Brookings's Mark Muro and Sifan Liu estimate that just 15 cities account for two-thirds of the AI assets and capabilities in the United States. The dominance of a few cities in the invention and commercialization of AI means that geographical disparities in wealth will continue to soar. Not only will this foster political and social unrest, but it could, as Coyle suggests, hold back the sorts of AI technologies needed fbr regional economies to grow. Part of the solution could lie in somehow loosening the stranglehold that Big Tech has on defining the AI agenda. That will likely take increased federal funding fbr research independent of the tech giants. A more immediate response is to broaden our digital imaginations to conceive of AI technologies that don't simply replace jobs but expand opportunities in the sectors that different parts of the country care most about, like health care, education, and manufacturing. 2024-4",
      stem: "According to Paragraph 2, digital technologies should be used to",
      options: ["bring about instant prosperity","reduce people's workload","raise overall work efficiency","enhance cross-sector cooperation"], answer: 2,
      analysis: "根据题干关键词Paragraph 2 和 digital technologies 定位到文中第二段第一句 “Improving 由此可知，数字技术应该被用于提高整个行业的生产率，故选C。A项“带来即时繁荣”、B项“减少人 们的工作量”、D项“加强跨部门合作”在原文中均未提及，故均排除。",
      method: "细节事实题" },
    { id: 'en2024_q26', year: 2024, subject: "英语（二）", section: "推断题", number: 26,
      passage: "The UK is facing a future construction crisis because of a failure to plant trees to produce wood, Confdr has warned. The forestry and wood trade body has called for urgent action to reduce the country's reliance on timber imports and provide a stable supply of wood for future generations. Currently only 20 per cent of the UK's wood requirement is home-grown while it remains the second-largest net importer of timber in the world. Coming at a time of fresh incentives from the UK government for landowners to grow more trees, the trade body says these don't go far enough and fail to promote the benefits of planting them to boost timber supplies. uNot only are we facing a carbon crisis now, but we will also be facing a future construction crisis because of a failure to plant trees to produce wood,“ said Stuart Goodall, chief executive of Confdr. “For decades we have not taken responsibility for investing in our domestic wood supply, leaving us exposed to fluctuating prices and fighting for future supplies of wood as global demand rises and our own supplies fall.\" The UK has ideal conditions for growing wood to build low-carbon homes and is a global leader in certifying that its forests are sustainably managed, Confbr says. While around three quarters of Scottish homes are built from Scottish timber, the use of home-grown wood in England is only around 25 per cent. The causes of the UK's current position are complex and range from outdated perceptions of productive forestry to the decimation of trees by grey squirrels. It also encompasses significant hesitation on behalf of farmers and other landowners to invest in longer-term planting projects. While productive tree planting can deliver real financial benefits to rural economies and contribute to the UK's net-zero strategy, the focus of government support continues to be on food production and the rewilding and planting of native woodland solely for biodiversity. Goodall added: \"While food production and biodiversity health are clearly of critical importance, we need our land to also provide secure supplies of wood for construction, manufacturing and contribute to net zero. uWhile the UK government has stated its ambition for more tree planting, there has been little action on the ground. Confdr is now calling fbr much greater impetus behind those aspirations to ensure we have enough wood to meet increasing demand. 2024-6",
      stem: "It can be learned from Paragraph 1 that the UK needs t o .",
      options: ["increase its domestic wood supply","reduce its demand for timber","lower its wood production costs","lift its control on timber imports"], answer: 0,
      analysis: "根据题干关键词 Paragraph 1 和 the UK定位到第一段。第一段提到英国未来将面临 建筑危机，林业和木材贸易机构呼吁采取紧急行动，减少该国对木材进口的依赖，同时最后一句提到英国 只有20%的木材需求来自本土，但它仍然是世界上第二大木材净进口国。由此可知，故选A。B项“减少 对木材的需求” C项“降低木材生产成本” D项“解除对木材进口的控制”在原文中均未提及，故均 排除。",
      method: "推断题" },
    { id: 'en2024_q27', year: 2024, subject: "英语（二）", section: "细节事实题", number: 27,
      passage: "The UK is facing a future construction crisis because of a failure to plant trees to produce wood, Confdr has warned. The forestry and wood trade body has called for urgent action to reduce the country's reliance on timber imports and provide a stable supply of wood for future generations. Currently only 20 per cent of the UK's wood requirement is home-grown while it remains the second-largest net importer of timber in the world. Coming at a time of fresh incentives from the UK government for landowners to grow more trees, the trade body says these don't go far enough and fail to promote the benefits of planting them to boost timber supplies. uNot only are we facing a carbon crisis now, but we will also be facing a future construction crisis because of a failure to plant trees to produce wood,“ said Stuart Goodall, chief executive of Confdr. “For decades we have not taken responsibility for investing in our domestic wood supply, leaving us exposed to fluctuating prices and fighting for future supplies of wood as global demand rises and our own supplies fall.\" The UK has ideal conditions for growing wood to build low-carbon homes and is a global leader in certifying that its forests are sustainably managed, Confbr says. While around three quarters of Scottish homes are built from Scottish timber, the use of home-grown wood in England is only around 25 per cent. The causes of the UK's current position are complex and range from outdated perceptions of productive forestry to the decimation of trees by grey squirrels. It also encompasses significant hesitation on behalf of farmers and other landowners to invest in longer-term planting projects. While productive tree planting can deliver real financial benefits to rural economies and contribute to the UK's net-zero strategy, the focus of government support continues to be on food production and the rewilding and planting of native woodland solely for biodiversity. Goodall added: \"While food production and biodiversity health are clearly of critical importance, we need our land to also provide secure supplies of wood for construction, manufacturing and contribute to net zero. uWhile the UK government has stated its ambition for more tree planting, there has been little action on the ground. Confdr is now calling fbr much greater impetus behind those aspirations to ensure we have enough wood to meet increasing demand. 2024-6",
      stem: "According to Confdr, the UK govemmenfs fresh i n c e n t i v e s .",
      options: ["can hardly address a construction crisis","are believed to come at a wrong time","seem to be misleading for landowners","will be too costly to put into practice"], answer: 0,
      analysis: "根据题干关键词 Confor 和 the UK government's fresh incentives 定位到第二段第一、 二句 “Coming at a time of fresh incentives from the UK government for landowners to grow more trees, the trade body says these don't go far enough and fail to promote the benefits of planting them to boost timber supplies. ‘Not only are we facing a carbon crisis now, but we will also be facing a future construction crisis because of a failure to plant trees to produce wood，’said Stuart Goodall, chief executive of Confor.”正值英国政府出台新的激励措 施，鼓励土地所有者种植更多树木之际，该行业组织表示，这些措施力度不够，未能宣传种植树木以增加 木材供应的好处。“我们不仅现在面临碳危机，而且我们还将面临未来的建筑危机，因为我们无法种树来 生产木材。”康福首席执行官斯图尔特•古德说。由此可知，根据Confor 所说，英国政府的新激励措施 很难解决建筑危机，故选A。B项“被认为是在错误的时间出现”、C项“似乎会误导土地所有者”、D 项“实施起来代价太大”在原文中均未提及，故均排除。",
      method: "细节事实题" },
    { id: 'en2024_q31', year: 2024, subject: "英语（二）", section: "细节事实题", number: 31,
      passage: "One of the biggest challenges in keeping unsafe aging drivers off the road is convincing them that ifs time to turn over the keys. \"It's a complete life-changer” when someone stops- or is forced to stop- driving, said former risk manager Anne M. Menke. “The American Medical Association advises physicians that 'in situations where clear evidence of substantial driving impairment implies a strong threat to patient and public safety, and where the physician's advice to discontinue driving privileges is ignored, it is desirable and ethical to notify the Department of Motor Vehicles,9,9 Menke wrote. \"Some states require physicians to report, others allow but do not mandate reports, while a few consider a report a breach of confidentiality. There could be liability and penalties if a physician does not act in accordance with state laws on reporting and confidentiality,9, she counseled. Part of the problem in keeping older drivers safe is that the difficulties are addressed piecemeal by different professions with different focuses, including gerontologists, highway administration officials, automotive engineers and others, said gerontologist Elizabeth Dugan. \"There's not a National Institute of Older Driver Studies J she said. \"We need better evidence on what makes drivers unsafe^^ and what can help, said Dugan. One thing that does seem to work is requiring drivers to report in person for license renewal. Mandatory in-person renewal was associated with a 31 per cent reduction in fatal crashes involving drivers 85 or older, according to one study. Passing vision tests also produced a similar decline in fatal crashes for those drivers, although there appeared to be no benefit from combining the two. Many older drivers don't see eye doctors or can't afford to. Primary care providers have their hands full and may not be able to follow through with patients who have trouble driving because they can't turn their heads or remember where they are going—or have gotten shorter and haven't changed their seat settings sufficiently to reach car pedals easily. As long as there are other cars on the roads, self-driving cars won't solve the problems of crashes, said Dugan. Avoiding dangers posed by all those human drivers would require too many algorithms, she said. But we need to do more to improve safety, said Dugan. utIf we're going to have 100-year lives, we need cars that a 90-year- old can drive comfortably.99 2024-8",
      stem: "According to Paragraph 1, keeping unsafe aging drivers off the road",
      options: ["is a new safety measure","has become a disputed issue","can be a tough task to complete","will be beneficial to their health"], answer: 2,
      analysis: "根据题干关键词 Paragraph 1定位到第一段第一句 “One of the biggest challenges in keeping unsafe aging drivers off the road is convincing them that it is time to turn over the keys”，让不安全的 老年司机远离道路的最大挑战之一是说服他们是时候交出钥匙了。由此可知，让不安全的老年司机远离道 路是一项很难完成的任务，故选C。A项“是一个新的安全措施”、B项“已成为一个有争议的问题” D项“将有益于他们的健康”在原文中均未提及，故均排除。",
      method: "细节事实题" },
    { id: 'en2024_q32', year: 2024, subject: "英语（二）", section: "细节事实题", number: 32,
      passage: "One of the biggest challenges in keeping unsafe aging drivers off the road is convincing them that ifs time to turn over the keys. \"It's a complete life-changer” when someone stops- or is forced to stop- driving, said former risk manager Anne M. Menke. “The American Medical Association advises physicians that 'in situations where clear evidence of substantial driving impairment implies a strong threat to patient and public safety, and where the physician's advice to discontinue driving privileges is ignored, it is desirable and ethical to notify the Department of Motor Vehicles,9,9 Menke wrote. \"Some states require physicians to report, others allow but do not mandate reports, while a few consider a report a breach of confidentiality. There could be liability and penalties if a physician does not act in accordance with state laws on reporting and confidentiality,9, she counseled. Part of the problem in keeping older drivers safe is that the difficulties are addressed piecemeal by different professions with different focuses, including gerontologists, highway administration officials, automotive engineers and others, said gerontologist Elizabeth Dugan. \"There's not a National Institute of Older Driver Studies J she said. \"We need better evidence on what makes drivers unsafe^^ and what can help, said Dugan. One thing that does seem to work is requiring drivers to report in person for license renewal. Mandatory in-person renewal was associated with a 31 per cent reduction in fatal crashes involving drivers 85 or older, according to one study. Passing vision tests also produced a similar decline in fatal crashes for those drivers, although there appeared to be no benefit from combining the two. Many older drivers don't see eye doctors or can't afford to. Primary care providers have their hands full and may not be able to follow through with patients who have trouble driving because they can't turn their heads or remember where they are going—or have gotten shorter and haven't changed their seat settings sufficiently to reach car pedals easily. As long as there are other cars on the roads, self-driving cars won't solve the problems of crashes, said Dugan. Avoiding dangers posed by all those human drivers would require too many algorithms, she said. But we need to do more to improve safety, said Dugan. utIf we're going to have 100-year lives, we need cars that a 90-year- old can drive comfortably.99 2024-8",
      stem: "The American Medical Association's a d v i c e .",
      options: ["has won support from drivers","is generally considered unrealistic","is widely dismissed as unnecessary","has met with different responses"], answer: 3,
      analysis: "根据题干关键词 The American Medical Association's advice 定位到第二段第二句 “Some states require physicians to report, others allow but do not mandate reports, while a few consider a report breach of confidentiality” ”，一些州要求医生报告，另一些州允许但不强制报告，还有一些州认为报告违反了保密规定。 由此可知，美国医学协会的建议得到了不同的回应，故选D。A项“赢得了司机的支持”、B项“通常被 认为是不现实的”、C项“被广泛认为是不必要的” 在原文中均未提及，故均排除。",
      method: "细节事实题" },
    { id: 'en2025_q21', year: 2025, subject: "英语（二）", section: "细节事实题", number: 21,
      passage: "U.S. customers historically tipped the people they assumed were earning most of their income via tips, such as restaurant serves earning less than the minimum wage. In the early 2010s, a wide range of business standard processing purchases with iPads and other digital payment systems. These system often prompted customers to tip for services that were not previously tipped. Today's tip requests are often connected to the salary and service norms that used to determine when and how people tip. Customers in the past merely always pay the tips after receiving a service， such as at the conclusion of a restaurant meal after getting a haircut or once a pizza was delivered. That timing could reward high-quality service and give worthless an incentive to provide it. It's becoming more common for tips to be requested beforehand. And new tipping technology may even automatically add tips. The prevalence of digital payment devices has made it easier to ask customers for a tip. That helps explain why tip requests are creeping into new kinds of services. Customers now routinely see menus of suggested default options—often well above 20% of what they owe. The amounts have risen from 10% or less in the 1950s to 15% around the year 2000 to 20% or higher today. This increase is sometimes called tipflation—the expectation of ever-higher tip amounts. Tipping has always been a vital source of income for workers in historically tipped services, like restaurants, where the tipped minimum wage can be as low as US $ 2.13 an hour. Tip creep and tipflation are now further supplementing the income of many low-wage service workers. Notably, tipping primarily benefits some of these workers such as cooks and dishwashers, so ensure that all employees were paid fair wages. Some restaurants banned tipping and increased prices, but this movement towards no-tipping services has largely fizzled out. So to increase employee wages without raising prices, more employers are succumbing to temptations of tip creep and tipflation. However, many customers are frustrated because they feel they are being asked for too high of a tip too often. And, as our research emphasizes tipping now seems to be more coercive, less generous, and often completely disassociated from service quality.",
      stem: "According to Paragraph 1, the practice of tipping in the U.S. _",
      options: ["was regarded as a sign of generosity","was considered essential for waiters","was a way of rewarding diligence","was optional in most businesses"], answer: 1,
      analysis: "根据题干关键词 the practice of tipping 定位到文中第一段第一句 “U.S. customers historically tipped the people they assumed were earning most of their income via tips, such as restaurant serves earning less than the minimum wage.”美国顾客历来会给那些他们认为大部分收人依靠小费的人付小费，比 如那些收人低于最低工资标准的餐厅服务员。由此可知，小费对于服务员这类群体来说是很重要的收人来 源，故选B。A项“被认为是慷慨的象征” 、C项“是一种奖励勤奋的方式”、D项“在大多数企业中是 可选的”在原文中均未提及，故均排除。",
      method: "细节事实题" },
    { id: 'en2025_q22', year: 2025, subject: "英语（二）", section: "细节事实题", number: 22,
      passage: "U.S. customers historically tipped the people they assumed were earning most of their income via tips, such as restaurant serves earning less than the minimum wage. In the early 2010s, a wide range of business standard processing purchases with iPads and other digital payment systems. These system often prompted customers to tip for services that were not previously tipped. Today's tip requests are often connected to the salary and service norms that used to determine when and how people tip. Customers in the past merely always pay the tips after receiving a service， such as at the conclusion of a restaurant meal after getting a haircut or once a pizza was delivered. That timing could reward high-quality service and give worthless an incentive to provide it. It's becoming more common for tips to be requested beforehand. And new tipping technology may even automatically add tips. The prevalence of digital payment devices has made it easier to ask customers for a tip. That helps explain why tip requests are creeping into new kinds of services. Customers now routinely see menus of suggested default options—often well above 20% of what they owe. The amounts have risen from 10% or less in the 1950s to 15% around the year 2000 to 20% or higher today. This increase is sometimes called tipflation—the expectation of ever-higher tip amounts. Tipping has always been a vital source of income for workers in historically tipped services, like restaurants, where the tipped minimum wage can be as low as US $ 2.13 an hour. Tip creep and tipflation are now further supplementing the income of many low-wage service workers. Notably, tipping primarily benefits some of these workers such as cooks and dishwashers, so ensure that all employees were paid fair wages. Some restaurants banned tipping and increased prices, but this movement towards no-tipping services has largely fizzled out. So to increase employee wages without raising prices, more employers are succumbing to temptations of tip creep and tipflation. However, many customers are frustrated because they feel they are being asked for too high of a tip too often. And, as our research emphasizes tipping now seems to be more coercive, less generous, and often completely disassociated from service quality.",
      stem: "Compared with tips in the past, today's tips",
      options: ["are paid much less frequently","are less often requested in advance","have less to do with service quality","contribute less to workers’ income"], answer: 2,
      analysis: "根据题千关键词 today’s tips 定位到文中第二段第一、二句 “Today’s tip requests are often connected to the salary and service norms that used to determine when and how people tip. Customers in the past merely always pay the tips after receiving a service.”如今的小费请求通常与过去用来决定人们何时以及 如何给小费的薪资及服务规范相关联。过去，顾客总是在接受服务之后才支付小费。结合文章最后一句提 到如今的小费似乎更具强制性，少了慷慨之意，并且往往与服务质量完全脱节了。由此可知，与过去相比， 现在的小费与服务质量关联更少了，故选C。A项“支付的频率要低得多”、B项“不常被提前要求”、 D项“对工人收人的贡献更少”在原文中均未提及，故均排除。",
      method: "细节事实题" },
    { id: 'en2025_q26', year: 2025, subject: "英语（二）", section: "细节事实题", number: 26,
      passage: "When it was established, the National Health Service （NHS） was visionary: offering high-quality， tinely care to meet the dominant needs of the population it served. Nearly 75 years on, with the UK facing very different health challenges, it is clear that the model is out of date. From the life expectancy to cancer and infant mortality rates, we are lagging behind many of our peers. With more than 6.8 million on waitlists, healthcare is becoming increasingly inaccessible for those who cannot opt to pay for private treatment; and the cost of providing healthcare is increasingly squeezing our investment in other public services. As demand for health care continues to grow, pressures on the workforce—which is already near breaking point—will only become more acute. Many of the answers to the crisis in the health and care are well rehearsed. We need to be much better at reducing and diverting demand on health services, rather than simply managing it. Much more needs to be invested in communities and primary care to reduce our reliance on hospitals. And capacity in social care needs to be greater, to support the growing number of people living with long-term conditions. Yet despite two decades of strategies and number of major health reforms, we have failed to make meaningful progress on any of these aims. That is why the Reform think tank is launching a new programme of work entitled \"Reimagining health”， supported by ten former health ministers. Together, we are calling for a much more open and honest conversation about the future of health in the UK, and on “'urgent rethink\"of the hospital-centric model we retain. This must begin with the question of how we maximise the health of the nation, rather than “fix” the NHIS. It is estimated, for example, that healthcare accounts for only about 20% of health outcomes. Much more important are the places we live, work and socialise—yet there is no clear cross-government strategy for improving these social determinants of health. Worse, when policies like the national obesity strategy are scrapped, taxpayers are left with the hefty price tag of treating the illnesses, like diabetes, that result. Refor wants to ask how power and resources should be distributed in our health system. What health functions should remain at the centre, and what should be given to local leaders, often responsible for services that create health, and with a much better understanding of the needs of their populations？",
      stem: "According to the first two paragraphs, the NHS",
      options: ["is troubled by funding deficiencies","can hardly satisfy people's needs","can barely retain its current employees","is rivalled by private medical services"], answer: 1,
      analysis: "根据题干关键词 the frst two paragraphs 定位到文中第一段最后一句 “with the UK facing very different health challenges, it is clear that the model is out of date.” 和第二段第二句 “healthcare is becoming increasingly inaccessible for those who cannot opt to pay for private treatment.”英国面临着截然不同 的健康挑战，显然这一模式已经过时了。对于那些无力选择自费接受私人治疗的人来说，医疗服务正变得 越来越难以获得。由此可知，NHS 很难满足人们的需求，故选B。A项“被资金不足所困扰”、C项“几 乎不能留住现有的员工” 、D项“与之竞争的是私人医疗服务”在原文中均未提及，故均排除。",
      method: "细节事实题" },
    { id: 'en2025_q27', year: 2025, subject: "英语（二）", section: "细节事实题", number: 27,
      passage: "When it was established, the National Health Service （NHS） was visionary: offering high-quality， tinely care to meet the dominant needs of the population it served. Nearly 75 years on, with the UK facing very different health challenges, it is clear that the model is out of date. From the life expectancy to cancer and infant mortality rates, we are lagging behind many of our peers. With more than 6.8 million on waitlists, healthcare is becoming increasingly inaccessible for those who cannot opt to pay for private treatment; and the cost of providing healthcare is increasingly squeezing our investment in other public services. As demand for health care continues to grow, pressures on the workforce—which is already near breaking point—will only become more acute. Many of the answers to the crisis in the health and care are well rehearsed. We need to be much better at reducing and diverting demand on health services, rather than simply managing it. Much more needs to be invested in communities and primary care to reduce our reliance on hospitals. And capacity in social care needs to be greater, to support the growing number of people living with long-term conditions. Yet despite two decades of strategies and number of major health reforms, we have failed to make meaningful progress on any of these aims. That is why the Reform think tank is launching a new programme of work entitled \"Reimagining health”， supported by ten former health ministers. Together, we are calling for a much more open and honest conversation about the future of health in the UK, and on “'urgent rethink\"of the hospital-centric model we retain. This must begin with the question of how we maximise the health of the nation, rather than “fix” the NHIS. It is estimated, for example, that healthcare accounts for only about 20% of health outcomes. Much more important are the places we live, work and socialise—yet there is no clear cross-government strategy for improving these social determinants of health. Worse, when policies like the national obesity strategy are scrapped, taxpayers are left with the hefty price tag of treating the illnesses, like diabetes, that result. Refor wants to ask how power and resources should be distributed in our health system. What health functions should remain at the centre, and what should be given to local leaders, often responsible for services that create health, and with a much better understanding of the needs of their populations？",
      stem: "One answer to the crisis in health and care is to__",
      options: ["boost the efficiency of hospitals","lighten the burden on social care","increase resources for primary care","reduce the pressure on communities"], answer: 2,
      analysis: "根据题干关键词 answer to the crisis 定位到文中第三段第三句 “Much more needs to be invested in communities and primary care to reduce our reliance on hospitals”需要加大对社区和初级医疗保健 的投人，以减少我们对医院的依赖。由此可知，需要增加初级医疗保健的资源，故选C。A项“提高医院效率”、 B项“减轻社会关怀的负担”、D项“减少社区的压力”在原文中均未提及，故均排除。",
      method: "细节事实题" },
    { id: 'en2025_q31', year: 2025, subject: "英语（二）", section: "细节事实题", number: 31,
      passage: "Heat action plans, or HAPs, have been proliferating in India in the past few years. In general, an HAP spells out when and how offhicials should issue heat warnings and alert hospitals and other institutions. Nagpur’s plan, for instance, calls for hospitals to set aside “cold wards” in the summer for treating heatstroke patients, and advises builders to give construction laborers a break from work on very hot days. But implementation of existing HAPs has been uneven, according to a report from the center for Policy Research. Many lack adequate funding, it found. And their triggering thresholds often are not customized to the local climate. In some areas, high daytime temperatures alone might serve as an adequate trigger for alerts. But in other places, nighttime temperatures or humidity might be as important a gauge of risk as daytime highs. Mumbai’s April heat stroke deaths highlighted the need for more nuanced and localized warnings， researchers say. That day's high temperature of roughly 36°C was 1°C shy of the heat wave alert threshold for coastal cities set by national meteorological authorities. But the effects of the heat were amplified by humidity—an often neglected factor in heat alert systems—and the lack of shade at the late-morning outdoor ceremony. To help improve HAPs, urban planner Kotharkar’'s team is working on a model plan that outlines best practices and could be adapted to local conditions. Among other things, she says, all cities should create a vulnerability map to help focus responses on the populations most at risk. Such mapping doesn't need to be complex, Kotharkar says. “A usefiul map can be created by looking at even a few key parameters.\" For example, neighborhoods with a large elderly population or informal dwellings that cope poorly with heat could get special warnings or be bolstered with cooling centers. The Nagpur project has already created a risk and vulnerability map, which enabled Kotharkar to tell officials which neighborhoods to focus on in the event of a heat wave this summer. HAPs shouldn'tjust include short-term emergency responses, researchers say, but also recommend medium- to long-tern measures that could make communities cooler. In Nagpur, for example, Kotharkar's team has been able to advise city officials about where to plant trees to provide shade. HAPs could also guide efforts to retrofit homes or modify building regulations. “Reducing deaths in an emergency is good target to have, but it’s the lowest target，” says Climate researchers Chandni Singh.",
      stem: "According to Paragraph 1, Nagpur's plan proposes measures to__",
      options: ["tackle extreme weather","ensure construction quality","monitor emergency warnings","address excessive workloads"], answer: 0,
      analysis: "根据题干关键词 Paragraph 1，Nagpur's plan 定位到文中第一段最后一句 “Nagpur's plan, for instance, calls for hospitals to set aside ‘cold wards’ in the summer for treating heatstroke patients, and advises builders to give construction laborers a break from work on very hot days.”例如，那格浦尔市的计划要 求医院在夏季预留“凉爽病房” ，用于救治中暑患者，还建议建筑商在酷热天气让建筑工人停工休息。由 此可知，该计划是为了应对极端天气，故选A。B项“保证建筑质量”、C项“监视紧急警报”、D项“解 决过度的工作负荷”在原文中均未提及，故均排除。",
      method: "细节事实题" },
    { id: 'en2025_q32', year: 2025, subject: "英语（二）", section: "细节事实题", number: 32,
      passage: "Heat action plans, or HAPs, have been proliferating in India in the past few years. In general, an HAP spells out when and how offhicials should issue heat warnings and alert hospitals and other institutions. Nagpur’s plan, for instance, calls for hospitals to set aside “cold wards” in the summer for treating heatstroke patients, and advises builders to give construction laborers a break from work on very hot days. But implementation of existing HAPs has been uneven, according to a report from the center for Policy Research. Many lack adequate funding, it found. And their triggering thresholds often are not customized to the local climate. In some areas, high daytime temperatures alone might serve as an adequate trigger for alerts. But in other places, nighttime temperatures or humidity might be as important a gauge of risk as daytime highs. Mumbai’s April heat stroke deaths highlighted the need for more nuanced and localized warnings， researchers say. That day's high temperature of roughly 36°C was 1°C shy of the heat wave alert threshold for coastal cities set by national meteorological authorities. But the effects of the heat were amplified by humidity—an often neglected factor in heat alert systems—and the lack of shade at the late-morning outdoor ceremony. To help improve HAPs, urban planner Kotharkar’'s team is working on a model plan that outlines best practices and could be adapted to local conditions. Among other things, she says, all cities should create a vulnerability map to help focus responses on the populations most at risk. Such mapping doesn't need to be complex, Kotharkar says. “A usefiul map can be created by looking at even a few key parameters.\" For example, neighborhoods with a large elderly population or informal dwellings that cope poorly with heat could get special warnings or be bolstered with cooling centers. The Nagpur project has already created a risk and vulnerability map, which enabled Kotharkar to tell officials which neighborhoods to focus on in the event of a heat wave this summer. HAPs shouldn'tjust include short-term emergency responses, researchers say, but also recommend medium- to long-tern measures that could make communities cooler. In Nagpur, for example, Kotharkar's team has been able to advise city officials about where to plant trees to provide shade. HAPs could also guide efforts to retrofit homes or modify building regulations. “Reducing deaths in an emergency is good target to have, but it’s the lowest target，” says Climate researchers Chandni Singh.",
      stem: "One problem with existing HAPs is that they_",
      options: ["prove too costly to be implemented","lack localized alert-issuing criteria","give delayed responses to heat waves","keep hospitals under great pressure"], answer: 1,
      analysis: "根据题干关键词 problem with existing HAPs 定位到文中第二段第二、三句 “Many lack adequate funding, it found. And their triggering thresholds often are not customized to the local climate.\" 报 告发现，许多计划缺乏充足的资金支持。而且它们的触发阈值往往没有根据当地气候进行定制。由此可知， 该计划缺乏本地化的警报发布标准，故选B。A项“证明太昂贵而无法实施”、C项“对热浪有延迟反应”、 D项“使医院承受巨大压力”在原文中均未提及，故均排除。",
      method: "细节事实题" },
    { id: 'en2026_q21', year: 2026, subject: "英语（二）", section: "细节事实题", number: 21,
      passage: "Ask people about public libraries and a certain image springs to mind: dusty, old-fashioned, the sort of place you enjoyed as a child but, rather like a British seaside town, would you go there now? And anyway — aren't they all closing？ The reality is startlingly different, as I discovered when the culture department commissioned me to conduct an independent review of English public libraries, published yesterday. As I visited libraries up and down the country, I was surprised to learn there are more than twice the number of libraries （2,892） as there are branches of McDonald's. Enter any one of them and you will find a hive of activity. While books are, and should always be, at the heart of any library, a multitude of other services are offered: employment advice, language classes or digital access and support. There are libraries with business and intellectual property centres, which can help business owners and entrepreneurs, Many have nurses on site to carry out basic health checks, with a link to the GP’s surgery. There are libraries where young people can borrow a Fifa-standard football free. In return for all of this, you'll be asked for precisely nothing. There will be no charge and you will never be asked to justify or explain yourself, you will simply be welcomed in, offered help if you need it and left alone if you do not. There is no other institution, public or private, that can say the same. Yet still our libraries are often overlooked and underappreciated. There is an overall decline in visits and many are struggling as local authorities come under continued financial pressure. The number of libraries that have closed since 2010 is disputed. An annual survey by the Chartered Institute of Public Finance and Accountancy puts it at nearly 800 across the UK; official statistics held by the Arts Council record 230 in England. It is, of course, 230 libraries too many. So if we are to protect our libraries for future generations, we must raise awareness of them and the work they do. The review recommends a national branding campaign to give libraries a stronger physical presence, the reintroduction of a scheme to enable members to use their card in any library in the country, and automatic memberships for children. If we don't use them, we will end up losing them. And for those who haven't been to a library for some time, they may be surprised by what they find.",
      stem: "What was the author commissioned to do about English public libraries？",
      options: ["Document their valuable traditions.","Make a plan for their expansions.","Obtain reader opinions on them.","Look into their current situation."], answer: 3,
      analysis: "根据题干关键词 commissioned to do 定位到文中第二段第一句 “The reality is startlingly different, as I discovered when the culture department commissioned me to conduct an independent review of 国公共图书馆独立评估后发现的—该评估报告已于昨日发布。由此可知，文化部委托作者对英格兰公共 建计划”、C项“收集读者对它们的看法”在原文均未提及，故排除。因此选D。",
      method: "细节事实题" },
    { id: 'en2026_q22', year: 2026, subject: "英语（二）", section: "细节事实题", number: 22,
      passage: "Ask people about public libraries and a certain image springs to mind: dusty, old-fashioned, the sort of place you enjoyed as a child but, rather like a British seaside town, would you go there now? And anyway — aren't they all closing？ The reality is startlingly different, as I discovered when the culture department commissioned me to conduct an independent review of English public libraries, published yesterday. As I visited libraries up and down the country, I was surprised to learn there are more than twice the number of libraries （2,892） as there are branches of McDonald's. Enter any one of them and you will find a hive of activity. While books are, and should always be, at the heart of any library, a multitude of other services are offered: employment advice, language classes or digital access and support. There are libraries with business and intellectual property centres, which can help business owners and entrepreneurs, Many have nurses on site to carry out basic health checks, with a link to the GP’s surgery. There are libraries where young people can borrow a Fifa-standard football free. In return for all of this, you'll be asked for precisely nothing. There will be no charge and you will never be asked to justify or explain yourself, you will simply be welcomed in, offered help if you need it and left alone if you do not. There is no other institution, public or private, that can say the same. Yet still our libraries are often overlooked and underappreciated. There is an overall decline in visits and many are struggling as local authorities come under continued financial pressure. The number of libraries that have closed since 2010 is disputed. An annual survey by the Chartered Institute of Public Finance and Accountancy puts it at nearly 800 across the UK; official statistics held by the Arts Council record 230 in England. It is, of course, 230 libraries too many. So if we are to protect our libraries for future generations, we must raise awareness of them and the work they do. The review recommends a national branding campaign to give libraries a stronger physical presence, the reintroduction of a scheme to enable members to use their card in any library in the country, and automatic memberships for children. If we don't use them, we will end up losing them. And for those who haven't been to a library for some time, they may be surprised by what they find.",
      stem: "According to Paragraphs 3 & 4, the author finds that libraries",
      options: ["boast desirable book collections","keep detailed visitor records","perform diversified functions","attract mostly young readers"], answer: 2,
      analysis: "根据题干关键词 Paragraphs 3 &4 定位到这两段内容。第三段提到图书馆除书籍外， 还提供就业咨询、语言课程、数字服务等，第四段提到部分图书馆设有商业产权中心、提供基础体检、免 费出借足球等服务，这些均体现图书馆功能的多样化。A 项“拥有优质的藏书”并非两段核心；B项“保 留详细的访客记录”、D项“主要吸引青少年读者”在原文均未提及，故排除。因此选C。",
      method: "细节事实题" },
    { id: 'en2026_q26', year: 2026, subject: "英语（二）", section: "细节事实题", number: 26,
      passage: "According to our research, around one in five workers in the UK talk to Al like a friend, looking for guidance on personal and professional problems. Our data shows that engaging with Al like this can leave us feeling heard and less isolated. But, with this newfound connection, many of us share sensitive， sometimes highly confidential information, even though over a third of people don't realise that AI platforms may not be very good at keeping our secrets...secret. For businesses, the implications are worrying. Consider Microsoft Copilot for example. It grants Microsoft broad rights to the data inputted or outputted by any user — rights to use this data in any way it sees fit, it can even share it with third parties. This means that any sensitive information could potentially be exposed to the world. Employers are taking note and taking action. According to our research, 25% have decided to cither outright ban Al or regulate its use within their organisations. But even with these policies in place, some employees choose to break the rules. They have their reasons — around 63% of them report that using Al increases their productivity, and some even feel Al offers more help than their human colleagues. The situation presents a delicate balance between leveraging Al for its productivity gains and risking confidential data exposure. Employers need to manage Al tools with the same level of care as any other form of data sharing or storage. There's also a knowledge gap that needs to be addressed— 40% of individuals surveyed are unsure about who retains ownership over the content produced by Al. By instilling best practices in Al engagement and creating policies that evolve with the technology， businesses can positively shift the Al landscape. With AI's potential to simplify our professional lives, do the admin and enhance the work experience, it's up to us to navigate its usage cautiously so it supports us without compromising our privacy. There's no need to back away from progress, as long as we're equipped with the knowledge and tools to make sure Al remains a friend. And this is where the challenge lies. There are so many products out there, being promoted with huge advertising and marketing budgets, that it's easy to fall victim. But by building a culture of digital responsibility within our businesses, we can create a future where Al can help us without spilling the beans.",
      stem: "According to Paragraph l, workers' engagement with Al can",
      options: ["facilitate their career progress","give them emotional support","help maintain their motivation","improve workplace communication"], answer: 1,
      analysis: "根据题干关键词 Paragraph 1定位到文中第一段第二句 “Our data shows that engaging with Al like this can leave us feeling heard and less isolated.”我们的数据显示，像这样与人工智能互动会让我 们感觉被倾听，也没那么孤独了。“感觉被倾听、没那么孤独”属于情感层面的支持，故选B。A项“促 进他们的职业发展”、C项“帮助维持他们的动力”、D项“改善职场沟通”在原文中均未提及，故均排除。",
      method: "细节事实题" },
    { id: 'en2026_q27', year: 2026, subject: "英语（二）", section: "细节事实题", number: 27,
      passage: "According to our research, around one in five workers in the UK talk to Al like a friend, looking for guidance on personal and professional problems. Our data shows that engaging with Al like this can leave us feeling heard and less isolated. But, with this newfound connection, many of us share sensitive， sometimes highly confidential information, even though over a third of people don't realise that AI platforms may not be very good at keeping our secrets...secret. For businesses, the implications are worrying. Consider Microsoft Copilot for example. It grants Microsoft broad rights to the data inputted or outputted by any user — rights to use this data in any way it sees fit, it can even share it with third parties. This means that any sensitive information could potentially be exposed to the world. Employers are taking note and taking action. According to our research, 25% have decided to cither outright ban Al or regulate its use within their organisations. But even with these policies in place, some employees choose to break the rules. They have their reasons — around 63% of them report that using Al increases their productivity, and some even feel Al offers more help than their human colleagues. The situation presents a delicate balance between leveraging Al for its productivity gains and risking confidential data exposure. Employers need to manage Al tools with the same level of care as any other form of data sharing or storage. There's also a knowledge gap that needs to be addressed— 40% of individuals surveyed are unsure about who retains ownership over the content produced by Al. By instilling best practices in Al engagement and creating policies that evolve with the technology， businesses can positively shift the Al landscape. With AI's potential to simplify our professional lives, do the admin and enhance the work experience, it's up to us to navigate its usage cautiously so it supports us without compromising our privacy. There's no need to back away from progress, as long as we're equipped with the knowledge and tools to make sure Al remains a friend. And this is where the challenge lies. There are so many products out there, being promoted with huge advertising and marketing budgets, that it's easy to fall victim. But by building a culture of digital responsibility within our businesses, we can create a future where Al can help us without spilling the beans.",
      stem: "Microsoft Copilot is cited to show that the use of Al may_",
      options: ["pose a threat to businesses","gencrate unnecessary data","promote business cooperation","encourage information sharing"], answer: 0,
      analysis: "根据题干关键词 Microsoft Copilot 定位到文中第二段。该段开头提到，对企业而言， 其影响令人担忧。随后又提到，以微软 Copilot 为例：它赋子微软对用户输入或输出数据的广泛权利一 可以按照自身意愿任意使用这些数据，甚至能与第三方共享。这意味着任何敏感信息都可能暴露给全世界。 由此可知，敏感信息泄露会对企业造成风险，即人工智能的使用对企业构成威胁，故选A。B项“生成不 必要的数据”、C项“促进商业合作”、D项“鼓励信息共享”在原文中均未提及，故均排除。",
      method: "细节事实题" },
    { id: 'en2026_q31', year: 2026, subject: "英语（二）", section: "细节事实题", number: 31,
      passage: "Since the 2008 launch of the high-speed rail network between Rome and Milan, trains have become the preferred means of travel across Italy for locals and tourists alike. Fast trains can cover the 500km between the two cities in three hours. The network also connects Naples, Bologna, Florence and Turin. In many cases, it is the best option — in terms of travel time and cost — for both leisure and business travellers. This is why the recent severe delays caused by numerous maintenance wotks have thrown the rail industry into chaos at a time when most people head on holiday, which matters for business in a country Where tourism accounts for 10 per cent of GDP. Disruptions have become increasingly frequent with train delays now a fixture in Italian media coverage. Ferrovie dello Stato Italiane, the publicly controlled group that owns train operator Trenitalia and the national train network RFI, said 23 per cent of high-speed trains it operated were late in 2023. The huge improvements in Italy’s obsolete infrastructure partly explained the disruption, said Ferrovie. RFI, the network operator, is the single largest European recovery fund beneficiary with planned investments of €24bn by 2026. Ferrovie will invest a total of €124bn in infrastructure over the next 10 years. But lack of capacity is another problem. Transport economist Andrea Giuricin said the planned investments would bring improvements but disruptions in the meantime were inevitable. “We have a mixed system, there is no spare capacity and as soon as there's a hiccup on the line, the situation becomes highly complex，” he said. A mixed system means that high-speed trains must travel on the regular tracks on certain routes or when passing through large cities. If there's congestion oI, for example, a local train breaks down, the entire high-speed network is affected. One of the most important changes the upgrades will bring is the segregation of the high-speed line from the regular one in certain urban centres through the construction of underground rail links. Improvements will also come from the high-density technology and satellite signalling that RFI has been investing in for years, say experts. It will allow for a reduction of the distance between highspeed trains travelling on the same line at any given time, which should mean a significant increase in capacity and traffic fluidity, according to Giuricin.",
      stem: "According to the first two paragraphs, the high-speed rail network in Italy",
      options: ["is seen by tourists as outdated","is a popular option for travelling","is inadequately utilised by locals","is an example of good maintenance"], answer: 1,
      analysis: "根据题干关键词 the high-speed rail network 定位到文中第一段第一句 “Since the 2008 launch of the high-speed rail network between Rome and Milan, trains have become the preferred means of travel across Italy for locals and tourists alike.”自2008年罗马与米兰之间的高铁网络开通以来，火车已成意大 利本地人和游客首选的出行方式。该句直接表明意大利高铁是受欢迎的出行选择，故选B。A项“被游客 认为是过时的”、C项“未被本地人充分利用”、D项“是良好维护的范例”在原文中均未提及，故均排除。",
      method: "细节事实题" },
    { id: 'en2026_q32', year: 2026, subject: "英语（二）", section: "例证目的题", number: 32,
      passage: "Since the 2008 launch of the high-speed rail network between Rome and Milan, trains have become the preferred means of travel across Italy for locals and tourists alike. Fast trains can cover the 500km between the two cities in three hours. The network also connects Naples, Bologna, Florence and Turin. In many cases, it is the best option — in terms of travel time and cost — for both leisure and business travellers. This is why the recent severe delays caused by numerous maintenance wotks have thrown the rail industry into chaos at a time when most people head on holiday, which matters for business in a country Where tourism accounts for 10 per cent of GDP. Disruptions have become increasingly frequent with train delays now a fixture in Italian media coverage. Ferrovie dello Stato Italiane, the publicly controlled group that owns train operator Trenitalia and the national train network RFI, said 23 per cent of high-speed trains it operated were late in 2023. The huge improvements in Italy’s obsolete infrastructure partly explained the disruption, said Ferrovie. RFI, the network operator, is the single largest European recovery fund beneficiary with planned investments of €24bn by 2026. Ferrovie will invest a total of €124bn in infrastructure over the next 10 years. But lack of capacity is another problem. Transport economist Andrea Giuricin said the planned investments would bring improvements but disruptions in the meantime were inevitable. “We have a mixed system, there is no spare capacity and as soon as there's a hiccup on the line, the situation becomes highly complex，” he said. A mixed system means that high-speed trains must travel on the regular tracks on certain routes or when passing through large cities. If there's congestion oI, for example, a local train breaks down, the entire high-speed network is affected. One of the most important changes the upgrades will bring is the segregation of the high-speed line from the regular one in certain urban centres through the construction of underground rail links. Improvements will also come from the high-density technology and satellite signalling that RFI has been investing in for years, say experts. It will allow for a reduction of the distance between highspeed trains travelling on the same line at any given time, which should mean a significant increase in capacity and traffic fluidity, according to Giuricin.",
      stem: "Ferrovie is quoted in Paragraph 3 to show",
      options: ["the common occurrence of train delays","the value of the Italian train network","the wide media coverage of trains","the high efficiency of Trenitalia"], answer: 0,
      analysis: "根据题干关键词 Ferrovie is quoted in Paragraph 3 定位到文中第三段第二句 “Ferrovie dello Stato Italiane..said 23 per cent of high-speed trains it operated were late in 2023.”意大利国家铁路公司（这 是一家国有控股集团，旗下拥有列车运营商意大利铁路公司与全国铁路网运营商 RFI）表示，2023年其运 营的高铁中，有23%出现了延误情况。该数据是为了佐证前文提到的延误愈发常见，故选A。B项“意大 利铁路网络的价值”、C项“火车相关的媒体报道覆盖面广”、D项“意大利国家铁路公司的高效率”在 原文中均未提及，故均排除。",
      method: "例证目的题" },
  ];

  private builtInWords: WordItem[] = [
    { word: 'tolerant', meaning: '宽容的、容忍的', phonetic: '/ˈtɒlərənt/', reason: '作者专门写文章讨论，通常不会「宽容放过」，态度题中多为干扰项', state: 3 },
    { word: 'contemptuous', meaning: '轻蔑的、瞧不起的', phonetic: '/kənˈtemptʃuəs/', reason: '瞧不起研究对象属于态度失度，通常可直接排除', state: 3 },
    { word: 'indifferent', meaning: '漠不关心的', phonetic: '/ɪnˈdɪfrənt/', reason: '作者有明确写作立场，不可能是无所谓', state: 3 },
    { word: 'biased', meaning: '有偏见的、偏袒的', phonetic: '/ˈbaɪəst/', reason: '说作者有偏见等于否定整篇文章，需谨慎', state: 3 }
  ];

  aboutToAppear(): void {
    const app = getContext(this) as common.UIAbilityContext;
    this.store.init(app, 'yanzhenlu_data').then(() => {
      this.store.load(this.K_STATE, '').then((raw: string) => {
        try {
          if (raw.length > 0) {
            const s = JSON.parse(raw) as StudyState;
            this.yearDone = s.yearDone.length === 12 ? s.yearDone : this.yearDone;
            this.answered = s.answers;
            this.correct = s.correct;
            this.writingText = s.writing;
            this.translationText = s.translation;
            this.words = s.words;
            this.yearExamCorrect = s.examCorrect === undefined ? [] : s.examCorrect;
            this.yearExamTotal = s.examTotal === undefined ? [] : s.examTotal;
            this.wrongIds = s.wrongIds === undefined ? [] : s.wrongIds;
          }
        } catch (e) {}
        // 不再内置学习记录：单词本初始为空，内置词只作为参考表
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
    this.stopTimer();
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

  persist(): void {
    const s: StudyState = {
      yearDone: this.yearDone,
      answers: this.answered,
      correct: this.correct,
      writing: this.writingText,
      translation: this.translationText,
      words: this.words,
      examCorrect: this.yearExamCorrect,
      examTotal: this.yearExamTotal,
      wrongIds: this.wrongIds
    };
    this.store.save(this.K_STATE, JSON.stringify(s));
  }

  stopTimer(): void {
    if (this.timerId >= 0) {
      clearInterval(this.timerId);
      this.timerId = -1;
    }
    this.timerRunning = false;
  }

  timeText(): string {
    const h = Math.floor(this.remaining / 3600);
    const m = Math.floor((this.remaining % 3600) / 60);
    const s = this.remaining % 60;
    return (h < 10 ? '0' : '') + h + ':' + (m < 10 ? '0' : '') + m + ':' + (s < 10 ? '0' : '') + s;
  }

  selectYear(y: number): void {
    this.selectedYear = y;
    this.view = 1;
    this.activeTab = 0;
  }

  examFor(subject: string): ExamQuestion[] {
    return this.questionBank.filter((q: ExamQuestion) => q.subject === subject && q.year === this.selectedYear);
  }

  startExam(subject: string): void {
    this.selectedSubject = subject;
    this.examQuestions = this.examFor(subject);
    if (this.examQuestions.length === 0) { this.toast('该年份科目暂未收录'); return; }
    this.answers = this.examQuestions.map((_: ExamQuestion) => -1);
    this.qIndex = 0;
    this.tutorText = '';
    this.remaining = 180 * 60;
    this.view = 2;
    this.activeTab = 1;
    this.stopTimer();
    this.timerId = setInterval(() => {
      if (this.remaining > 0) {
        this.remaining -= 1;
      } else {
        this.submitExam();
      }
    }, 1000);
    this.timerRunning = true;
    this.toast('模考已开始：180 分钟计时，选中即保存');
  }

  currentQuestion(): ExamQuestion {
    if (this.examQuestions.length === 0) { return this.questionBank[0]; }
    return this.examQuestions[this.qIndex];
  }

  chooseOption(i: number): void {
    if (this.answers.length !== this.examQuestions.length) {
      this.answers = this.examQuestions.map((_: ExamQuestion) => -1);
    }
    const prev: number = this.answers.length > this.qIndex ? this.answers[this.qIndex] : -1;
    const next = this.answers.map((v: number, idx: number) => idx === this.qIndex ? i : v);
    this.answers = next;
    if (prev < 0) {
      this.answered += 1;
      if (i === this.currentQuestion().answer) { this.correct += 1; }
    }
    this.persist();
    this.toast('已选择 ' + String.fromCharCode(65 + i) + '，作答已保存');
  }

  goQuestion(i: number): void {
    if (i < 0 || i >= this.examQuestions.length) { return; }
    this.qIndex = i;
    this.tutorText = '';
  }

  async showTutor(): Promise<void> {
    const verified: boolean = await this.auth.isVerified();
    if (!verified) {
      this.showAuth = true;
      return;
    }
    this.aiBusy = true;
    const q: ExamQuestion = this.currentQuestion();
    const picked: string = this.answers.length > this.qIndex && this.answers[this.qIndex] >= 0
      ? String.fromCharCode(65 + this.answers[this.qIndex]) : '未作答';
    const messages: ChatMessage[] = [
      {
        role: 'system',
        content: '你是管综/英语二真题助教。基于题目、选项与学生作答，解释正确答案与错误选项的排除理由，简明扼要，不编造题目未提供的内容。'
      },
      {
        role: 'user',
        content: '题目：' + q.stem + '。选项：' + q.options.join(' / ') + '。学生选择：' + picked +
          '。参考答案：' + String.fromCharCode(65 + q.answer) + '。解题线索：' + q.method + '。请讲解。'
      }
    ];
    try {
      const answer: string = await this.ai.ask(messages);
      this.tutorText = answer + '\n\n【AI生成】本内容由人工智能生成，仅供学习参考。';
      this.toast('AI 解析已生成');
    } catch (e) {
      this.toast('AI 服务暂时不可用，请稍后重试');
    } finally {
      this.aiBusy = false;
    }
  }

  submitExam(): void {
    this.stopTimer();
    const idx = this.years.indexOf(this.selectedYear);
    let right: number = 0;
    const wrong: string[] = this.wrongIds.slice();
    for (let i = 0; i < this.examQuestions.length; i++) {
      const q: ExamQuestion = this.examQuestions[i];
      const a: number = this.answers.length > i ? this.answers[i] : -1;
      if (a === q.answer) {
        right += 1;
      } else if (wrong.indexOf(q.id) < 0) {
        wrong.push(q.id);
      }
    }
    this.examCorrect = right;
    this.wrongIds = wrong;
    const pct = this.examQuestions.length > 0 ? Math.round(right * 100 / this.examQuestions.length) : 0;
    if (idx >= 0 && pct > this.yearDone[idx]) {
      this.yearDone = this.yearDone.map((v: number, i: number) => i === idx ? pct : v);
    }
    const slot: number = idx * 2 + (this.selectedSubject === '英语（二）' ? 0 : 1);
    if (slot >= 0) {
      const corr: number[] = this.yearExamCorrect.slice();
      const tot: number[] = this.yearExamTotal.slice();
      while (corr.length <= slot) { corr.push(0); tot.push(0); }
      corr[slot] = right;
      tot[slot] = this.examQuestions.length;
      this.yearExamCorrect = corr;
      this.yearExamTotal = tot;
    }
    this.persist();
    this.view = 3;
    this.activeTab = 1;
    this.toast('已交卷：答对 ' + right + ' 题，成绩按年份与科目分别保存');
  }

  restartExam(): void {
    this.startExam(this.selectedSubject);
  }

  openWriting(): void {
    this.view = 4;
    this.activeTab = 1;
  }

  async scoreWriting(): Promise<void> {
    if (this.writingText.trim().length === 0 && this.translationText.trim().length === 0) {
      this.toast('请先写一段作文或翻译');
      return;
    }
    const verified: boolean = await this.auth.isVerified();
    if (!verified) {
      this.showAuth = true;
      return;
    }
    this.aiBusy = true;
    const messages: ChatMessage[] = [
      {
        role: 'system',
        content: '你是管综论证有效性分析与英译汉写作点评助教。针对学生作答给出结构化点评：内容完整度、逻辑与结构、语言表达、改进建议。不要给出精确分数承诺，不要编造学生未写的内容。'
      },
      {
        role: 'user',
        content: '写作作答：' + this.writingText + '。翻译作答：' + this.translationText + '。请点评。'
      }
    ];
    try {
      const answer: string = await this.ai.ask(messages);
      this.writingScore = answer + '\n\n【AI生成】本内容由人工智能生成，仅供学习参考，不代表考试评分。';
      this.persist();
      this.toast('AI 点评已生成');
    } catch (e) {
      this.toast('AI 服务暂时不可用，请稍后重试');
    } finally {
      this.aiBusy = false;
    }
  }

  // 导出 AI 生成内容为带隐式标识的文件（文件名 AI生成 前缀 + 文件首部标识块）
  async exportAiText(text: string, title: string): Promise<void> {
    if (text.length === 0) {
      this.toast('请先生成 AI 内容');
      return;
    }
    try {
      const ok: boolean = await this.exporter.exportText(title, text, '研真录');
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

  addWords(): void {
    const lines = this.wordDraft.split('\n');
    const added: WordItem[] = [];
    for (let i = 0; i < lines.length; i++) {
      const line = lines[i].trim();
      if (line.length === 0) { continue; }
      const parts = line.split('\t');
      const word = parts[0].trim();
      if (word.length === 0) { continue; }
      const meaning = parts.length > 1 ? parts[1].trim() : '';
      added.push({
        word: word, meaning: meaning, phonetic: '',
        reason: meaning.length > 0 ? '用户录入' : '待翻译：导出后可回填中文与秒排除理由',
        state: meaning.length > 0 ? 1 : 0
      });
    }
    if (added.length === 0) { this.toast('请先输入单词，一行一个'); return; }
    this.words = added.concat(this.words);
    this.wordDraft = '';
    this.persist();
    this.toast('已记下 ' + added.length + ' 个词');
  }

  addBuiltIn(w: WordItem): void {
    const exists = this.words.find((x: WordItem) => x.word === w.word && x.state !== 3);
    if (exists !== undefined) { this.toast(w.word + ' 已在本子中'); return; }
    const addedWord: WordItem = {
      word: w.word, meaning: w.meaning, phonetic: w.phonetic, reason: w.reason, state: 1
    };
    this.words = [addedWord].concat(this.words);
    this.persist();
    this.toast(w.word + ' 已加入我的本子');
  }

  updateWordState(word: string, state: number): void {
    this.words = this.words.map((w: WordItem) => {
      if (w.word !== word) { return w; }
      return { word: w.word, meaning: w.meaning, phonetic: w.phonetic, reason: w.reason, state: state };
    });
    this.persist();
    this.toast(state === 2 ? '已标记掌握' : '已加入待复习');
  }

  setWordMeaning(word: string, meaning: string): void {
    this.words = this.words.map((w: WordItem) => {
      if (w.word !== word) { return w; }
      return {
        word: w.word, meaning: meaning, phonetic: w.phonetic, reason: w.reason,
        state: meaning.trim().length > 0 ? 1 : 0
      };
    });
    this.persist();
  }

  selectWord(word: string, meaning: string): void {
    this.editingWord = word;
    this.meaningInput = meaning;
  }

  examResultText(year: number, subject: string): string {
    const idx: number = this.years.indexOf(year);
    if (idx < 0) { return '--'; }
    const slot: number = idx * 2 + (subject === '英语（二）' ? 0 : 1);
    if (slot >= this.yearExamTotal.length || this.yearExamTotal[slot] === 0) { return '--'; }
    return this.yearExamCorrect[slot] + '/' + this.yearExamTotal[slot];
  }

  clearAllData(): void {
    if (!this.clearArmed) {
      this.clearArmed = true;
      this.toast('再次点击「确认清除」将删除本机全部学习记录');
      return;
    }
    this.yearDone = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0];
    this.answered = 0;
    this.correct = 0;
    this.writingText = '';
    this.translationText = '';
    this.words = [];
    this.yearExamCorrect = [];
    this.yearExamTotal = [];
    this.wrongIds = [];
    this.examCorrect = 0;
    this.editingWord = '';
    this.meaningInput = '';
    this.clearArmed = false;
    this.persist();
    this.toast('本机学习记录已清除');
  }

  startCards(): void {
    this.cardDeck = this.words.filter((w: WordItem) => w.state !== 3);
    this.cardIndex = 0;
    this.cardFlipped = false;
    this.cardKnown = 0;
    this.cardAgain = 0;
    if (this.cardDeck.length === 0) { this.toast('本子里还没有可记忆的单词'); return; }
    this.view = 6;
  }

  currentCard(): WordItem {
    if (this.cardDeck.length === 0) {
      return { word: '-', meaning: '-', phonetic: '', reason: '', state: 0 };
    }
    return this.cardDeck[this.cardIndex];
  }

  nextCard(known: boolean): void {
    if (known) {
      this.cardKnown += 1;
      this.updateWordState(this.currentCard().word, 2);
    } else {
      this.cardAgain += 1;
      this.updateWordState(this.currentCard().word, 1);
    }
    this.cardIndex += 1;
    this.cardFlipped = false;
    if (this.cardIndex >= this.cardDeck.length) {
      this.toast('本轮完成：记住 ' + this.cardKnown + '，再背 ' + this.cardAgain);
      this.view = 5;
    }
  }

  overallProgress(): number {
    let sum = 0;
    for (let i = 0; i < this.yearDone.length; i++) { sum += this.yearDone[i]; }
    return Math.round(sum / this.yearDone.length);
  }

  @Builder
  BrandHeader() {
    Row() {
      Column() {
        Text('研').fontSize(20).fontWeight(FontWeight.Bolder).fontColor(Color.White)
      }.width(38).height(38).borderRadius(10).backgroundColor('#4A66F5').justifyContent(FlexAlign.Center)
      Column() {
        Text('研真录').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#16203A')
        Text('管综 / 英语二 · 本机学习台').fontSize(10).fontColor('#8A94A8').letterSpacing(1)
      }.alignItems(HorizontalAlign.Start).margin({ left: 10 })
      Text('总完成度 ' + this.overallProgress() + '%').fontSize(10).fontColor('#4A66F5')
        .backgroundColor('#EEF2FF').padding({ left: 8, right: 8, top: 5, bottom: 5 })
        .borderRadius(9).margin({ left: 'auto' })
    }.width('100%').padding({ top: 14, bottom: 14 })
  }

  @Builder
  YearView() {
    Column() {
      Text('把十二年真题，化为每天确定的进度').fontSize(20).fontWeight(FontWeight.Bold)
        .fontColor('#16203A').width('100%')
      Text('第一步 · 选择年份').fontSize(12).fontColor('#8A94A8').width('100%').margin({ top: 16, bottom: 10 })

      ForEach(this.years, (y: number) => {
        Row() {
          Text(y.toString()).fontSize(20).fontWeight(FontWeight.Bold).fontColor('#22304D')
          Text('年真题').fontSize(10).fontColor('#8A94A8').margin({ left: 6 })
          Text(this.yearDone[this.years.indexOf(y)] > 0 ? '进度 ' + this.yearDone[this.years.indexOf(y)] + '%' : '')
            .fontSize(10).fontColor('#4A66F5').margin({ left: 'auto' })
          Text('›').fontSize(18).fontColor('#A8B0C4').margin({ left: 10 })
        }.width('100%').padding(14).backgroundColor(Color.White).borderRadius(11).margin({ bottom: 8 })
        .onClick(() => this.selectYear(y))
      })

      Row() {
        Column() {
          Text('单词记事本').fontSize(13).fontWeight(FontWeight.Bold).fontColor(Color.White)
          Text('作者态度题秒排除词 · 随手记随手背').fontSize(10).fontColor('#C5D0E6').margin({ top: 4 })
        }.layoutWeight(1).alignItems(HorizontalAlign.Start)
        Text('打开 →').fontSize(11).fontColor(Color.White)
      }.width('100%').padding(15).backgroundColor('#1A235F').borderRadius(12).margin({ top: 8 })
      .onClick(() => { this.view = 5; this.activeTab = 2; })
    }.width('100%')
  }

  @Builder
  SubjectView() {
    Column() {
      Row() {
        Text('‹ 返回年份').fontSize(13).fontColor('#4A66F5')
          .onClick(() => { this.view = 0; this.activeTab = 0; })
      }.width('100%').padding({ bottom: 10 })
      Text('第二步 · 选择科目（' + this.selectedYear + ' 年）').fontSize(18).fontWeight(FontWeight.Bold)
        .fontColor('#16203A').width('100%')
      Text('英语（二）与管综 199 均按 180 分钟全真节奏训练').fontSize(11).fontColor('#8A94A8')
        .width('100%').margin({ top: 5, bottom: 16 })

      Column() {
        Row() {
          Column() {
            Text('英').fontSize(26).fontWeight(FontWeight.Bold).fontColor(Color.White)
          }.width(64).height(64).borderRadius(14).backgroundColor('#1A235F').justifyContent(FlexAlign.Center)
          Column() {
            Text('英语（二）').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#22304D')
            Text('完形 + 阅读 + 新题型 + 翻译 + 写作').fontSize(10).fontColor('#8A94A8').margin({ top: 5 })
            Text('真题精练 · 180 分钟 · 含态度词助教').fontSize(10).fontColor('#4A66F5').margin({ top: 5 })
          }.layoutWeight(1).alignItems(HorizontalAlign.Start).margin({ left: 12 })
        }.width('100%')
        Row() {
          Text('开始模考').fontSize(12).fontWeight(FontWeight.Bold).fontColor(Color.White)
        }.width('100%').height(40).backgroundColor('#4A66F5').borderRadius(9)
          .justifyContent(FlexAlign.Center).margin({ top: 14 }).onClick(() => this.startExam('英语（二）'))
      }.width('100%').padding(16).backgroundColor(Color.White).borderRadius(14).margin({ bottom: 12 })

      Column() {
        Row() {
          Column() {
            Text('综').fontSize(26).fontWeight(FontWeight.Bold).fontColor(Color.White)
          }.width(64).height(64).borderRadius(14).backgroundColor('#7054E0').justifyContent(FlexAlign.Center)
          Column() {
            Text('管综 199').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#22304D')
            Text('数学 + 逻辑 + 写作').fontSize(10).fontColor('#8A94A8').margin({ top: 5 })
            Text('条件充分性判断 · 论证有效性分析').fontSize(10).fontColor('#7054E0').margin({ top: 5 })
          }.layoutWeight(1).alignItems(HorizontalAlign.Start).margin({ left: 12 })
        }.width('100%')
        Row() {
          Text('开始模考').fontSize(12).fontWeight(FontWeight.Bold).fontColor(Color.White)
        }.width('100%').height(40).backgroundColor('#7054E0').borderRadius(9)
          .justifyContent(FlexAlign.Center).margin({ top: 14 }).onClick(() => this.startExam('管综 199'))
      }.width('100%').padding(16).backgroundColor(Color.White).borderRadius(14)

      Row() {
        Text('真格子写作 / 翻译评分').fontSize(12).fontColor('#4A66F5')
      }.width('100%').height(42).backgroundColor('#EEF2FF').borderRadius(10)
        .justifyContent(FlexAlign.Center).margin({ top: 16 }).onClick(() => this.openWriting())
    }.width('100%')
  }

  @Builder
  ExamView() {
    Column() {
      Row() {
        Text('‹ 退出').fontSize(13).fontColor('#4A66F5').onClick(() => { this.stopTimer(); this.view = 0; this.activeTab = 0; })
        Text(this.selectedYear + ' · ' + this.selectedSubject).fontSize(10).fontColor('#8A94A8').margin({ left: 10 })
        Text(this.timeText()).fontSize(14).fontWeight(FontWeight.Bold)
          .fontColor(this.remaining < 300 ? '#D1493F' : '#22304D').margin({ left: 'auto' })
      }.width('100%')
      Text('第 ' + (this.qIndex + 1) + ' / ' + this.examQuestions.length + ' 题 · ' + this.currentQuestion().section)
        .fontSize(11).fontColor('#8A94A8').width('100%').margin({ top: 12 })

      if (this.currentQuestion().passage.length > 0) {
        Text('阅读原文').fontSize(10).fontColor('#4A66F5').fontWeight(FontWeight.Bold)
          .width('100%').margin({ top: 10 })
        Text(this.currentQuestion().passage).fontSize(12).fontColor('#414E6B')
          .lineHeight(20).width('100%').padding(12)
          .backgroundColor('#F7F8FC').borderRadius(10).margin({ top: 6 })
      }

      Text(this.currentQuestion().stem).fontSize(15).fontWeight(FontWeight.Bold).fontColor('#22304D')
        .lineHeight(24).width('100%').margin({ top: 14, bottom: 12 })

      ForEach(this.currentQuestion().options, (opt: string, i: number) => {
        Row() {
          Text(String.fromCharCode(65 + i) + '. ' + opt).fontSize(12)
            .fontColor(this.answers.length > this.qIndex && this.answers[this.qIndex] === i ? '#4A66F5' : '#414E6B')
        }.width('100%').padding(13).backgroundColor(this.answers.length > this.qIndex && this.answers[this.qIndex] === i ? '#EEF2FF' : Color.White)
          .borderRadius(10).border({ width: 1, color: '#E4E9F7' }).margin({ bottom: 8 })
          .onClick(() => this.chooseOption(i))
      })

      Text('答题卡').fontSize(13).fontWeight(FontWeight.Bold).fontColor('#16203A')
        .width('100%').margin({ top: 12, bottom: 8 })
      Row() {
        ForEach(this.examQuestions, (_: ExamQuestion, i: number) => {
          Column() {
            Text((i + 1).toString()).fontSize(11).fontColor(this.qIndex === i ? Color.White :
              (this.answers.length > i && this.answers[i] >= 0 ? '#4A66F5' : '#8A94A8'))
          }.width(32).height(32).borderRadius(8)
            .backgroundColor(this.qIndex === i ? '#4A66F5' :
              (this.answers.length > i && this.answers[i] >= 0 ? '#EEF2FF' : '#F2F4F8'))
            .justifyContent(FlexAlign.Center).margin({ right: 6 })
            .onClick(() => this.goQuestion(i))
        })
      }.width('100%')

    // AI 生成功能临时屏蔽（上架审核期）。恢复：把文件顶部 AI_ENABLED 改为 true。
    if (AI_ENABLED) {
      Row() {
        Text(this.aiBusy ? 'AI 正在生成中…' : '逐题 AI 助教（混元）').fontSize(11).fontColor(Color.White)
      }.width('100%').height(38).backgroundColor('#7054E0').borderRadius(9)
        .justifyContent(FlexAlign.Center).margin({ top: 14 }).onClick(() => { this.showTutor(); })
      if (this.tutorText.length > 0) {
        Text('AI生成内容 · 由混元大模型生成，仅供参考')
          .fontSize(9).fontColor('#8A94A8').width('100%').margin({ top: 10 })
        Text(this.tutorText).fontSize(11).fontColor('#414E6B').lineHeight(19).width('100%')
          .padding(12).backgroundColor('#F0EDFF').borderRadius(10).margin({ top: 4 })
        Row() {
          Text('导出为文件（含AI生成标识）').fontSize(11).fontColor('#7054E0')
        }.width('100%').height(36).borderRadius(8).backgroundColor('#F0EDFF')
          .justifyContent(FlexAlign.Center).margin({ top: 8 })
          .onClick(() => { this.exportAiText(this.tutorText, '试题讲解'); })
      }
    }


      Row() {
        Text('上一题').fontSize(12).fontColor('#4A66F5').backgroundColor('#EEF2FF')
          .padding({ left: 16, right: 16, top: 10, bottom: 10 }).borderRadius(9)
          .onClick(() => this.goQuestion(this.qIndex - 1))
        Text(this.qIndex === this.examQuestions.length - 1 ? '交卷并保存' : '下一题')
          .fontSize(12).fontWeight(FontWeight.Bold).fontColor(Color.White).backgroundColor('#4A66F5')
          .padding({ left: 18, right: 18, top: 10, bottom: 10 }).borderRadius(9).margin({ left: 'auto' })
          .onClick(() => {
            if (this.qIndex === this.examQuestions.length - 1) { this.submitExam(); }
            else { this.goQuestion(this.qIndex + 1); }
          })
      }.width('100%').margin({ top: 16 })
    }.width('100%')
  }

  @Builder
  ResultView() {
    Column() {
      Text('模考成绩').fontSize(20).fontWeight(FontWeight.Bold).fontColor('#16203A').width('100%')
      Text(this.selectedYear + ' 年 · ' + this.selectedSubject + ' · 已保存到本机').fontSize(10).fontColor('#8A94A8')
        .width('100%').margin({ top: 4 })
      Row() {
        Column() {
          Text(this.examCorrect.toString()).fontSize(28).fontWeight(FontWeight.Bold).fontColor('#1BA97B')
          Text('答对').fontSize(10).fontColor('#8A94A8')
        }.layoutWeight(1)
        Column() {
          Text(this.examQuestions.length.toString()).fontSize(28).fontWeight(FontWeight.Bold).fontColor('#4A66F5')
          Text('题量').fontSize(10).fontColor('#8A94A8')
        }.layoutWeight(1)
        Column() {
          Text(this.examQuestions.length > 0 ? Math.round(this.examCorrect * 100 / this.examQuestions.length) + '%' : '--')
            .fontSize(28).fontWeight(FontWeight.Bold).fontColor('#7054E0')
          Text('正确率').fontSize(10).fontColor('#8A94A8')
        }.layoutWeight(1)
      }.width('100%').padding(16).backgroundColor(Color.White).borderRadius(14).margin({ top: 16 })

      Text('逐题复盘').fontSize(14).fontWeight(FontWeight.Bold).fontColor('#16203A')
        .width('100%').margin({ top: 18, bottom: 8 })
      ForEach(this.examQuestions, (q: ExamQuestion, i: number) => {
        Column() {
          Row() {
            Text('第 ' + (i + 1) + ' 题 · ' + q.section).fontSize(11).fontColor('#8A94A8')
            Text(this.answers.length > i && this.answers[i] === q.answer ? '✓ 正确' : '✕ 待复盘')
              .fontSize(10).fontColor(this.answers.length > i && this.answers[i] === q.answer ? '#1BA97B' : '#D1493F')
              .margin({ left: 'auto' })
          }.width('100%')
          Text(q.stem).fontSize(11).fontWeight(FontWeight.Medium).fontColor('#22304D')
            .width('100%').margin({ top: 4 })
          Text(q.analysis).fontSize(11).fontColor('#414E6B').lineHeight(18).width('100%').margin({ top: 6 })
        }.width('100%').padding(12).backgroundColor(Color.White).borderRadius(10).margin({ bottom: 8 })
      })

      Row() {
        Text('重考本套').fontSize(12).fontColor('#4A66F5')
      }.width('100%').height(40).backgroundColor('#EEF2FF').borderRadius(9)
        .justifyContent(FlexAlign.Center).margin({ top: 10 }).onClick(() => this.restartExam())
      Row() {
        Text('返回年份').fontSize(12).fontColor(Color.White)
      }.width('100%').height(40).backgroundColor('#4A66F5').borderRadius(9)
        .justifyContent(FlexAlign.Center).margin({ top: 8 })
        .onClick(() => { this.view = 0; this.activeTab = 0; })
    }.width('100%')
  }

  @Builder
  WritingView() {
    Column() {
      Row() {
        Text('‹ 返回').fontSize(13).fontColor('#4A66F5').onClick(() => { this.view = 1; })
      }.width('100%').padding({ bottom: 10 })
      Text('真格子写作 / 翻译').fontSize(19).fontWeight(FontWeight.Bold).fontColor('#16203A').width('100%')
      Text('按横线格节奏作答；内容保存在本机，使用 AI 点评时作答将加密传输至官方服务端')
        .fontSize(10).fontColor('#8A94A8').width('100%').margin({ top: 4, bottom: 14 })

      Text('写作 · 论证有效性分析').fontSize(12).fontWeight(FontWeight.Bold).fontColor('#22304D').width('100%')
      TextArea({ placeholder: '在这里逐段写下你的分析……', text: this.writingText })
        .height(180).fontSize(12).fontColor('#1F2937').backgroundColor(Color.White).borderRadius(10)
        .border({ width: 1, color: '#E4E9F7' }).padding(10).margin({ top: 8 })
        .onChange((v: string) => { this.writingText = v; })

      Text('翻译 · 英译汉').fontSize(12).fontWeight(FontWeight.Bold).fontColor('#22304D')
        .width('100%').margin({ top: 16 })
      TextArea({ placeholder: '逐句翻译，保持准确、通顺、规范……', text: this.translationText })
        .height(140).fontSize(12).fontColor('#1F2937').backgroundColor(Color.White).borderRadius(10)
        .border({ width: 1, color: '#E4E9F7' }).padding(10).margin({ top: 8 })
        .onChange((v: string) => { this.translationText = v; })

      // AI 写作点评临时屏蔽（上架审核期）。恢复：AI_ENABLED 改为 true。
      if (AI_ENABLED) {
      Row() {
        Text(this.aiBusy ? 'AI 正在点评中…' : 'AI 写作点评（混元）')
          .fontSize(12).fontWeight(FontWeight.Bold).fontColor(Color.White)
      }.width('100%').height(42).backgroundColor('#7054E0').borderRadius(10)
        .justifyContent(FlexAlign.Center).margin({ top: 16 }).onClick(() => { this.scoreWriting(); })
      if (this.writingScore.length > 0) {
        Text('AI生成内容 · 由混元大模型生成，仅供参考')
          .fontSize(9).fontColor('#8A94A8').width('100%').margin({ top: 10 })
        Text(this.writingScore).fontSize(11).fontColor('#414E6B').lineHeight(19).width('100%')
          .padding(12).backgroundColor('#F0EDFF').borderRadius(10).margin({ top: 4 })
        Row() {
          Text('导出为文件（含AI生成标识）').fontSize(11).fontColor('#7054E0')
        }.width('100%').height(36).borderRadius(8).backgroundColor('#F0EDFF')
          .justifyContent(FlexAlign.Center).margin({ top: 8 })
          .onClick(() => { this.exportAiText(this.writingScore, '写作点评'); })
      }
      }

    }.width('100%')
  }

  @Builder
  WordNotebook() {
    Column() {
      Text('单词记事本').fontSize(20).fontWeight(FontWeight.Bold).fontColor('#16203A').width('100%')
      Text('人工补词 · 中文我来翻 · 卡片记忆').fontSize(11).fontColor('#8A94A8')
        .width('100%').margin({ top: 4, bottom: 14 })

      TextArea({ placeholder: '一行一个单词，或「单词 ⇥ 中文」直接带翻译', text: this.wordDraft })
        .height(80).fontSize(12).fontColor('#1F2937').backgroundColor(Color.White).borderRadius(10)
        .border({ width: 1, color: '#E4E9F7' }).padding(10)
        .onChange((v: string) => { this.wordDraft = v; })
      Row() {
        Text('加入本子').fontSize(12).fontWeight(FontWeight.Bold).fontColor(Color.White)
      }.width('100%').height(40).backgroundColor('#4A66F5').borderRadius(9)
        .justifyContent(FlexAlign.Center).margin({ top: 10 }).onClick(() => this.addWords())
      Row() {
        Text('开始卡片记忆（' + this.words.filter((w: WordItem) => w.state !== 3).length + ' 词）')
          .fontSize(12).fontColor('#7054E0')
      }.width('100%').height(38).backgroundColor('#F0EDFF').borderRadius(9)
        .justifyContent(FlexAlign.Center).margin({ top: 8 }).onClick(() => this.startCards())

      Text('我的本子').fontSize(14).fontWeight(FontWeight.Bold).fontColor('#16203A')
        .width('100%').margin({ top: 18, bottom: 8 })
      ForEach(this.words.filter((w: WordItem) => w.state !== 3), (w: WordItem) => {
        Column() {
          Row() {
            Text(w.word).fontSize(14).fontWeight(FontWeight.Bold).fontColor('#22304D')
            Text(w.state === 0 ? '待翻译' : (w.state === 1 ? '待复习' : '已掌握'))
              .fontSize(10).fontColor(w.state === 2 ? '#1BA97B' : '#E8942A').margin({ left: 'auto' })
          }.width('100%')
          Text(w.meaning.length > 0 ? w.meaning : '中文释义待回填').fontSize(11).fontColor('#626D92')
            .width('100%').margin({ top: 5 })
          Row() {
            Text('掌握').fontSize(10).fontColor('#1BA97B').onClick(() => this.updateWordState(w.word, 2))
            Text('待复习').fontSize(10).fontColor('#E8942A').margin({ left: 12 })
              .onClick(() => this.updateWordState(w.word, 1))
          }.width('100%').margin({ top: 8 })
        }.width('100%').padding(12).backgroundColor(Color.White).borderRadius(10).margin({ bottom: 8 })
        .onClick(() => this.selectWord(w.word, w.meaning))
        if (this.editingWord === w.word) {
          Column() {
            Text('填写中文释义').fontSize(10).fontColor('#8A94A8').width('100%')
            TextInput({ placeholder: '输入中文释义后自动保存', text: this.meaningInput })
              .height(40).fontSize(12).fontColor('#1F2937').backgroundColor(Color.White).borderRadius(8)
              .border({ width: 1, color: '#C9D2E8' }).padding({ left: 10 }).margin({ top: 5 })
              .onChange((v: string) => { this.meaningInput = v; this.setWordMeaning(w.word, v); })
          }.width('100%').padding(10).backgroundColor('#F5F7FF').borderRadius(8).margin({ top: 4 })
        }
      })

      Text('内置参考 · 点击加入本子').fontSize(14).fontWeight(FontWeight.Bold).fontColor('#16203A')
        .width('100%').margin({ top: 18, bottom: 8 })
      ForEach(this.builtInWords, (w: WordItem) => {
        Row() {
          Column() {
            Text(w.word).fontSize(12).fontWeight(FontWeight.Bold).fontColor('#22304D')
            Text(w.meaning + ' ' + w.phonetic).fontSize(10).fontColor('#8A94A8').margin({ top: 3 })
          }.layoutWeight(1).alignItems(HorizontalAlign.Start)
          Text('＋').fontSize(16).fontColor('#4A66F5').onClick(() => this.addBuiltIn(w))
        }.width('100%').padding(11).backgroundColor(Color.White).borderRadius(10).margin({ bottom: 8 })
      })
    }.width('100%')
  }

  @Builder
  CardView() {
    Column() {
      if (this.cardIndex < this.cardDeck.length) {
        Text((this.cardIndex + 1) + ' / ' + this.cardDeck.length).fontSize(11).fontColor('#8A94A8')
          .width('100%').textAlign(TextAlign.Center).margin({ top: 10 })
        Column() {
          if (this.cardFlipped) {
            Text(this.currentCard().word).fontSize(22).fontWeight(FontWeight.Bold).fontColor(Color.White)
            Text(this.currentCard().meaning).fontSize(28).fontWeight(FontWeight.Bold).fontColor(Color.White).margin({ top: 12 })
            Text(this.currentCard().phonetic).fontSize(12).fontColor('#C5D0E6').margin({ top: 6 })
            Text(this.currentCard().reason).fontSize(12).fontColor('#E3E8FF').lineHeight(20)
              .width('100%').margin({ top: 16 })
          } else {
            Text(this.currentCard().word).fontSize(38).fontWeight(FontWeight.Bold).fontColor(Color.White)
            Text('点击卡片翻面 · 想一下为什么能直接排除').fontSize(11).fontColor('#C5D0E6').margin({ top: 16 })
          }
        }.width('100%').height(300).padding(24).backgroundColor('#1A235F').borderRadius(18)
          .justifyContent(FlexAlign.Center).onClick(() => { this.cardFlipped = !this.cardFlipped; })
        Row() {
          Text('再背一次').fontSize(12).fontColor(Color.White).backgroundColor('#7054E0')
            .padding({ left: 18, right: 18, top: 10, bottom: 10 }).borderRadius(9).layoutWeight(1)
            .onClick(() => this.nextCard(false))
          Text('记住了').fontSize(12).fontColor(Color.White).backgroundColor('#1BA97B')
            .padding({ left: 18, right: 18, top: 10, bottom: 10 }).borderRadius(9).layoutWeight(1)
            .margin({ left: 8 }).onClick(() => this.nextCard(true))
        }.width('100%').margin({ top: 16 })
      } else {
        Text('本轮背完了').fontSize(20).fontWeight(FontWeight.Bold).fontColor('#16203A')
          .width('100%').textAlign(TextAlign.Center).margin({ top: 60 })
        Text('记住 ' + this.cardKnown + ' · 再背 ' + this.cardAgain).fontSize(12).fontColor('#8A94A8')
          .width('100%').textAlign(TextAlign.Center).margin({ top: 10 })
        Row() {
          Text('返回单词本').fontSize(12).fontColor(Color.White)
        }.width('100%').height(42).backgroundColor('#4A66F5').borderRadius(10)
          .justifyContent(FlexAlign.Center).margin({ top: 24 }).onClick(() => { this.view = 5; })
      }
    }.width('100%')
  }

  @Builder
  ProgressView() {
    Column() {
      Text('学习进度').fontSize(20).fontWeight(FontWeight.Bold).fontColor('#16203A').width('100%')
      Text('题库离线内置 · 选择即保存 · 数据只在本机').fontSize(11).fontColor('#8A94A8')
        .width('100%').margin({ top: 4, bottom: 14 })

      Row() {
        Column() {
          Text(this.overallProgress() + '%').fontSize(26).fontWeight(FontWeight.Bold).fontColor('#4A66F5')
          Text('总完成度').fontSize(10).fontColor('#8A94A8')
        }.layoutWeight(1)
        Column() {
          Text(this.answered.toString()).fontSize(26).fontWeight(FontWeight.Bold).fontColor('#7054E0')
          Text('累计作答').fontSize(10).fontColor('#8A94A8')
        }.layoutWeight(1)
        Column() {
          Text(this.words.filter((w: WordItem) => w.state === 2).length.toString())
            .fontSize(26).fontWeight(FontWeight.Bold).fontColor('#1BA97B')
          Text('已掌握词').fontSize(10).fontColor('#8A94A8')
        }.layoutWeight(1)
      }.width('100%').padding(16).backgroundColor(Color.White).borderRadius(14)

      Row() {
        Text(this.clearArmed ? '确认清除全部学习记录' : '清除本机学习记录')
          .fontSize(11).fontColor(this.clearArmed ? '#D1493F' : '#8A94A8')
      }.width('100%').height(38).borderRadius(9).backgroundColor(this.clearArmed ? '#FFF1F0' : Color.White)
        .justifyContent(FlexAlign.Center).margin({ top: 14 })
        .onClick(() => this.clearAllData())

      Text('模考成绩（按年份 / 科目）').fontSize(14).fontWeight(FontWeight.Bold).fontColor('#16203A')
        .width('100%').margin({ top: 18, bottom: 8 })
      ForEach(this.years, (y: number) => {
        Row() {
          Text(y.toString()).fontSize(11).fontColor('#414E6B').width(52)
          Text('英语 ' + this.examResultText(y, '英语（二）')).fontSize(11).fontColor('#4A66F5').layoutWeight(1)
          Text('管综 ' + this.examResultText(y, '管综 199')).fontSize(11).fontColor('#7054E0').layoutWeight(1)
        }.width('100%').padding(8).backgroundColor(Color.White).borderRadius(9).margin({ bottom: 6 })
      })
      Text('累计错题：' + this.wrongIds.length + ' 题（重考时可在逐题复盘查看解析）')
        .fontSize(10).fontColor('#8A94A8').width('100%').margin({ top: 6 })

      Text('年份完成度').fontSize(14).fontWeight(FontWeight.Bold).fontColor('#16203A')
        .width('100%').margin({ top: 18, bottom: 8 })
      ForEach(this.years, (y: number) => {
        Row() {
          Text(y.toString()).fontSize(11).fontColor('#414E6B').width(50)
          Row().width(160).height(7).backgroundColor('#E8EDF5').borderRadius(4)
          Row().width(this.yearDone[this.years.indexOf(y)] * 1.6).height(7).backgroundColor('#4A66F5')
            .borderRadius(4).margin({ left: -160 })
          Text(this.yearDone[this.years.indexOf(y)] + '%').fontSize(10).fontColor('#8A94A8').margin({ left: 'auto' })
        }.width('100%').padding(8).backgroundColor(Color.White).borderRadius(9).margin({ bottom: 6 })
      })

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
      ForEach(['真题', '模考', '单词本', '进度'], (name: string, idx: number) => {
        Column() {
          Text(name).fontSize(11)
            .fontColor(this.activeTab === idx ? '#4A66F5' : '#98A2B6')
            .fontWeight(this.activeTab === idx ? FontWeight.Bold : FontWeight.Normal)
          if (this.activeTab === idx) {
            Row().width(16).height(3).backgroundColor('#4A66F5').borderRadius(2).margin({ top: 4 })
          }
        }.layoutWeight(1).height('100%').justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.activeTab = idx;
          if (idx === 0) { this.view = 0; }
          if (idx === 1) { this.view = 1; }
          if (idx === 2) { this.view = 5; }
          if (idx === 3) { this.view = 7; }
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
        Text('欢迎使用研真录。为保护你的权益，请先阅读并同意以下协议：')
          .fontSize(13).fontColor('#414E6B').lineHeight(21).width('100%')
        Row() {
          Text('《隐私政策》').fontSize(13).fontColor('#4A66F5')
            .onClick(() => this.openPolicy('https://www.absolutevalue.cn/legal/privacy.html'))
          Text(' 与 ').fontSize(13).fontColor('#8A94A8')
          Text('《用户协议》').fontSize(13).fontColor('#4A66F5')
            .onClick(() => this.openPolicy('https://www.absolutevalue.cn/legal/terms.html'))
        }.width('100%').margin({ top: 12 })

        Text('· 真题进度、作答、写作与单词本仅保存在你的设备本机，删除应用即清除。')
          .fontSize(11).fontColor('#8A94A8').lineHeight(18).width('100%').margin({ top: 14 })
        Text('· 使用 AI 助教或点评服务时，输入内容将加密传输至官方服务端处理，详见隐私政策。')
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
          if (this.view === 0) { this.YearView() }
          else if (this.view === 1) { this.SubjectView() }
          else if (this.view === 2) { this.ExamView() }
          else if (this.view === 3) { this.ResultView() }
          else if (this.view === 4) { this.WritingView() }
          else if (this.view === 5) { this.WordNotebook() }
          else if (this.view === 6) { this.CardView() }
          else { this.ProgressView() }
          Text('研真录 · 绝对值 AI ｜ 题库与进度仅存本机，删除应用即清除')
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
