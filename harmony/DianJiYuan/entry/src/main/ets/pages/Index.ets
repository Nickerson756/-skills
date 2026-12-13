// Keep real learning progress and saved observation records on the device.  These
// entries are deliberately local-only: the application has no account, network
// sync, analytics, or upload feature.
PersistentStorage.persistProp('dianjiyuan.studyCount', 1)
PersistentStorage.persistProp('dianjiyuan.quizScore', 0)
PersistentStorage.persistProp('dianjiyuan.earnedBadges', 0)
PersistentStorage.persistProp('dianjiyuan.notebookCount', 0)
PersistentStorage.persistProp('dianjiyuan.missionCount', 0)
PersistentStorage.persistProp('dianjiyuan.observationDraft', '')
PersistentStorage.persistProp('dianjiyuan.observationSaved', false)
PersistentStorage.persistProp('dianjiyuan.lastObservation', '')
PersistentStorage.persistProp('dianjiyuan.selectedPlan', 0)
PersistentStorage.persistProp('dianjiyuan.completedLessonKeys', '')
PersistentStorage.persistProp('dianjiyuan.lessonNoteDraft', '')
PersistentStorage.persistProp('dianjiyuan.lastLessonNote', '')
PersistentStorage.persistProp('dianjiyuan.lastLessonNoteTitle', '')
PersistentStorage.persistProp('dianjiyuan.weeklySummary', '')
PersistentStorage.persistProp('dianjiyuan.completedLabKeys', '')
PersistentStorage.persistProp('dianjiyuan.reviewChallengeKeys', '')
PersistentStorage.persistProp('dianjiyuan.resourceTopic', '能量')
PersistentStorage.persistProp('dianjiyuan.lessonAssessmentKeys', '')
PersistentStorage.persistProp('dianjiyuan.projectProgressKeys', '')
PersistentStorage.persistProp('dianjiyuan.projectDraft', '')
PersistentStorage.persistProp('dianjiyuan.routeProgressKeys', '')
PersistentStorage.persistProp('dianjiyuan.routeDraft', '')
PersistentStorage.persistProp('dianjiyuan.toolRecords', '')
PersistentStorage.persistProp('dianjiyuan.calcRecords', '')
PersistentStorage.persistProp('dianjiyuan.calcCount', 0)
PersistentStorage.persistProp('dianjiyuan.inquiryList', '')
PersistentStorage.persistProp('dianjiyuan.inquiryData', '')
PersistentStorage.persistProp('dianjiyuan.inquiryActive', '')
PersistentStorage.persistProp('dianjiyuan.planTopic', 0)
PersistentStorage.persistProp('dianjiyuan.planChecked', '0000000')
PersistentStorage.persistProp('dianjiyuan.practiceIndex', 0)
PersistentStorage.persistProp('dianjiyuan.practiceCorrect', 0)
PersistentStorage.persistProp('dianjiyuan.practiceAnswered', 0)
PersistentStorage.persistProp('dianjiyuan.practiceWrong', '')
PersistentStorage.persistProp('dianjiyuan.calcHistory', '')
PersistentStorage.persistProp('dianjiyuan.reportText', '')

// 每节课的精读正文与独立测试题。key 与课程标题做包含匹配，
// 和实验数据台使用同一套主题关键字，保证 30 节课一一对应。
class LessonDeep {
  readonly key: string
  readonly body: string
  readonly quizBQuestion: string
  readonly quizBWrongA: string
  readonly quizBWrongB: string
  readonly quizCQuestion: string
  readonly quizCWrongA: string
  readonly quizCWrongB: string

  constructor(key: string, body: string, quizBQuestion: string, quizBWrongA: string, quizBWrongB: string,
    quizCQuestion: string, quizCWrongA: string, quizCWrongB: string) {
    this.key = key
    this.body = body
    this.quizBQuestion = quizBQuestion
    this.quizBWrongA = quizBWrongA
    this.quizBWrongB = quizBWrongB
    this.quizCQuestion = quizCQuestion
    this.quizCWrongA = quizCWrongA
    this.quizCWrongB = quizCWrongB
  }
}

const LESSON_DEEP_LIST: LessonDeep[] = [
  new LessonDeep('电磁',
    '【现象引入】把一根导线接上电池，靠近指南针，指针会发生偏转；断开电流，指针又回到原位。门铃、扬声器、电风扇和电磁起重机里，都藏着同样的「电生磁」现象。\n【原理详解】1820 年，奥斯特发现通电导线周围存在磁场，磁场方向与电流方向有关。把导线绕成线圈，每一圈的磁场相互叠加，磁性明显增强；在线圈中插入铁芯，铁芯被磁化，磁性会更加集中。电磁铁的强弱主要由电流大小、线圈匝数和铁芯材料共同决定。\n【证据与案例】工业电磁起重机通电时能吸起数吨钢铁，断电后钢料立刻落下，说明磁性可以被「开关」。扬声器里通电线圈随音频电流在磁铁间振动，推动纸盆发出声音，完成电能到声能的转换。\n【常见误解】有人以为「磁性强是因为电池多」，但如果同时改变匝数、铁芯和电流，就无法判断磁性的提升来自哪一项。也有人以为电磁铁断电后仍长期保持磁性，实际上软铁芯的剩余磁性很弱。\n【延伸思考】记录家里的门铃、电动牙刷和风扇：它们分别把电能转化成了什么形式的能量？哪一步用到了电流的磁效应？',
    '要验证「线圈匝数越多，电磁铁磁性越强」，下面哪种实验安排最合理？',
    '同时增加电池节数并更换更粗的铁芯，一次性看总效果。',
    '只做一次吸引回形针的测试，凭印象比较强弱。',
    '在家中验证电与磁的关系时，下列哪种做法既安全又能留下可复查的证据？',
    '拆开充电器观察内部线圈的结构。',
    '把多节电池短接在一起测试强磁场。'),
  new LessonDeep('太阳能',
    '【现象引入】同一片太阳能板，正午发电明显多于傍晚；阴天时输出明显下降，风力发电机却可能正在满负荷运转。天气与时间，直接决定可再生能源的产量。\n【原理详解】太阳能电池板主要使用半导体硅材料：光照在硅中产生电子—空穴对，在 PN 结内建电场的作用下形成电流，这就是光伏效应，光能被直接转换为电能。风力发电则先把风的动能经叶片变成机械能，再由发电机把机械能转换为电能。\n【证据与案例】光伏输出与光照强度、板面朝向、入射角和云量相关；风机输出与风速的三次方近似成正比，风速翻倍，理论功率可增至约八倍。因此电网需要配合储能和多种电源互补，才能稳定供电。\n【常见误解】「太阳能板在阴天完全不工作」并不准确，弱光下仍有少量输出；「风大就一定发电多」也忽略了风机在超过额定风速后会限速保护，输出不再上升甚至停机。\n【延伸思考】连续三天记录天气与用电高峰时段：哪种电源更适合你所在地区？夜间的用电高峰又由什么来补足？',
    '比较太阳能板朝向对发电量的影响时，哪些条件需要保持一致？',
    '东、南、西三组分别挑选不同天气的日子测量。',
    '只记录总电量，不写测量日期和天气。',
    '观察社区或校园的可再生能源设施时，下列哪种做法合适？',
    '攀爬或靠近风机、逆变器等设备拍照。',
    '用金属工具敲击太阳能板测试坚固程度。'),
  new LessonDeep('光合',
    '【现象引入】向阳处的草坪浓密，墙角背阴处的草稀疏发黄；同一棵果树向阳面的果实往往更红更甜。光，是植物制造养分的原料之一。\n【原理详解】叶片中的叶绿体吸收光能，把根部送来的水和气孔进来的二氧化碳合成为葡萄糖等有机物，同时释放氧气，这一过程叫光合作用。光照强度、二氧化碳浓度、温度和水分都会影响其速率，任何一项过低都会成为限制因素。\n【证据与案例】把水草放入水中置于光下，叶片表面会冒出气泡，收集后能使带火星的木条复燃，说明产生了氧气。18 世纪，英根豪斯通过对照实验证明：只有在光照下、且只有绿色部分才能产生「净化空气」的效果。\n【常见误解】「植物主要吃土壤里的养分长大」是常见误解——植株干物质的绝大部分来自空气中的二氧化碳和水，土壤主要提供水和少量矿质元素。另一个误解是「夜里植物也在大量放氧」，实际上夜间只进行呼吸作用，消耗氧气。\n【延伸思考】为什么大棚菜农会在冬季补光、增施二氧化碳？你能从限制因素的角度解释吗？',
    '要比较光照时长对同种植物生长的影响，实验应如何设置？',
    '一组放在阳台、一组放在冰箱，比较一周后的差异。',
    '每天换一种植物，观察哪种长得快。',
    '在家中观察植物与光的关系时，哪种做法科学且安全？',
    '把植物连根拔起对比根部大小。',
    '摘光所有叶片后观察它如何重新生长。'),
  new LessonDeep('水循环',
    '【现象引入】清晨的草叶挂满露珠；给盆栽套上透明塑料袋，几个小时后袋壁出现水珠——水正在从植物体内源源不断地「上楼」。\n【原理详解】根毛从土壤中吸水，经导管向上运输到叶片。大部分水通过气孔以水蒸气形式散失，这就是蒸腾作用。叶片蒸发产生的拉力，连同导管内水柱的凝聚力，把水一路拉到几十米高的树冠；气孔由保卫细胞控制开合，兼顾「进气」与「防水」。\n【证据与案例】一株玉米在整个生长期可蒸腾掉上百升水；热带雨林上空的大量云雾，相当一部分来自树冠层的蒸腾。把枝条插入染色水中，数小时后纵切茎部能看到染色线路，那就是导管的位置。\n【常见误解】「浇水越多长得越好」并不成立：长期积水的土壤缺氧，根反而容易腐烂。也有人以为袋壁水珠是「植物体内漏出来的水」，更准确地说，它是蒸腾释放的水蒸气在袋壁遇冷凝结的结果。\n【延伸思考】为什么移栽树苗时常要剪掉部分叶片？这和减少蒸腾有什么关系？',
    '研究「空气湿度如何影响叶片失水速度」时，正确的对照安排是？',
    '一组用塑料袋罩住、一组放在暖气旁，同时改变两个条件。',
    '只观察一株植物一个上午，直接下结论。',
    '在家观察蒸腾现象（透明袋罩叶片）时，应注意什么？',
    '把袋子密封在茎上拿到烈日下暴晒。',
    '为看清导管剪断整棵植物的主茎。'),
  new LessonDeep('三态',
    '【现象引入】冰镇饮料杯外壁很快挂满水珠；晾在阳台的湿衣服却慢慢「消失」；冬天窗玻璃上会出现冰花。水在三种状态之间来回切换。\n【原理详解】水分子始终在运动。温度升高，分子获得能量、运动加快，固体熔化成液体、液体蒸发成气体；温度降低则发生凝固与凝结。熔化与蒸发需要吸收热量，凝固与凝结放出热量——这就是出汗能带走体热、冰块能让饮料降温的原因。\n【证据与案例】给冰水混合物加热，在冰完全熔化前温度保持在 0℃ 不变，吸收的热量全部用于熔化；杯壁水珠来自空气中的水蒸气遇冷凝结，而不是「杯里的水渗出来」——把一只干燥的空杯同样放进潮湿空气里，外壁照样会挂满水珠。\n【常见误解】「白气」常被当成水蒸气，其实水蒸气无色透明，看得见的白雾是水蒸气遇冷凝成的小水滴。另一个误解是「气温高于 0℃ 冰就不能存在」，冰水混合物整体就处于 0℃。\n【延伸思考】为什么下雪天反而不觉得特别冷？「融雪吸热」这个事实能帮你解释吗？',
    '比较「环境温度对冰块熔化时间的影响」时，需要控制哪些条件相同？',
    '三组分别用大小不同的冰块，看哪块化得快。',
    '用手指感觉融化进度，不记录时间。',
    '在家观察水的三态变化时，下列哪种做法安全可行？',
    '把装满水的密封玻璃瓶放入冷冻室。',
    '徒手长时间握着干冰观察升华。'),
  new LessonDeep('岩石',
    '【现象引入】山脚的碎石、河滩圆润的卵石、沙漠里的沙粒——它们可能本是同一块岩石，在漫长岁月里被「拆解」又「搬运」。\n【原理详解】风化让岩石在温差、冻融、流水、风和生物作用下逐渐破碎；侵蚀把碎屑带走。搬运介质能量越强，能搬动的颗粒越大；当流速或风速减弱，大颗粒先沉积，小颗粒被搬运得更远。砾石、沙、粉砂和黏土因此常按颗粒大小分选排列。\n【证据与案例】河流上游常见棱角分明的碎石，下游则是圆滑的卵石和细沙——搬运距离越远、碰撞磨损越久，颗粒越圆润。沙漠中的雅丹地貌是风蚀的杰作；黄土高原的深厚黄土，被认定主要由风力搬运沉积而来。\n【常见误解】有人以为「石头永远不会变」，其实风化以每年毫米甚至更小的尺度持续发生；也有人把「矿物」和「岩石」混为一谈——岩石由一种或多种矿物组成，花岗岩就含长石、石英和云母等多种矿物。\n【延伸思考】观察附近河滩或工地石堆：颗粒大小与圆润程度能否提示它们的「旅行史」？',
    '研究「颗粒大小对水中沉降快慢的影响」时，正确的做法是？',
    '把大小颗粒混在一起倒入水中，只看谁先到底。',
    '每种颗粒只用一粒，测一次就写结论。',
    '野外观察岩石与沉积物时，下列哪种行为恰当？',
    '在地质灾害警示区采集「纪念石」。',
    '为看层理用锤子敲击危岩。'),
  new LessonDeep('腐蚀',
    '【现象引入】同在户外的两把铁椅，一把锈迹斑斑，另一把完好如新——差别可能只在表面那层看不见的涂层。\n【原理详解】铁生锈是铁与氧气、水共同发生的缓慢氧化，生成疏松的水合氧化铁。锈层不能保护内部，反而让腐蚀继续深入。盐水、酸性环境会加快反应；涂漆、镀锌、涂油和制成不锈钢，都在切断「水与氧」的通路。\n【证据与案例】全世界每年因腐蚀报废的金属以亿吨计。轮船外壳常加装「更活泼」的锌块来保护船体；罐头内壁镀锡、水管内衬防腐层，都利用了类似的隔离或牺牲原理。干燥沙漠中出土的铁器千年不锈，印证了水在腐蚀中的关键地位。\n【常见误解】「不锈钢永不生锈」并不准确，长期接触盐水等含氯环境仍可能出现点蚀；「铝生锈所以更差」也错——铝氧化后生成致密薄膜，反而能保护内部。\n【延伸思考】家里的刀具、自行车链条和阳台栏杆，分别适合哪种防锈方式？',
    '比较「涂油、涂层、裸露」三种防锈方式的效果时，应保持一致的条件是？',
    '三种方式分别放在湿度不同的房间里。',
    '每天更换一种金属试件重做。',
    '在家中开展防锈小观察时，哪种做法合适？',
    '把刀具泡在盐水里加速实验并触摸锈层。',
    '给通电设备的外壳刷油观察效果。'),
  new LessonDeep('电池',
    '【现象引入】遥控器失灵，换上新电池立刻恢复；手机在低温下电量「跳水」，回到室内又慢慢回升。电池是化学能与电能之间的「搬运工」。\n【原理详解】电池内部发生氧化还原反应：负极失去电子、正极得到电子，电子经外电路定向移动形成电流；充电电池的反应可以逆向进行。锂电池能量密度高、自放电小，成为手机与电动车的主流；不同材料体系在容量、寿命和安全性上各有取舍。\n【证据与案例】电池标注的毫安时（mAh）反映可输出的电荷量；额定电压由电极材料决定，如锂离子电池单体约 3.7V。低温下反应速率下降，可用容量随之降低，这解释了冬天手机掉电快。混用新旧电池时，旧电池内阻大，反而会拖累整机。\n【常见误解】「新电池要彻底用光再充」是镍镉电池时代「记忆效应」的习惯，对现代锂电池有害——深放深充会缩短寿命。鼓包电池继续使用非常危险，应立即停用并按规定回收。\n【延伸思考】查一查家里的设备各用什么电池：纽扣锂电池、碱性电池还是锂离子组？它们的回收标志一样吗？',
    '比较不同设备电池标签的容量与用途时，更科学的记录方式是？',
    '只记「大」或「小」，不记具体数值和单位。',
    '把电池拆开对比内部材料多少。',
    '处理家里的废旧电池时，下列哪种做法符合安全与环保要求？',
    '投入普通垃圾桶随生活垃圾填埋。',
    '用火烧毁外壳后取里面的金属。'),
  new LessonDeep('冰晶',
    '【现象引入】冬天高空的卷云像丝缕羽毛，有时太阳周围会出现一圈「光环」——日晕；雨后空气里又挂着七彩虹。它们都是光与大气颗粒「合作」的作品。\n【原理详解】光在密度不同的介质中传播速度不同，穿过界面时方向偏折，这就是折射；在介质内部还会发生反射与色散。悬浮高空的六角形冰晶像无数小棱镜，折射阳光形成 22° 日晕；雨滴折射并反射阳光、同时把白光色散，形成彩虹。\n【证据与案例】日晕光环与观察者眼睛的张角约 22°，对应冰晶的最小偏向角，形态高度可重复，因此民间有「日晕三更雨」的谚语——冰晶卷云常是锋面系统的前哨。彩虹总在太阳的相反方向出现，虹霓双彩虹的颜色顺序相反。\n【常见误解】「彩虹在某个固定地点」不对，它取决于观察者的位置，每个人看到的都是「自己的」彩虹；「日晕预示地震」则没有科学依据，与谚语里的降雨线索完全是两回事。\n【延伸思考】为什么观察日晕绝不能直视太阳？用相机隔着减光设备或参考正规照片，同样能完成记录。',
    '比较不同云类照片中冰晶云的形态时，应保持一致的是？',
    '把不同年份、不同时间的照片混在一起不做标注。',
    '凭记忆描述云的样子，不保留任何图片资料。',
    '观察天空光学现象时，下列哪种做法安全？',
    '透过望远镜直接寻找太阳旁边的晕环。',
    '长时间盯着太阳确认光圈是否完整。'),
  new LessonDeep('风媒',
    '【现象引入】蒲公英的「降落伞」随风远行，松树花粉能飘出数公里；而椰子靠海水漂流，苍耳挂在动物皮毛上搭「顺风车」。种子的「行李配置」暗示了它们的旅行方式。\n【原理详解】靠风传播的种子通常小而轻，带翅、绒毛或气囊，增大滑翔与滞空能力；靠动物传播的果实常色鲜味美或有钩刺；靠水传播的种子有疏松防水的结构。结构与传播方式相适应，是长期演化的结果。\n【证据与案例】枫树翅果下落时会像直升机一样旋转滑翔，落地距离远于同质量的直落物体；兰花种子小如尘埃，可随气流升到高空；苍耳的钩刺能牢牢挂在动物身上。不同策略对应不同的传播半径。\n【常见误解】「种子越大越容易被风吹远」与事实相反——大而重的种子更靠近母株落地，但它们常储备更多养分，萌发更有优势。传播距离与竞争力是两套评价指标。\n【延伸思考】在公园远距离观察两种果实：预测它们各自靠什么传播？理由是什么？',
    '比较纸质种子模型的翼展对滑翔距离的影响时，正确的控制是？',
    '每次同时改变翼展、重量和投放高度。',
    '只投放一次，就把结果当作普遍规律。',
    '在校园观察植物果实与种子时，哪种做法恰当？',
    '摇晃树木让种子落下以便测量。',
    '采摘保护植物的果实留作标本。'),
  new LessonDeep('体感',
    '【现象引入】同样 5℃ 的天气，大风天让人觉得刺骨；30℃ 的桑拿天闷热难耐。温度计的读数没有变，「感觉」却变了。\n【原理详解】人体维持约 37℃ 的核心体温，体感取决于散热的难易。风加快皮肤表面空气流动，带走更多热量，因此风大时更冷；湿度高时汗液难以蒸发，散热受阻，因此湿热天更闷。体感还受日照、衣着和个体差异影响。\n【证据与案例】气象部门会发布体感温度预报：寒潮大风天提示「风寒效应」，高温高湿天提示「中暑风险」。运动后「风一吹就凉快」与出汗后蒸发降温，正是同一原理的生活版本。\n【常见误解】「温度计错了」——不是错，温度计量的是空气温度，不是人体散热速率。「冬天运动就不怕冷」也要小心：出汗后静止在大风中，散热反而更快，容易失温。\n【延伸思考】记录三天的气温、风力、湿度与你的穿衣选择：哪种组合下你最容易判断失误？',
    '研究「风力对相同气温下体感的影响」时，合理的记录设计是？',
    '在晴天和雨天各测一次，把差别都归因于风力。',
    '让不同的人在不同时间凭感觉打分，不记录条件。',
    '结合天气数据做穿衣与出行决策时，哪种做法更安全？',
    '雷暴大风预警生效时仍按原计划去河边跑步。',
    '高温天为「锻炼意志」长时间不补水。'),
  new LessonDeep('光泽',
    '【现象引入】金子闪闪发光，黄铁矿也闪——所以它被称作「愚人金」。单看「亮不亮」，常常认错矿物。\n【原理详解】描述矿物要综合多条独立证据：颜色、条痕（在白瓷板上划出的粉末颜色）、光泽（金属、玻璃、珍珠、丝绢等）、解理与断口、硬度（莫氏 1—10 级）和密度。黄铁矿与金的条痕一黑一黄、硬度一硬一软，立刻区分。\n【证据与案例】方解石滴稀盐酸会剧烈冒泡，是野外鉴别的重要手段；云母可以剥成薄片；石英能在玻璃上划出痕迹。地质工作者随身带一块白瓷板和小刀片，靠组合特征快速初判。\n【常见误解】「颜色相同就是同一种矿物」错得最远——许多矿物都有无色、白色变种；「名字里带金就含金」也常翻车，「愚人金」黄铁矿就不含金。\n【延伸思考】用图片比较两种矿物：列出至少四项观察特征，并写下一项你还需要查证的属性。',
    '用图片比较两种矿物特征时，更规范的做法是？',
    '只写「很像」或「不一样」，不记录具体特征。',
    '按网络昵称判断成分，不核对任何资料。',
    '在没有采集许可的情况下学习矿物鉴定，合适的方式是？',
    '在自然保护区敲取矿物标本。',
    '品尝矿物粉末确认味道。'),
  new LessonDeep('用电安全',
    '【现象引入】插线板上印着「250V 10A」字样，插满电器后摸上去发烫——这已经是过载的信号。\n【原理详解】插线板有额定电流上限，接入的总功率等于各设备功率之和。超过额定值时导线发热加剧，绝缘老化甚至引发火灾。保护措施是分层的：保险丝在电流过大时熔断，断路器过流跳闸，漏电保护器检测到漏电快速切断。它们能降低风险，但不能替代正确的使用习惯。\n【证据与案例】典型风险场景：湿手拔插头（水降低皮肤电阻）、多个大功率电器共用一个插线板（如电暖器加热水壶）、破损电线缠胶带继续用。消防部门的统计显示，电气原因长期位居火灾诱因前列。\n【常见误解】「有漏电保护就绝对安全」不成立，它防漏电不防过载；「大功率电器轮流用就行」也要看插线板额定值。发现发烫、异味、火花等异常，应立即断电并告知成人或专业人员。\n【延伸思考】数一数家里同一插线板上的设备功率总和，与插线板标称值比较，写出你的结论。',
    '识别插线板过载风险时，需要记录的关键数据是？',
    '只数插孔数量，不看每台设备的功率。',
    '只数电器个数，不看额定电流标识。',
    '发现家中电线外皮破损时，正确的第一反应是？',
    '用透明胶带缠紧后继续使用。',
    '用手试探插头是否还带电。'),
  new LessonDeep('声音',
    '【现象引入】吉他弦被拨动后，放在弦上的纸屑会「跳舞」；说话时把手轻放在喉咙上能感到振动。声音的源头是振动。\n【原理详解】振动物体推动周围空气形成疏密相间的声波，传入耳内带动鼓膜振动。频率（每秒振动次数，单位赫兹）决定音调；振幅决定响度；波形差异带来音色不同——这让我们能分辨同一音量的钢琴与小提琴。声波需要介质，真空中无法传播。\n【证据与案例】真空罩里的闹钟越抽气越无声，证明传播需要介质，宇航员在舱外要靠无线电交流。橡皮筋绷得越紧、有效振动长度越短，频率越高、音调越高——弦乐器调音用的正是这个关系。\n【常见误解】「声音大就传得远」不严谨，响度与传播距离是两个概念；「音调高就是响」混淆了频率与振幅。科幻电影里太空爆炸的巨响，在真空中并不存在。\n【延伸思考】设计一张声音观察表：物体、动作、音调高低、响度强弱和你的解释，比较三组数据。',
    '比较「橡皮筋松紧对音调的影响」时，必须控制的变量是？',
    '同时更换橡皮筋材料和拨动位置。',
    '凭听一次的印象直接给音调排序。',
    '在家中安全探索声音与振动时，合适的做法是？',
    '把音量开到最大观察窗户共振。',
    '对着他人耳朵近距离吹哨比较响度。'),
  new LessonDeep('气压',
    '【现象引入】吸管一吸，饮料上升；吸盘按在墙上就「粘」住。这些「吸力」其实来自看不见的空气压力。\n【原理详解】大气压来自空气的重力，向四面八方施加，海平面标准值约 101 千帕。用嘴吸吸管，是降低了管内气压，管外的大气压把液体「压」上去；吸盘是排出内部空气，外侧大气压把它压在墙面上。海拔越高空气越稀薄，气压越低，水的沸点也随之下降。\n【证据与案例】马德堡半球实验中，两队马才拉开抽成真空的铜球，震撼展示了大气压的力量。高原地区水不到 100℃ 就沸腾，米饭煮不熟，需要高压锅——密闭升压让沸点升到约 110℃ 以上。\n【常见误解】「是吸管把水吸上来的」混淆了主因：真正推水上升的是管外大气压与管内低压的差；「真空有吸力」也不对，吸力只是压强差的表象。\n【延伸思考】观察三件利用气压差的生活用品（吸盘挂钩、滴管、保温杯塞），各画出内外压强示意图。',
    '解释「吸管使液体上升」的现象时，最有力的证据链是？',
    '只说「水自己会往上爬」，不比较内外压强。',
    '换十种饮料各试一遍，证明「都能吸上来」。',
    '在家体验气压现象时，哪种做法安全？',
    '加热密闭容器观察气压变化。',
    '给密封瓶持续充气测试耐压极限。'),
  new LessonDeep('微生物',
    '【现象引入】面团放在温暖处会慢慢膨胀，酸奶是牛奶「变」出来的，堆肥几天后发热冒气——看不见的微生物正在忙碌。\n【原理详解】酵母菌把糖分解为二氧化碳和酒精，让面团布满气孔；乳酸菌把乳糖转为乳酸，牛奶因此凝固变酸。微生物生长需要合适的温度、水分和养料，「控制条件」就是人类驯化发酵的手段。同理，冷藏延缓繁殖，高温灭菌直接杀灭。\n【证据与案例】面包的蓬松来自酵母产生的二氧化碳气泡；泡菜的酸香来自乳酸菌；豆瓣酱要经过数月发酵。巴氏消毒法用适度加热既灭菌又尽量保留风味，是食品工业的基石之一。\n【常见误解】「发酵等于食物坏了」不成立——可控发酵是安全工艺，被杂菌污染的腐败才是问题。「闻着没异味就能吃」不可靠：某些毒素无色无味，保质期与储存条件才是判断依据，来源不明的发酵食品不应食用。\n【延伸思考】对比酸奶、鲜奶和常温奶的标签：保质期与储存条件为什么差这么多？',
    '比较两种食品标签的保存条件时，应记录的核心信息是？',
    '只比较包装颜色和广告语。',
    '把两种食品都开封放置一周后再比较。',
    '遇到家中自制但外观异常的发酵食品，正确的处理是？',
    '加热一下继续食用。',
    '先尝一小口判断有没有变质。'),
  new LessonDeep('循环利用',
    '【现象引入】同样的空饮料瓶：随手一扔是垃圾，进回收箱是资源，洗净重复使用则连回收的能耗都省下了。顺序不同，价值完全不同。\n【原理详解】废弃物管理讲「3R 优先序」：减量（Reduce）优先于重复使用（Reuse），重复使用优先于回收（Recycle）。回收不是终点——塑料熔融再造粒、金属重熔、纸张打浆都消耗能源且有材料损耗，塑料往往只能降级使用。所以少产生、多复用，比「都拿去回收」更高效。\n【证据与案例】用一吨废钢炼钢，比用铁矿石大幅节能减排；回收铝罐省下的电解能耗，让铝回收具备明显的经济价值。而沾满油污的纸盒、混合多种材质的复合包装，常因难分拣而失去回收价值——分类质量决定回收效果。\n【常见误解】「印了可回收标志就一定会被回收」不成立，最终取决于当地回收体系与物品状态；「扔进回收箱就是环保」忽略了减量与复用的更高优先级。电池、药品、含汞灯管须按当地规定单独处理。\n【延伸思考】记录你一天产生的废弃物：哪一件本可以不产生？哪一件可以复用？',
    '评估「一周减废行动」的效果时，更合理的记录方式是？',
    '只在周末凭回忆估算一次丢弃总量。',
    '把所有垃圾混合称重，不区分类别。',
    '处理废旧电池和过期药品时，正确做法是？',
    '和厨余垃圾一起丢进普通垃圾桶。',
    '把药品冲进下水道「稀释处理」。'),
  new LessonDeep('测量',
    '【现象引入】同一张课桌，三次量出 119.8cm、120.2cm、120.0cm——工具没坏，人也认真，差异从哪来？\n【原理详解】任何测量都存在误差：工具精度限制（刻度只到毫米）、环境干扰（温度变化使刻度尺热胀冷缩）、读数视角（视线不垂直产生视差）。误差不能消灭，但可以削弱：多次测量取平均、记录单位和条件、选用合适的量程与精度。\n【证据与案例】实验室天平要求「称量三次取平均」；体育课计时安排两名计时员相互校核。国际单位制把「米」定义在光速上，正是为了让基准更稳定。科学家报告结果时必须写「数值 ± 不确定度」，不带误差说明的数据是不完整的。\n【常见误解】「平均值一定等于真实值」不成立，它只是更可靠的估计；「误差就是错误」也不对——错误（如看错刻度）可以避免，误差只能削弱；「小数位越多越精确」是形式主义，精度取决于工具与方法。\n【延伸思考】连续三次测量同一物品并计算平均值：你的三次结果相差多少？差异可能来自哪个环节？',
    '为提高一次长度测量的可靠性，最规范的做法是？',
    '只测一次，但把估读位多写两位小数。',
    '换三把刻度混乱的尺子各测一次取最大值。',
    '在家开展测量练习时，下列哪种做法合适？',
    '用钢卷尺贴着运转中的风扇叶片量半径。',
    '站在晃动的椅子上测量柜顶高度。'),
  new LessonDeep('摩擦',
    '【现象引入】冰面行走容易摔跤，砂纸能打磨木头，自行车刹车一捏就停——都是同一个力在起作用：摩擦力。\n【原理详解】两个接触面之间发生相对运动或有相对运动趋势时，会产生阻碍相对运动的摩擦力。影响滑动摩擦大小的主要是压力和接触面粗糙程度，与名义接触面积关系不大。摩擦并非总是「阻力」：没有摩擦，人无法行走、车辆无法起步和制动、筷子夹不起食物。\n【证据与案例】鞋底花纹和轮胎纹路增加粗糙程度防滑；磁悬浮与气垫以「隔开接触面」的方式减小摩擦；机械表加注润滑油形成油膜，把干摩擦变为油膜内摩擦。刹车片磨损到限值必须更换，本质是粗糙层被磨薄。\n【常见误解】「越光滑摩擦越小」只在一定范围内成立，极光滑表面间反而可能出现分子黏附增大阻力；「摩擦力一定是阻力」错——人走路时，地面给脚向前的摩擦力正是动力。\n【延伸思考】列出三件生活用品：它们分别在「增大」还是「减小」摩擦？手段各是什么？',
    '比较「接触面对小车滑行距离的影响」时，必须保持相同的是？',
    '每次换不同重量的小车并改变推力大小。',
    '在不同高度的斜面上释放小车。',
    '在家中安全体验摩擦的例子是？',
    '在楼梯扶手上滑行对比不同衣料的摩擦。',
    '骑行中猛捏刹车测试车轮抱死。'),
  new LessonDeep('浮力',
    '【现象引入】同一块橡皮泥，揉成球会沉底，捏成小船却能浮起——重量没变，浮沉却变了。\n【原理详解】液体对浸入其中的物体有竖直向上的托力，即浮力。阿基米德原理指出：浮力等于物体排开液体所受的重力。实心橡皮泥排开的水少，浮力小于重力就下沉；捏成船形后排开的水量大增，浮力足以托起相同的重量。\n【证据与案例】钢制轮船靠巨大空心舱室排开巨量海水浮于水面；潜艇通过水舱注水、排水改变自重实现下潜上浮；饺子煮熟后上浮，是因为受热后内部气体膨胀、整体密度变小。\n【常见误解】「重的一定沉、轻的一定浮」混淆了质量与密度；「浮力只与物重有关」忽略了排开体积才是决定浮力的量。船体上的载重线标志正是提醒：超载会让排开体积不足、储备浮力不足，风险陡增。\n【延伸思考】为什么超载的船只危险？请用「自重增加但排开体积有限」解释一遍。',
    '研究「形状对浮沉的影响」时，正确的控制条件是？',
    '比较橡皮泥船和塑料积木船的浮沉。',
    '每次往水里加盐改变液体密度。',
    '在家用一盆水做浮沉小实验时，安全的做法是？',
    '到野外池塘测试自制小船。',
    '把装满水的玻璃盆放在桌沿做实验。'),
  new LessonDeep('镜面',
    '【现象引入】汽车后视镜上写着「物体比看起来更近」，放大镜把报纸放大，近视眼镜却让世界变小。同为「镜片」，分工截然不同。\n【原理详解】平面镜反射成像：正立、等大、左右相反，像与物到镜面的距离相等。凸透镜（中间厚）使光线会聚，物距合适时成倒立放大的实像（投影仪）或正立放大的虚像（放大镜）；凹透镜使光线发散，用于矫正近视。凸面后视镜扩大视野但缩小像——这正是那句警示语的科学依据。\n【证据与案例】牙医的口镜是平面镜，便于看清正立的像；老花镜是凸透镜，补偿调节力不足；马路弯道旁的凸面镜让司机看到拐角盲区。相机镜头由多片透镜组合，逐项校正单片透镜的变形与色散。\n【常见误解】「放大镜倍数越高越好」忽略了高倍伴随视野变小与边缘畸变；「平面镜把像左右颠倒」更准确的说法是前后对称导致左右互换。透过装水的圆杯看字会放大——那是水柱充当了凸透镜。\n【延伸思考】找三件光学用品（平面镜、放大镜、眼镜镜片），判断它们分别利用反射、会聚还是发散。',
    '比较平面镜与透镜的成像特征时，应控制的观察条件是？',
    '每次改变物距、角度和亮度后只记录「好不好看」。',
    '把镜片拆开后对着灯泡直视。',
    '了解光学器件时，下列哪种方式安全？',
    '用放大镜聚太阳光照射皮肤测试焦点温度。',
    '用激光笔照射镜面观察反射光路。'),
  new LessonDeep('简单电路',
    '【现象引入】教室一个开关管一排灯，家里一个开关管一盏灯；老式小彩灯一个坏了整串熄灭，路灯却彼此无关。电路的「连接方式」决定了行为。\n【原理详解】电流需要闭合回路才能持续。串联电路只有一条路径，电流处处相同，一个元件断开则全路熄灭；并联电路有多条支路，各支路独立工作、互不影响。家庭用电是并联，所以每个电器都能独立开关；开关要与被控元件串联才能有效控制。\n【证据与案例】老式小彩灯串联，一只灯丝断了整串不亮；楼道「双控开关」让楼梯上下都能控制同一盏灯，是两个单刀双掷开关的巧妙组合；城市路灯各自独立，正是并联结构。\n【常见误解】「电流从正极出发被用掉一部分，回到负极就变少」错——串联电路电流处处相等，电器消耗的是电能（伴随电压降落），不是电流。不能用裸导线接电池做实验：短路电流巨大，会剧烈发热甚至引发危险。\n【延伸思考】画出家里一个房间的照明简图：两个灯、两个开关，标出串并联关系。',
    '在电路图上判断「开关断开影响哪些灯」时，正确的分析步骤是？',
    '只数图里灯的总数，认为开关一断全部熄灭。',
    '按灯泡亮度排序，认为亮的先熄灭。',
    '学习家庭照明的控制方式时，安全的途径是？',
    '带电拆开墙壁开关研究接线。',
    '用导线直接连接电池两端演示短路。'),
  new LessonDeep('热传递',
    '【现象引入】铁勺放在热汤里，勺头很快烫手，勺柄却还温的；暖气片让整个房间暖起来；太阳隔着真空也能晒热大地。三种「搬家」方式各走各的路。\n【原理详解】热量自发从高温物体传向低温物体，途径有三种：传导（直接接触，分子振动逐层传递，金属是良导体）、对流（流体受热上升、遇冷下降形成循环）、辐射（以电磁波传播，无需介质）。保温设计就是三路围堵：真空夹层断传导与对流，镀银反射层断辐射，密封空气层减缓对流。\n【证据与案例】冬天穿羽绒服不是「产生热」，而是锁住静止空气、降低导热；暖气片装在房间下方，热空气上升形成对流循环；保温杯的真空夹层几乎消除传导与对流，内壁镀银把辐射反射回去。\n【常见误解】「冷的东西不传热」不严谨，热量净流向从高温到低温，微观上是双向交换；「金属摸着凉等于温度低」常错——室内金属和木头的温度相同，金属导热快、带走手温快，所以感觉凉。\n【延伸思考】分析保温杯的三层设计，分别对应阻断哪一种传热方式？',
    '比较不同保温材料的隔热效果时，应保持相同的是？',
    '三组分别倒入不同温度的热水。',
    '各组分隔不同时长才记录一次温度。',
    '在家观察热传递现象时，哪种做法安全？',
    '徒手触摸炉边的金属锅判断温度。',
    '盖着密封盖加热保温杯观察效果。'),
  new LessonDeep('食物营养',
    '【现象引入】两包饼干：A 每份 30 克标「能量 500 千焦」，B 每份 45 克标「690 千焦」——B 更「高热量」吗？先别急着下结论。\n【原理详解】我国营养成分表通常以「每 100 克」或「每份」标注能量、蛋白质、脂肪、碳水化合物和钠。比较不同食品前必须统一到相同基准：同一克数或同一份量。换算关系「1 克钠约等于 2.5 克盐」有助于估算盐摄入；NRV% 表示占每日参考量的比例。\n【证据与案例】上例中 A 约合每 100 克 1667 千焦，B 约合每 100 克 1533 千焦——按每百克比较，B 反而更低。「每份」的大小由企业设定，从 15 克到 100 克不等，是标签比较中最常见的陷阱。\n【常见误解】「标了零脂肪就一定利于控制体重」未必，糖含量同样关键；「数值高等于不健康」也片面。标签是理解食品的工具，不是医疗建议，特殊饮食需求应咨询专业人员。\n【延伸思考】挑两种常吃零食，按每 100 克统一换算后填进同一张表，结论会变吗？',
    '比较两种食品的钠含量时，第一步应该做什么？',
    '直接比较标签上并排数字的大小。',
    '参考包装上的广告语和代言形象。',
    '用标签数据了解饮食时，合理的做法是？',
    '把某种「低钠」食品当作可以不限量食用。',
    '因为某项数值偏高就禁食一整类食物。'),
  new LessonDeep('呼吸',
    '【现象引入】安静时你每分钟呼吸约 16—20 次；跑完 400 米，呼吸急促、心跳加快。身体内部刚经历了一场「调度」。\n【原理详解】运动时肌肉耗能剧增，需要更多氧气来分解有机物供能，同时产生更多二氧化碳。神经系统自动加深加快呼吸、提升心率，把氧气更快送到组织。呼吸频率与运动强度正相关，但个体差异明显；运动后恢复到安静水平的速度，是心肺适能的直观指标。\n【证据与案例】体育课上「静坐—步行—慢跑」的呼吸计数实验能清楚呈现梯度；长期锻炼者安静心率常低于普通人，说明心脏每搏输出量提高。运动后放慢节奏深呼吸，有助于平稳恢复。\n【常见误解】「喘得越厉害锻炼效果越好」不成立，过度换气可能头晕；「憋气能提高表现」只在特定力量技巧中有限使用，不适合日常锻炼。出现胸闷、头晕应立即停止并寻求成人帮助。\n【延伸思考】记录你静坐与步行后每分钟的呼吸次数：两次相差多少？测量时需要注意什么条件？',
    '测量「不同活动强度下的呼吸频率」时，应控制的条件是？',
    '在饭后立即测一次、深夜测一次作对比。',
    '边走路边数，凭大概估计次数。',
    '做呼吸与运动的自我观察时，哪种做法符合安全边界？',
    '跑到明显头晕才停下来记录「极限数据」。',
    '刻意长时间憋气比较耐受时间。'),
  new LessonDeep('月相',
    '【现象引入】农历初一几乎看不见月亮，十五一轮圆月——月亮的「形状」天天在变，但它自己从未变形。\n【原理详解】月球不发光，只反射太阳光，且总有一半被照亮。月球绕地球公转，日地月相对位置逐日改变，地球上看到的受光区域随之盈亏，周期约 29.5 天，农历的朔望月正是据此制定。月相与月亮离地球的远近无关，与「地球影子挡住月亮」也无关——那是月食。\n【证据与案例】上弦月出现在农历初七八的傍晚西部天空，亮面朝西；下弦月在农历二十二三的深夜东部天空，亮面朝东，「上上上西西、下下下东东」的口诀概括了这一规律。月食只发生在望日且月亮进入地影时，全食呈暗红色。\n【常见误解】「月相是云遮挡的结果」最常见也最离谱；「满月整夜挂在天上」倒是真的——望月日落而升、日出而落。连续观察一个月，比任何文字描述都更能纠正误解。\n【延伸思考】连续一周记录月亮的形状、方位和观察时间：你能预测下一次满月的日期吗？',
    '研究月相变化规律时，最可靠的观察设计是？',
    '只在满月当晚看一次并拍照存档。',
    '把不同年份的月亮照片随机打乱后比较。',
    '连续观察月相时，哪种做法安全合理？',
    '深夜独自到郊外无照明处观测。',
    '用望远镜长时间盯着亮星不休息。'),
  new LessonDeep('地震',
    '【现象引入】桌上的积木塔轻轻一晃就倒，而且总在薄弱层折断——建筑抗震与避险路线的选择，都遵循「找薄弱、避坠物」的同一逻辑。\n【原理详解】地震是地壳快速释放能量引起的振动。震级衡量释放的能量，烈度衡量某地受影响的程度——一次地震只有一个震级，不同地点烈度不同。破坏往往来自建筑倒塌与坠落物。避险核心是「伏地、遮挡、抓牢」：就近躲到坚固桌下或承重墙角，护住头颈；摇晃停止后有序疏散到开阔集合点。\n【证据与案例】学校疏散演练中，不同班级路线错开、楼梯分侧通行，避免拥堵；教室里的吊灯、书柜和高窗被列入「风险清单」。地震预警系统利用电波快于地震波的特点，可争取数秒到数十秒的避险时间。\n【常见误解】「地震时立刻冲下楼」是最危险的误区之一——楼梯间坠物与拥挤风险高，通常先就近躲避、震停后再疏散；「躲在窗边等救援」也不可取，窗户是玻璃破裂与坠物的高危区。真正的应急行动必须遵从学校、社区和现场指挥的正式指引。\n【延伸思考】对照家庭或学校的官方疏散图，标出你常在位置的两个就近掩体和集合点。',
    '设计家庭避险路线时，评估的核心要素是？',
    '哪条路最近就选哪条，不考虑坠物风险。',
    '只数出口数量，不核对集合点位置。',
    '参加学校地震演练时，正确的态度是？',
    '当成游戏慢慢走，反正不是真地震。',
    '自创「跳窗更快」的路线挑战规则。'),
  new LessonDeep('城市光',
    '【现象引入】市中心夜里亮如白昼却难得见几颗星，郊外山顶银河清晰可见——过量的夜间照明正在「擦掉」星空。\n【原理详解】光污染指过强、方向不当或时段不当的人造光。向上散射的灯光抬高天空背景亮度，星星的对比度随之降低；直射人眼产生眩光。生态影响同样真实：趋光昆虫、候鸟的导航都可能被打扰。改善路径：灯具加装全遮挡向下照射、按需定时开关、控制色温与亮度。\n【证据与案例】「暗夜保护区」通过规范照明保留星空资源；路灯加装平切口灯罩后，路面照度不减、天空亮度明显下降；深夜自动调光的校园照明兼顾安全与节电。夜间用「可见星数」可以粗略评估当地光污染等级——这正是适合学生的记录指标。\n【常见误解】「越亮越安全」并不总成立，眩光反而制造视觉盲区；「灯不贵就全开」忽略了能耗与生态成本。好的照明设计目标是「该亮的地方亮、该暗的时间暗」。\n【延伸思考】在附近选两个地点（如路灯下与楼间小路），记录同一晚的可见星数，差异说明了什么？',
    '比较不同地点的光污染程度时，应控制的条件是？',
    '一个晴天晚上和一个阴天晚上各测一次。',
    '只描述「亮」或「不亮」，不记录可见星数。',
    '为改善夜间光环境提出建议时，恰当的依据是？',
    '要求把小区所有灯换成最大瓦数。',
    '为「更亮」主张拆除灯具的遮挡罩。'),
  new LessonDeep('数据图表',
    '【现象引入】同一份班级体温记录，写成数字列表让人眼晕，画成折线图一眼看出「周三略高」——图表不是装饰，是思考工具。\n【原理详解】图表类型服务于问题：表格适合精确定位数值；柱状图比较类别差异；折线图展现随时间变化的趋势；饼图表达占比结构。制图基本规范：坐标轴标单位、注明数据来源与时间范围、合理选择起点——纵轴起点被压缩会放大差异、误导判断。\n【证据与案例】某些广告中「销量翻倍」的柱状图把纵轴起点设在 90，微小的变化被画成巨大反差；气象台发布的逐日气温折线图保留完整起点与单位，趋势才可信。数据表达的核心：让读者既能看到结论，也能核对前提。\n【常见误解】「图比表高级」错——需要精确读数时表格更强；「越花哨越好」反而干扰读数。省略单位和时间范围，会让数字「无家可归」，无法复查。\n【延伸思考】把你一周的学习时长画成折线图、各科占比画成饼图：两种图各回答了什么表格答不好的问题？',
    '为「一周气温变化」选择表达方式时，首要考虑的是？',
    '哪种图颜色更多、更吸引人。',
    '把数据打乱顺序后画成柱状图。',
    '向同学展示数据成果时，规范的做法是？',
    '去掉单位和来源，让图面更简洁。',
    '调整纵轴起点来夸大变化幅度。'),
  new LessonDeep('科学传播',
    '【现象引入】「震惊！研究发现百分之九十的人都……」——这类标题你一定见过。它是科学发现，还是流量话术？\n【原理详解】一条可靠的科学信息通常具备：可核查的来源（作者、机构、原始研究）、明确的证据类型（样本量、对照设计）、适用范围与限制说明。夸大表达的常用手法包括把「相关」说成「因果」、把动物实验说成「对人体有效」、用「所有人、必须、彻底」抹掉边界。转发前先做三件事：查来源、看样本、找限制。\n【证据与案例】「每天喝咖啡的人更长寿」来自观察性研究，可能是生活习惯差异造成的混杂，不能直接归因于咖啡；某物质「体外能杀灭细胞」不等于「口服治病的药」。科学写作惯例是保留不确定性——「提示」「可能」「在某种条件下」，这些措辞恰恰是可信度的标志。\n【常见误解】「有研究两个字就是科学」忽略了研究的质量分层；「一篇新研究就能推翻共识」也不常见——新证据要经过重复验证与同行评议，才可能修订结论。科普的价值不在「讲得有趣」，而在让读者知道证据从哪来、哪里仍不确定。\n【延伸思考】挑一篇你刷到的健康类消息，标出事实句、推测句和需要查证的句子，为它做一张「核验卡」。',
    '评估一条「研究证明」类信息时，应优先核查的是？',
    '标题是否吸引人、点赞量多不多。',
    '结论是否与自己原有的想法一致。',
    '面对一条无法核实来源的「养生妙招」，合适的处理是？',
    '先转发给家人提醒再说。',
    '按「宁可信其有」直接照做一周。')
]

function findLessonDeep(title: string): LessonDeep | undefined {
  for (let i = 0; i < LESSON_DEEP_LIST.length; i++) {
    if (title.includes(LESSON_DEEP_LIST[i].key)) {
      return LESSON_DEEP_LIST[i]
    }
  }
  return undefined
}

// 练习中心题库：30 道可作答选择题，均来自对应课程的独立命题。
class PracticeQuestion {
  readonly course: string
  readonly question: string
  readonly correct: string
  readonly wrongA: string
  readonly wrongB: string

  constructor(course: string, question: string, correct: string, wrongA: string, wrongB: string) {
    this.course = course
    this.question = question
    this.correct = correct
    this.wrongA = wrongA
    this.wrongB = wrongB
  }
}

const PRACTICE_QUESTIONS: PracticeQuestion[] = [
  new PracticeQuestion('电磁与能源', '要比较线圈匝数对磁性的影响，最合适的方案是？', '只改变线圈匝数，保持电池和铁芯相同。', '同时更换电池、铁芯和线圈。', '只凭手感判断，不做记录。'),
  new PracticeQuestion('太阳能与风能', '为什么要连续记录多天的太阳能或风能条件？', '天气会变化，多天数据更能反映规律。', '一天的数据已经能代表全年。', '只需要记录设备的颜色。'),
  new PracticeQuestion('光合作用', '光合作用中最关键的能量来源是？', '阳光提供的光能。', '土壤本身提供的光能。', '叶片的颜色自动产生能量。'),
  new PracticeQuestion('植物的水循环', '透明袋内出现水珠时，较合理的解释是？', '叶片释放的水汽在袋壁凝结。', '植物从袋外吸进了水珠。', '水珠证明叶片在制造塑料。'),
  new PracticeQuestion('水的三态', '冰水杯外壁的水珠主要来自哪里？', '空气中的水蒸气遇冷凝结。', '杯子内部的水穿过杯壁。', '冰块自动变成了杯外的水。'),
  new PracticeQuestion('岩石与地貌', '流水速度逐渐变慢时，通常先沉积的是？', '颗粒较大、较重的材料。', '所有颗粒永远同时沉积。', '完全不受颗粒大小影响。'),
  new PracticeQuestion('金属腐蚀', '为了比较防锈效果，最需要保持相同的是？', '金属种类和观察时间。', '每组使用完全不同的金属。', '只拍一张照片就结束。'),
  new PracticeQuestion('矿物与电池', '废旧电池更合适的处理方式是？', '按当地规则投放到指定回收渠道。', '拆开看看内部材料。', '和普通纸张混放。'),
  new PracticeQuestion('冰晶折射', '观察日晕时最安全的做法是？', '避开直视太阳，使用正规资料辅助判断。', '长时间盯着太阳看细节。', '用放大镜观察太阳。'),
  new PracticeQuestion('风媒传播', '哪种特征更可能帮助种子借风传播？', '轻小、具有绒毛或翅状结构。', '更重且表面完全光滑。', '必须具有鲜艳颜色。'),
  new PracticeQuestion('体感温度', '风力增大时，人体在相同气温下可能？', '散热更快，感觉更凉。', '一定感觉更热。', '完全没有任何影响。'),
  new PracticeQuestion('矿物光泽', '识别矿物时更可靠的做法是？', '结合多个特征，并使用可信资料核对。', '只看一种颜色就下结论。', '根据名字猜测成分。'),
  new PracticeQuestion('家庭用电安全', '发现电线外皮破损时，更合适的做法是？', '停止使用并告诉成人或专业人员处理。', '用胶带随意缠好后继续使用。', '用手测试是否仍然带电。'),
  new PracticeQuestion('声音与振动', '改变橡皮筋松紧后，最适合比较的变量是？', '保持材料相同，只改变松紧程度。', '同时换材料、长度和弹拨方式。', '不记录任何变化，只凭记忆判断。'),
  new PracticeQuestion('空气与气压', '使用吸管时，液体上升更合理的解释是？', '吸管内压强变小，外部空气压强推动液体上升。', '液体主动沿吸管爬上来。', '空气只会向上施加压力。'),
  new PracticeQuestion('微生物与发酵', '遇到来源不明、外观异常的发酵食品，正确做法是？', '不食用，并请成人按食品安全原则处理。', '先尝一口再判断。', '把它和其他食品混在一起保存。'),
  new PracticeQuestion('循环利用', '处理废旧电池时，最合适的方式是？', '遵循当地规定交给指定回收渠道。', '拆开提取里面的材料。', '和厨余垃圾混合投放。'),
  new PracticeQuestion('科学测量与误差', '为什么要记录单位和测量条件？', '它们让结果可以被理解、比较和复查。', '数字本身永远不需要背景。', '只要结果好看就可以省略。'),
  new PracticeQuestion('摩擦与运动', '要比较表面对滑行距离的影响，应保持什么相同？', '小车、起点和推力。', '每次换一辆车并改变推力。', '只凭感觉说哪一面更滑。'),
  new PracticeQuestion('浮力与密度', '同样一块橡皮泥压成小船后更容易漂浮，主要因为？', '排开水的体积增大。', '橡皮泥的质量自动消失。', '水不再对它产生作用。'),
  new PracticeQuestion('镜面与透镜', '平面镜中的像通常具有哪种特征？', '正立且与物体大小相近。', '一定倒立且缩小。', '完全不受观察角度影响。'),
  new PracticeQuestion('简单电路', '并联电路中一条支路断开时，另一条支路通常？', '仍可能继续工作。', '一定同时停止。', '会把电能变成磁铁。'),
  new PracticeQuestion('热传递与保温', '保温层主要起到什么作用？', '减慢热量交换。', '让热量完全消失。', '让所有物体温度立刻相同。'),
  new PracticeQuestion('食物营养标签', '比较两份食品的钠含量前，最先要确认什么？', '是否按相同份量标示。', '包装颜色是否相同。', '广告语是否吸引人。'),
  new PracticeQuestion('呼吸与运动', '运动后呼吸加快更合理的解释是？', '身体对氧气和能量的需求增加。', '肺部停止工作。', '所有人的数值必然完全相同。'),
  new PracticeQuestion('月相观察', '月相变化的主要原因是？', '日地月相对位置变化。', '月球每天改变自身形状。', '云层把月亮切成不同形状。'),
  new PracticeQuestion('地震与防灾', '设计避险路线时，更应该优先避开什么？', '玻璃、高书架和可能坠落物。', '开阔出口与集合点。', '老师或现场指挥的提醒。'),
  new PracticeQuestion('城市光污染', '减少不必要光污染的做法是？', '让光向下照射并按需开启。', '把所有灯永久调到最亮。', '用强光直射邻居窗户。'),
  new PracticeQuestion('数据图表', '想观察一周温度如何变化，通常更适合用？', '折线图。', '只写一个形容词。', '没有单位的随机图片。'),
  new PracticeQuestion('科学传播', '看到「研究证明所有人都必须这样做」时，第一步更合适的是？', '核对研究来源、样本和适用范围。', '立刻转发给所有人。', '只因标题醒目就相信。')
]

class PracticeOption {
  readonly text: string
  readonly isCorrect: boolean

  constructor(text: string, isCorrect: boolean) {
    this.text = text
    this.isCorrect = isCorrect
  }
}

const PLAN_TOPICS: string[] = ['能量与技术', '生命与环境', '地球与天气', '科学方法', '健康与安全', '数据与信息']
const PLAN_FOCUS: string[] = [
  '观察家庭设备的能量转化，记录功率、使用时长与必要性，形成一条节能建议。',
  '连续观察同一株植物，比较光照、水分与叶片状态，避免用一次观察下结论。',
  '记录气温、云况、风力与降水，把天气数据转成安全、可复查的出行准备。',
  '练习控制变量、重复测量与误差记录，用三组数据写出一条谨慎结论。',
  '读懂食品标签与运动后的身体信号，遵守安全边界，不把练习当作诊断。',
  '用图表和来源核验把一条科学信息讲清楚，标明单位、来源与适用范围。'
]

function planTaskText(day: number, topic: string): string {
  if (day === 0) return '第 1 天｜确定「' + topic + '」里的一个研究问题，写下可验证的猜想。'
  if (day === 1) return '第 2 天｜列出需要保持相同的控制条件，和一个只改变的自变量。'
  if (day === 2) return '第 3 天｜在「我的探究」里新建课题，录入第一组观测数据。'
  if (day === 3) return '第 4 天｜再录入两组数据，检查单位、条件和记录是否一致。'
  if (day === 4) return '第 5 天｜阅读自动统计结果，写下一处仍需更多证据的地方。'
  if (day === 5) return '第 6 天｜完成一节相关课程的概念题，并做一道情境思考题。'
  return '第 7 天｜生成探究报告，回顾证据链，提出下一个想验证的问题。'
}

// 去除会被用作记录分隔符的字符，保证本机存储格式不被用户输入破坏。
function safeField(v: string): string {
  return v.split('|').join('').split('\n').join(' ')
}

@Entry
@Component
struct Index {
  @State section: number = 0
  private pageScroller: Scroller = new Scroller()
  @State lessonTitle: string = '电磁与能源：让电流变成力量'
  @State lessonCategory: string = '能量与技术 · 第 1 课'
  @State lessonGoal: string = '认识电流、磁场与线圈的关系，理解电磁铁在生活中的应用。'
  @State lessonConcept: string = '通电导线周围会产生磁场；线圈和铁芯能让磁性更集中、更明显。'
  @State observationTask: string = '观察家中的门铃、风扇或充电线：它们分别把哪一种能量转化成了哪一种能量？'
  @State lessonReading: string = '把现象、证据和解释分开记录：先描述看见了什么，再提出可以验证的原因。'
  @State challengePrompt: string = '制作一张“能量从哪里来、到哪里去”的箭头图，并标出你尚不确定的一步。'
  @State quizQuestion: string = '哪一种做法更符合科学探究？'
  @State quizCorrect: string = '只改变一个条件，并记录可比较的结果。'
  @State quizWrongA: string = '先决定结论，再挑选支持它的现象。'
  @State quizWrongB: string = '看到一次结果后就认为所有情况都相同。'
  @State lessonBodyParagraphs: string[] = ['【现象引入】把一根导线接上电池，靠近指南针，指针会发生偏转；断开电流，指针又回到原位。门铃、扬声器、电风扇和电磁起重机里，都藏着同样的「电生磁」现象。', '【原理详解】1820 年，奥斯特发现通电导线周围存在磁场，磁场方向与电流方向有关。把导线绕成线圈，每一圈的磁场相互叠加，磁性明显增强；在线圈中插入铁芯，铁芯被磁化，磁性会更加集中。电磁铁的强弱主要由电流大小、线圈匝数和铁芯材料共同决定。', '【证据与案例】工业电磁起重机通电时能吸起数吨钢铁，断电后钢料立刻落下，说明磁性可以被「开关」。扬声器里通电线圈随音频电流在磁铁间振动，推动纸盆发出声音，完成电能到声能的转换。', '【常见误解】有人以为「磁性强是因为电池多」，但如果同时改变匝数、铁芯和电流，就无法判断磁性的提升来自哪一项。也有人以为电磁铁断电后仍长期保持磁性，实际上软铁芯的剩余磁性很弱。', '【延伸思考】记录家里的门铃、电动牙刷和风扇：它们分别把电能转化成了什么形式的能量？哪一步用到了电流的磁效应？']
  @State quizBQuestion: string = '要验证「线圈匝数越多，电磁铁磁性越强」，下面哪种实验安排最合理？'
  @State quizBWrongA: string = '同时增加电池节数并更换更粗的铁芯，一次性看总效果。'
  @State quizBWrongB: string = '只做一次吸引回形针的测试，凭印象比较强弱。'
  @State quizCQuestion: string = '在家中验证电与磁的关系时，下列哪种做法既安全又能留下可复查的证据？'
  @State quizCWrongA: string = '拆开充电器观察内部线圈的结构。'
  @State quizCWrongB: string = '把多节电池短接在一起测试强磁场。'
  @StorageLink('dianjiyuan.studyCount') studyCount: number = 1
  @StorageLink('dianjiyuan.quizScore') quizScore: number = 0
  @StorageLink('dianjiyuan.earnedBadges') earnedBadges: number = 0
  @StorageLink('dianjiyuan.notebookCount') notebookCount: number = 0
  @StorageLink('dianjiyuan.missionCount') missionCount: number = 0
  @StorageLink('dianjiyuan.selectedPlan') selectedPlan: number = 0
  @StorageLink('dianjiyuan.observationDraft') observationDraft: string = ''
  @StorageLink('dianjiyuan.observationSaved') observationSaved: boolean = false
  @StorageLink('dianjiyuan.lastObservation') lastObservation: string = ''
  @StorageLink('dianjiyuan.completedLessonKeys') completedLessonKeys: string = ''
  @StorageLink('dianjiyuan.lessonNoteDraft') lessonNoteDraft: string = ''
  @StorageLink('dianjiyuan.lastLessonNote') lastLessonNote: string = ''
  @StorageLink('dianjiyuan.lastLessonNoteTitle') lastLessonNoteTitle: string = ''
  @StorageLink('dianjiyuan.weeklySummary') weeklySummary: string = ''
  @StorageLink('dianjiyuan.completedLabKeys') completedLabKeys: string = ''
  @StorageLink('dianjiyuan.reviewChallengeKeys') reviewChallengeKeys: string = ''
  @StorageLink('dianjiyuan.resourceTopic') resourceTopic: string = '能量'
  @StorageLink('dianjiyuan.lessonAssessmentKeys') lessonAssessmentKeys: string = ''
  @StorageLink('dianjiyuan.projectProgressKeys') projectProgressKeys: string = ''
  @StorageLink('dianjiyuan.projectDraft') projectDraft: string = ''
  @StorageLink('dianjiyuan.routeProgressKeys') routeProgressKeys: string = ''
  @StorageLink('dianjiyuan.routeDraft') routeDraft: string = ''
  @StorageLink('dianjiyuan.toolRecords') toolRecords: string = ''
  @State selectedVariable: string = '光照'
  @State selectedEvidence: string = '观察时间与现象描述'
  @State evidenceCheckCount: number = 0
  @State quizFeedback: string = '完成本课阅读后，选择一项最符合科学原理的结论。'
  @State labFeedback: string = '先阅读研究设计，再运行本课的离线示例数据，学习如何从证据得出结论。'
  @State showCertificate: boolean = false
  @State showPrivacy: boolean = false
  @State reviewFeedback: string = '选择一个跨学科挑战，把不同课程中的科学方法连起来。'
  @State assessmentFeedback: string = '每课有三类挑战：概念理解、研究设计和真实场景。回答后会写入本机学习档案。'
  @State projectId: number = 1
  @State projectStep: number = 0
  @State projectFeedback: string = '每个项目都从真实问题出发，依次完成证据、数据和成果三个环节。'
  @State routeId: number = 1
  @State routeStep: number = 0
  @State routeFeedback: string = '选择一条路线，把课程、真实任务和可保存的成果串成连续学习。'
  @State toolId: number = 1
  @State toolFeedback: string = '选择一个工具中的情境，获得可解释的离线学习结果并保存到档案。'
  @State energyPower: string = '40'
  @State energyHours: string = '8'
  @State energyPrice: string = '0.60'
  @State weatherTemp: string = '19'
  @State weatherWind: string = '4'
  @State weatherRain: boolean = false
  @State weatherAlert: boolean = false
  @State labelA100: string = '400'
  @State labelAGram: string = '30'
  @State labelB100: string = '530'
  @State labelBGram: string = '45'
  @State evidenceAuthor: boolean = false
  @State evidenceSource: boolean = false
  @State evidenceSample: boolean = false
  @State evidenceLimit: boolean = false
  @State calcResult: string = '填写真实数值后点击「计算并保存」，结果会即时生成并写入本机学习档案。计算全程离线，不上传任何输入。'
  @StorageLink('dianjiyuan.calcRecords') calcRecords: string = ''
  @StorageLink('dianjiyuan.calcCount') calcCount: number = 0
  @StorageLink('dianjiyuan.inquiryList') inquiryList: string = ''
  @StorageLink('dianjiyuan.inquiryData') inquiryData: string = ''
  @StorageLink('dianjiyuan.inquiryActive') inquiryActive: string = ''
  @StorageLink('dianjiyuan.planTopic') planTopic: number = 0
  @StorageLink('dianjiyuan.planChecked') planChecked: string = '0000000'
  @StorageLink('dianjiyuan.practiceIndex') practiceIndex: number = 0
  @StorageLink('dianjiyuan.practiceCorrect') practiceCorrect: number = 0
  @StorageLink('dianjiyuan.practiceAnswered') practiceAnswered: number = 0
  @StorageLink('dianjiyuan.practiceWrong') practiceWrong: string = ''
  @State inquiryName: string = ''
  @State inquiryProblem: string = ''
  @State inquiryVariable: string = ''
  @State inquiryUnit: string = ''
  @State inquiryCondition: string = ''
  @State inquiryValue: string = ''
  @State inquiryNote: string = ''
  @State inquiryFeedback: string = '先创建一个自己的研究问题，再连续录入多组观测数据；应用会自动计算统计量并生成证据结论。'
  @State inquiryReport: string = ''
  @State planFeedback: string = '选择一个主题后，可逐日打卡；进度与计划内容仅保存在本机。'
  @State practiceFeedback: string = '选择一项最符合科学原理的结论，应用会即时判分并记录错题。'
  @State practiceLocked: boolean = false
  @StorageLink('dianjiyuan.calcHistory') calcHistory: string = ''
  @StorageLink('dianjiyuan.reportText') reportText: string = ''
  @State lastMetric: number = 0
  @State historyFilter: number = 0
  @State reportFeedback: string = '点击下方按钮，把本机计算记录、观察与学习进度汇总成一份可复查的学习报告。'

  private flatten(s: string): string {
    let out: string = ''
    for (let i = 0; i < s.length; i++) {
      const c: string = s.charAt(i)
      out += c === '\n' ? '；' : c
    }
    return out
  }

  private toolShortName(id: number): string {
    if (id === 1) return '能源账本'
    if (id === 2) return '天气决策'
    if (id === 3) return '标签换算'
    return '证据核验'
  }

  private currentInputSummary(): string {
    if (this.toolId === 1) return '功率 ' + this.energyPower + ' W · 时长 ' + this.energyHours + ' h · 电价 ' + this.energyPrice + ' 元/度'
    if (this.toolId === 2) return '气温 ' + this.weatherTemp + ' ℃ · 风力 ' + this.weatherWind + ' 级 · ' + (this.weatherRain ? '有降雨' : '无降雨') + ' · ' + (this.weatherAlert ? '有预警' : '无预警')
    if (this.toolId === 3) return 'A ' + this.labelA100 + ' mg/100g × ' + this.labelAGram + ' g · B ' + this.labelB100 + ' mg/100g × ' + this.labelBGram + ' g'
    return '作者 ' + (this.evidenceAuthor ? '有' : '无') + ' · 来源 ' + (this.evidenceSource ? '有' : '无') + ' · 样本 ' + (this.evidenceSample ? '有' : '无') + ' · 边界 ' + (this.evidenceLimit ? '有' : '无')
  }

  private field(row: string, idx: number): string {
    const parts: string[] = row.split('§')
    return parts.length > idx ? parts[idx] : ''
  }

  private historyRows(): string[] {
    const all: string[] = this.calcHistory.split('\n')
    const out: string[] = []
    for (let i = 0; i < all.length; i++) {
      const row: string = all[i]
      if (row.length < 6) continue
      if (this.historyFilter !== 0 && row.indexOf(this.toolShortName(this.historyFilter) + '§') !== 0) continue
      if (out.length < 20) out.push(row)
    }
    return out
  }

  private trendRows(): string[] {
    const all: string[] = this.calcHistory.split('\n')
    const out: string[] = []
    const name: string = this.toolShortName(this.toolId)
    for (let i = 0; i < all.length; i++) {
      const row: string = all[i]
      if (row.indexOf(name + '§') !== 0) continue
      if (out.length < 7) out.push(row)
    }
    return out
  }

  private trendMax(): number {
    const rows: string[] = this.trendRows()
    let max: number = 0
    for (let i = 0; i < rows.length; i++) {
      const v: number = this.toNumber(this.field(rows[i], 4))
      if (v > max) max = v
    }
    return max
  }

  private barHeight(row: string): number {
    const max: number = this.trendMax()
    const v: number = this.toNumber(this.field(row, 4))
    if (max <= 0 || v <= 0) return 6
    let h: number = Math.round(v / max * 70)
    if (h < 6) h = 6
    if (h > 70) h = 70
    return h
  }

  private metricUnit(): string {
    if (this.toolId === 1) return '元/天'
    if (this.toolId === 2) return '℃'
    if (this.toolId === 3) return 'mg 合计'
    return '分'
  }

  private buildReport(): void {
    const rows: string[] = this.historyRows()
    let body: string = '电纪元 · 本机学习报告\n（完全离线生成，所有数据仅来自当前设备，不上传）\n\n'
    body += '一、学习进度\n'
    body += '· 学习活动：' + this.studyCount + ' 次；小测正确：' + this.quizScore + ' 题\n'
    body += '· 已完成课程：' + this.completedLessonTotal() + ' / 30；成果任务：' + this.missionCount + ' 项\n'
    body += '· 计算台账：' + this.calcCount + ' 条；观察记录：' + (this.observationSaved ? '已保存' : '暂无') + '\n\n'
    body += '二、近期计算台账（最多 20 条）\n'
    if (rows.length === 0) {
      body += '· 暂无记录。可先在「计算台」完成一次计算。\n'
    } else {
      for (let i = 0; i < rows.length; i++) {
        const r: string = rows[i]
        body += '· #' + this.field(r, 3) + ' ' + this.field(r, 0) + '｜输入：' + this.field(r, 1) + '｜结果：' + this.field(r, 2) + '\n'
      }
    }
    body += '\n三、观察与笔记\n'
    body += '· 最近观察：' + (this.lastObservation.length === 0 ? '暂无' : this.flatten(this.lastObservation).substring(0, 80)) + '\n'
    body += '· 最近笔记：' + (this.lastLessonNote.length === 0 ? '暂无' : this.flatten(this.lastLessonNote).substring(0, 80)) + '\n\n'
    body += '四、下一步建议\n'
    body += '· 在「计算台」用不同条件重复同一工具，回到「台账与报告」对比趋势；\n'
    body += '· 把一条结论写进「探索」的观察记录，再到「路线」完成三步成果；\n'
    body += '· 报告随记录自动更新，结束进程后重新打开仍可查看。\n'
    this.reportText = body
    this.weeklySummary = body
    this.reportFeedback = '报告已生成并保存到本机档案；可在「档案」查看学习周报。'
  }

  private latestRecordLine(): string {
    const rows: string[] = this.historyRows()
    if (rows.length === 0) return '还没有计算记录。先去「计算台」输入一组自己的数值，结果会留在这里，可随时回看和对比。'
    const r: string = rows[0]
    return '最近一次：#' + this.field(r, 3) + ' ' + this.field(r, 0) + '｜' + this.field(r, 1)
  }

  private clearHistory(): void {
    this.calcHistory = ''
    this.calcCount = 0
    this.reportText = ''
    this.reportFeedback = '台账已清空。此操作只影响本机记录，删除应用同样可清除。'
  }

  // 用「n !== n」判断 NaN，避免依赖任何平台 API；输入无效时返回 -1。
  private toNumber(v: string): number {
    const n: number = Number(v)
    if (n !== n) return -1
    return n
  }

  private recordCalc(name: string): void {
    const key: string = name + '｜' + this.calcResult.substring(0, 14)
    if (this.calcRecords.indexOf('\n' + key + '\n') < 0) {
      this.calcRecords = this.calcRecords.length === 0 ? '\n' + key + '\n' : this.calcRecords + key + '\n'
    }
    this.calcCount += 1
    this.studyCount += 1
    this.missionCount += 1
    this.notebookCount += 1
    const seq: string = '' + this.calcCount
    const line: string = name + '§' + this.currentInputSummary() + '§' + this.flatten(this.calcResult).substring(0, 90) + '§' + seq + '§' + this.lastMetric.toFixed(2)
    this.calcHistory = line + '\n' + this.calcHistory
    if (this.calcHistory.length > 30000) this.calcHistory = this.calcHistory.substring(0, 30000)
  }

  private computeEnergy(): void {
    const p: number = this.toNumber(this.energyPower)
    const h: number = this.toNumber(this.energyHours)
    const price: number = this.toNumber(this.energyPrice)
    if (p <= 0 || h <= 0 || price < 0 || p > 10000 || h > 24 || price > 20) {
      this.calcResult = '请输入合理数值：功率 1—10000 W、每天使用 0—24 小时、电价 0—20 元/度。'
      return
    }
    const kwh: number = p * h / 1000
    const dayCost: number = kwh * price
    this.lastMetric = dayCost
    this.calcResult = '计算结果：' + p + ' W × ' + h + ' 小时/天 ÷ 1000 = ' + kwh.toFixed(2) + ' 度/天；按 ' + price.toFixed(2) + ' 元/度约 ' + dayCost.toFixed(2) + ' 元/天，连续 30 天约 ' + (kwh * 30).toFixed(1) + ' 度、' + (dayCost * 30).toFixed(2) + ' 元。\n探究建议：把「缩短使用时长」与「换用低功率设备」分别代入，比较哪一种更可行，并记录你假设的条件。\n适用边界：按额定功率估算，不含待机功耗、负载波动与分时电价，不替代电表读数和电费账单。'
    this.recordCalc('能源账本')
  }

  private computeWeather(): void {
    const t: number = this.toNumber(this.weatherTemp)
    const w: number = this.toNumber(this.weatherWind)
    if (t < -30 || t > 50 || w < 0 || w > 12) {
      this.calcResult = '请输入合理数值：气温 -30—50 ℃、风力 0—12 级。'
      return
    }
    this.lastMetric = t
    let advice: string = '基础准备：记录日期、地点与观察时段，出发前再核对一次当地最新预报。'
    if (this.weatherRain) advice += '\n降水：准备雨具与防滑鞋，避开积水、树下和高坠物区域。'
    if (w >= 5) advice += '\n风力 ' + w + ' 级：减少在广告牌、临时搭建物旁停留，注意行走与骑行稳定。'
    if (t >= 30) advice += '\n高温 ' + t + ' ℃：安排补水与遮阳，尽量避开正午长时间户外活动。'
    if (t <= 5) advice += '\n低温 ' + t + ' ℃：注意保暖与路面湿滑，缩短静止等待时间。'
    if (this.weatherAlert) advice += '\n已有官方预警：暂停非必要外出，以预警、学校通知和监护人的安排为准。'
    this.calcResult = '根据你输入的条件生成的出行准备清单：\n' + advice + '\n适用边界：这是课堂练习用的规则示例，不替代气象预警、学校通知或专业安全指引。'
    this.recordCalc('天气决策')
  }

  private computeLabel(): void {
    const a100: number = this.toNumber(this.labelA100)
    const ag: number = this.toNumber(this.labelAGram)
    const b100: number = this.toNumber(this.labelB100)
    const bg: number = this.toNumber(this.labelBGram)
    if (a100 < 0 || ag <= 0 || b100 < 0 || bg <= 0 || a100 > 10000 || b100 > 10000 || ag > 1000 || bg > 1000) {
      this.calcResult = '请输入合理数值：每 100 g 含量 0—10000 mg、实际食用量 1—1000 g。'
      return
    }
    const a: number = a100 * ag / 100
    const b: number = b100 * bg / 100
    this.lastMetric = a + b
    const compare: string = a < b ? '按你填写的实际食用量，食品 A 摄入更低。' : (a > b ? '按你填写的实际食用量，食品 B 摄入更低。' : '按你填写的实际食用量，两者相同。')
    this.calcResult = '换算结果：食品 A ' + a100 + ' mg/100g × ' + ag + ' g = ' + a.toFixed(0) + ' mg；食品 B ' + b100 + ' mg/100g × ' + bg + ' g = ' + b.toFixed(0) + ' mg。\n' + compare + '注意：只比较「每 100 g」的数值会忽略份量差异，先统一到实际食用量才有意义。\n适用边界：这是数学换算练习，不构成营养或医疗建议；特殊饮食需求请咨询专业人员。'
    this.recordCalc('标签换算')
  }

  private computeEvidence(): void {
    let score: number = 0
    if (this.evidenceAuthor) score += 1
    if (this.evidenceSource) score += 1
    if (this.evidenceSample) score += 1
    if (this.evidenceLimit) score += 1
    this.lastMetric = score
    const level: string = score >= 4 ? '较高（可进入下一步查证）' : (score >= 2 ? '中等（仍需补全缺失要素）' : '偏低（暂不宜作为结论依据）')
    let missing: string = ''
    if (!this.evidenceAuthor) missing += '作者或发布主体、'
    if (!this.evidenceSource) missing += '原始来源、'
    if (!this.evidenceSample) missing += '样本与数据、'
    if (!this.evidenceLimit) missing += '适用边界、'
    this.calcResult = '核验评分：' + score + ' / 4，可靠度' + level + '。\n' + (missing.length === 0 ? '四项要素齐全，接下来可核对结论是否与数据一致。' : '待补充：' + missing.substring(0, missing.length - 1) + '。') + '\n适用边界：评分只用于练习「从主张回到来源」的方法，不代表对机构、作者或结论的最终评价。'
    this.recordCalc('证据核验')
  }

  @Builder
  navTab(label: string, target: number, tabId: number) {
    Column() {
      Text(label).fontSize(15).fontWeight(FontWeight.Medium)
        .fontColor(this.section === tabId ? '#FFFFFF' : '#35527E')
        .textAlign(TextAlign.Center).width('100%')
    }
    .layoutWeight(1)
    .padding({ left: 4, right: 4, top: 11, bottom: 11 })
    .backgroundColor(this.section === tabId ? '#3167D8' : '#FFFFFF')
    .borderRadius(14)
    .onClick(() => {
      if (tabId === 6) {
        this.openRoute(1)
      } else if (tabId === 7) {
        this.openTool(1)
      } else {
        this.navigateTo(target)
      }
    })
  }

  @Builder
  toolTab(label: string, id: number) {
    Column() {
      Text(label).fontSize(15).fontWeight(FontWeight.Medium)
        .fontColor(this.toolId === id ? '#FFFFFF' : '#1E3F75')
        .textAlign(TextAlign.Center).width('100%')
    }
    .layoutWeight(1)
    .padding({ left: 4, right: 4, top: 11, bottom: 11 })
    .backgroundColor(this.toolId === id ? '#3167D8' : '#EAF1FF')
    .borderRadius(14)
    .onClick(() => {
      this.toolId = id
      this.calcResult = '填写真实数值后点击「计算并保存」，结果会即时生成并写入本机学习档案。计算全程离线，不上传任何输入。'
    })
  }

  private openProject(id: number): void {
    this.projectId = id
    this.projectStep = 0
    this.projectFeedback = '项目已打开。先阅读问题与证据要求，再进入数据工作台。'
    this.section = 5
    this.pageScroller.scrollTo({ xOffset: 0, yOffset: 0 })
  }

  private projectKey(step: number): string {
    return '项目' + this.projectId + '｜步骤' + step
  }

  private isProjectStepComplete(step: number): boolean {
    return this.projectProgressKeys.indexOf('\n' + this.projectKey(step) + '\n') >= 0
  }

  private completeProjectStep(step: number): void {
    if (!this.isProjectStepComplete(step)) {
      const key: string = this.projectKey(step)
      this.projectProgressKeys = this.projectProgressKeys.length === 0 ? '\n' + key + '\n' : this.projectProgressKeys + key + '\n'
      this.studyCount += 1
      if (step === 2) {
        this.missionCount += 1
        this.notebookCount += 1
        this.earnedBadges += 1
      }
    }
    this.projectFeedback = step === 2 ? '项目成果已写入本机学习档案。你可以回到课程库开启下一个真实场景项目。' : '这一环节已完成。继续完成下一个环节，让结论有完整的证据链。'
  }

  private projectTitle(): string {
    if (this.projectId === 1) return '校园能源侦探'
    if (this.projectId === 2) return '一周天气数据站'
    if (this.projectId === 3) return '植物生长观察所'
    if (this.projectId === 4) return '材料耐久设计室'
    if (this.projectId === 5) return '运动与摩擦挑战'
    if (this.projectId === 6) return '食品标签数据工坊'
    if (this.projectId === 7) return '安全路线规划员'
    return '科学信息核验台'
  }

  private projectTagline(): string {
    if (this.projectId === 1) return '从教室里的灯、风扇和充电设备出发，建立能量转换与节能建议。'
    if (this.projectId === 2) return '用连续七天的记录区分气温、风力、湿度与体感之间的关系。'
    if (this.projectId === 3) return '将植物叶片、光照与水分观察整理成可比较的成长日志。'
    if (this.projectId === 4) return '比较金属、纸、布和塑料在不同使用环境中的特性与维护方式。'
    if (this.projectId === 5) return '通过安全的模型活动理解接触面、推力和距离如何共同影响运动。'
    if (this.projectId === 6) return '把营养标签转化为同一份量下的可读数据，练习理性选择。'
    if (this.projectId === 7) return '阅读校园或家庭公开疏散图，识别风险点并设计更清晰的安全路线。'
    return '把一条科普信息拆成来源、证据、限制与可复查的问题。'
  }

  private projectQuestion(): string {
    if (this.projectId === 1) return '问题：一天中哪些用电场景可以在不影响学习的前提下降低浪费？'
    if (this.projectId === 2) return '问题：同样的气温，为什么有些时段感觉更闷热或更凉？'
    if (this.projectId === 3) return '问题：同一种植物的叶片状态会随光照、时间和水分条件怎样变化？'
    if (this.projectId === 4) return '问题：怎样为常见物品选择更合适的材料和维护方案？'
    if (this.projectId === 5) return '问题：接触表面改变后，模型小车的滑行距离会出现什么差异？'
    if (this.projectId === 6) return '问题：如何避免把不同规格的食品标签数据直接比较？'
    if (this.projectId === 7) return '问题：一条安全路线应如何避开高坠物、拥挤点和不确定区域？'
    return '问题：看到一条“效果显著”的科普信息时，怎样判断它是否值得相信？'
  }

  private projectEvidence(): string {
    if (this.projectId === 1) return '证据清单：设备用途、使用时段、是否有人使用、额定提示与可执行的节能行为。'
    if (this.projectId === 2) return '证据清单：日期、气温、风力、湿度、降水、衣物选择和体感描述。'
    if (this.projectId === 3) return '证据清单：日期、光照方向、土壤状态、叶片颜色、叶片舒展程度和照片或速写。'
    if (this.projectId === 4) return '证据清单：材料类别、使用环境、表面状态、承受的力与安全的维护方式。'
    if (this.projectId === 5) return '证据清单：相同小车、相同起点、相同推力、表面材料与三次滑行距离。'
    if (this.projectId === 6) return '证据清单：食品名称、每份重量、能量、蛋白质、脂肪、钠与标签来源。'
    if (this.projectId === 7) return '证据清单：出口、集合点、玻璃或高书架位置、照明与官方指引。'
    return '证据清单：作者或机构、原始来源、样本或数据、结论范围与仍未说明的限制。'
  }

  private projectDataset(): string {
    if (this.projectId === 1) return '示例数据：08:00 教室照明 4 盏、使用 35 分钟；10:00 空调无人使用仍运行 18 分钟；16:00 投影关闭后待机 2 小时。'
    if (this.projectId === 2) return '示例数据：周一至周日气温 18、20、23、24、21、19、18℃；风力 1、2、1、4、3、2、1 级。'
    if (this.projectId === 3) return '示例数据：同类叶片 09:00 舒展评分 4/5，13:00 5/5，17:00 3/5；土壤表层由湿润转为偏干。'
    if (this.projectId === 4) return '示例数据：潮湿环境 7 天后，裸露铁件外观变化评分 6；涂层铁件 1；塑料外壳 0。'
    if (this.projectId === 5) return '示例数据：纸板 82 cm、布料 46 cm、光滑塑料板 108 cm；每组均为三次平均值。'
    if (this.projectId === 6) return '示例数据：甲每份 30 g 含钠 120 mg；乙每份 45 g 含钠 240 mg；丙每份 60 g 含钠 270 mg。'
    if (this.projectId === 7) return '示例数据：路线甲经过 4 处高坠物区域、出口较远；路线乙经过 1 处风险点、可到达集合点。'
    return '示例数据：材料 A 标注论文与样本数；材料 B 只写“专家都说”；材料 C 写明数据来源和适用限制。'
  }

  private projectInsight(): string {
    if (this.projectId === 1) return '结论练习：先区分“必要使用”和“无人使用”，再提出可执行的关闭、定时或自然光利用建议。'
    if (this.projectId === 2) return '结论练习：气温不是唯一因素；用连续数据说明风力、湿度和衣物如何影响体感。'
    if (this.projectId === 3) return '结论练习：不要把单次叶片变化当作因果结论，先比较连续记录并标注不确定条件。'
    if (this.projectId === 4) return '结论练习：材料选择要同时考虑环境、耐久、安全、回收与实际用途。'
    if (this.projectId === 5) return '结论练习：在本示例中，较光滑表面对应更长距离；仍要说明推力和起点已保持一致。'
    if (this.projectId === 6) return '结论练习：统一到相同份量后再比较，数字本身不能替代均衡饮食和个体建议。'
    if (this.projectId === 7) return '结论练习：路线设计优先降低风险、保持通行并遵从现场和官方指引。'
    return '结论练习：可信表达会说明来源、样本与限制；夸大表达需要进一步核验。'
  }

  private projectDeliverable(): string {
    if (this.projectId === 1) return '成果：一张“教室节能行动卡”，写明场景、证据、建议与谁可以执行。'
    if (this.projectId === 2) return '成果：一张“七日天气—体感图”，标明数据、趋势与一条出行建议。'
    if (this.projectId === 3) return '成果：一份“植物观察日志”，包含至少三次日期记录和一个待验证问题。'
    if (this.projectId === 4) return '成果：一份“材料选型卡”，说明材料、环境、维护和回收方案。'
    if (this.projectId === 5) return '成果：一张“摩擦证据图”，写明变量、三次记录和谨慎结论。'
    if (this.projectId === 6) return '成果：一份“食品标签比较表”，统一到相同份量并说明一项观察。'
    if (this.projectId === 7) return '成果：一张“安全路线检查表”，标记风险点、出口、集合点和报告对象。'
    return '成果：一张“科普信息核验卡”，写明来源、证据、限制与不转发的理由。'
  }

  private projectQuiz(): string {
    if (this.projectId === 1) return '看到投影设备无人使用却仍待机，最适合先记录的证据是？'
    if (this.projectId === 2) return '要比较体感变化，哪组记录最完整？'
    if (this.projectId === 3) return '植物观察中，哪种做法能让记录更可比较？'
    if (this.projectId === 4) return '比较材料耐久性时，哪项做法更可靠？'
    if (this.projectId === 5) return '研究表面与滑行距离时，应如何安排实验？'
    if (this.projectId === 6) return '比较甲乙两种食品的钠含量前，应先做什么？'
    if (this.projectId === 7) return '设计安全路线时，最优先的信息是？'
    return '判断一条科普信息可信度时，最先核对什么？'
  }

  private projectCorrect(): string {
    if (this.projectId === 1) return '设备用途、无人使用的持续时间和关闭后是否影响教学。'
    if (this.projectId === 2) return '日期、气温、风力、湿度、衣物和体感描述。'
    if (this.projectId === 3) return '同一地点连续记录时间、光照和叶片状态。'
    if (this.projectId === 4) return '保持材料样本和观察周期一致，只比较环境或保护方式。'
    if (this.projectId === 5) return '保持小车、起点与推力一致，只改变接触表面。'
    if (this.projectId === 6) return '把数据换算到相同份量，再比较。'
    if (this.projectId === 7) return '风险点、出口、集合点和官方指引。'
    return '原始来源、作者或机构、数据样本和结论限制。'
  }

  private openLesson(title: string, category: string, goal: string, concept: string, task: string,
    reading: string, challenge: string, question: string, correct: string, wrongA: string, wrongB: string): void {
    this.lessonTitle = title
    this.lessonCategory = category
    this.lessonGoal = goal
    this.lessonConcept = concept
    this.observationTask = task
    this.lessonReading = reading
    this.challengePrompt = challenge
    this.quizQuestion = question
    this.quizCorrect = correct
    this.quizWrongA = wrongA
    this.quizWrongB = wrongB
    const deep: LessonDeep | undefined = findLessonDeep(title)
    if (deep !== undefined) {
      this.lessonBodyParagraphs = deep.body.split('\n')
      this.quizBQuestion = deep.quizBQuestion
      this.quizBWrongA = deep.quizBWrongA
      this.quizBWrongB = deep.quizBWrongB
      this.quizCQuestion = deep.quizCQuestion
      this.quizCWrongA = deep.quizCWrongA
      this.quizCWrongB = deep.quizCWrongB
    } else {
      this.lessonBodyParagraphs = [reading]
      this.quizBQuestion = '为了让本课的探究结果可比较，下面哪一项控制条件更合适？'
      this.quizBWrongA = '同时改变材料、时间和观察地点，让结果“更多样”。'
      this.quizBWrongB = '只做一次观察，凭印象比较结果。'
      this.quizCQuestion = '下列哪项行动最符合本课的生活观察与安全边界？'
      this.quizCWrongA = '为了快速得到结论，跳过记录并自行尝试存在风险的操作。'
      this.quizCWrongB = '只凭一次观察就下结论，不保留任何记录。'
    }
    this.evidenceCheckCount = 0
    this.quizFeedback = '完成本课阅读后，选择一项最符合科学原理的结论。'
    this.assessmentFeedback = '每课有三类挑战：概念理解、研究设计和真实场景。回答后会写入本机学习档案。'
    this.labFeedback = this.isCurrentCourseLabComplete() ? '本课示例数据已完成并保存在本机学习档案中。你可以继续比较数据、修改笔记或学习下一课。' : '先阅读研究设计，再运行本课的离线示例数据，学习如何从证据得出结论。'
    this.section = 1
    this.pageScroller.scrollTo({ xOffset: 0, yOffset: 0 })
  }

  private navigateTo(section: number): void {
    this.section = section
    this.pageScroller.scrollTo({ xOffset: 0, yOffset: 0 })
  }

  private openRoute(id: number): void {
    this.routeId = id
    this.routeStep = 0
    this.routeFeedback = '路线已打开：先明确问题，再比较证据，最后形成自己的行动成果。'
    this.section = 6
    this.pageScroller.scrollTo({ xOffset: 0, yOffset: 0 })
  }

  private routeKey(step: number): string {
    return '路线' + this.routeId + '｜环节' + step
  }

  private isRouteStepComplete(step: number): boolean {
    return this.routeProgressKeys.indexOf('\n' + this.routeKey(step) + '\n') >= 0
  }

  private completeRouteStep(step: number): void {
    if (!this.isRouteStepComplete(step)) {
      const key: string = this.routeKey(step)
      this.routeProgressKeys = this.routeProgressKeys.length === 0 ? '\n' + key + '\n' : this.routeProgressKeys + key + '\n'
      this.studyCount += 1
      if (step === 2) {
        this.missionCount += 1
        this.notebookCount += 1
        this.earnedBadges += 1
      }
    }
    this.routeFeedback = step === 2 ? '路线成果已保存到本机学习档案。你可以从档案回顾，也可以开启另一条生活场景路线。' : '这个环节已经完成。下一步请把观察转成可比较的数据或可执行的行动。'
  }

  private routeTitle(): string {
    if (this.routeId === 1) return '校园能源决策路线'
    if (this.routeId === 2) return '天气与安全出行路线'
    if (this.routeId === 3) return '植物生态观察路线'
    if (this.routeId === 4) return '材料设计与维护路线'
    if (this.routeId === 5) return '运动工程挑战路线'
    if (this.routeId === 6) return '食品标签与健康素养路线'
    if (this.routeId === 7) return '家庭与校园防灾路线'
    if (this.routeId === 8) return '科学信息核验路线'
    if (this.routeId === 9) return '夜间光环境改善路线'
    if (this.routeId === 10) return '水资源与节水方案路线'
    if (this.routeId === 11) return '声音环境记录路线'
    return '数据表达与科学传播路线'
  }

  private routeGoal(): string {
    if (this.routeId === 1) return '用能量链、使用时段和必要性判断，形成一份不影响学习的节能建议。'
    if (this.routeId === 2) return '把温度、风、降水和预警信息转化为安全、可复查的出行准备。'
    if (this.routeId === 3) return '连续比较植物的光照、水分和叶片状态，避免用一次观察下结论。'
    if (this.routeId === 4) return '比较材料、环境、保护方式和回收条件，完成有依据的选材建议。'
    if (this.routeId === 5) return '用控制变量方法解释摩擦、推力和距离之间的关系，并提出安全改进。'
    if (this.routeId === 6) return '统一食品份量后解读标签，用数据替代简单的“好”或“不好”判断。'
    if (this.routeId === 7) return '识别风险点、疏散出口和集合点，形成遵从官方指引的安全检查表。'
    if (this.routeId === 8) return '追溯来源、样本、证据和限制，决定一条科普信息是否应被转发。'
    if (this.routeId === 9) return '记录光源方向、眩光和使用时段，为安全、节能的夜间照明提出方案。'
    if (this.routeId === 10) return '比较家庭或校园的用水场景，区分必要用水、可减少浪费与安全卫生边界。'
    if (this.routeId === 11) return '用声音的高低、强弱、持续时间和环境描述，寻找改善学习环境的办法。'
    return '选择合适图表、标注单位和数据来源，把一个科学问题讲清楚而不夸大结论。'
  }

  private routeEvidence(): string {
    if (this.routeId === 1) return '证据：设备用途、使用时间、是否有人使用、关闭后的影响和安全提示。'
    if (this.routeId === 2) return '证据：日期、气温、风力、降水、官方预警、衣物或路线选择。'
    if (this.routeId === 3) return '证据：日期、同一地点、光照方向、土壤状态、叶片颜色和舒展程度。'
    if (this.routeId === 4) return '证据：材料类别、受力或潮湿环境、表面状态、维护频率和回收方式。'
    if (this.routeId === 5) return '证据：相同物体、相同起点、相同推力、不同接触面和三次记录。'
    if (this.routeId === 6) return '证据：每份重量、能量、蛋白质、脂肪、钠、配料和标签来源。'
    if (this.routeId === 7) return '证据：出口、集合点、易坠物、照明、拥挤点和学校或社区官方指引。'
    if (this.routeId === 8) return '证据：作者或机构、原始链接、样本或数据、结论范围和未说明限制。'
    if (this.routeId === 9) return '证据：光源位置、照射方向、亮灯时段、眩光感受和避免影响他人的做法。'
    if (this.routeId === 10) return '证据：用水场景、时段、用途、是否重复利用、卫生要求和可执行的改进。'
    if (this.routeId === 11) return '证据：声音来源、时间、强弱、持续时间、环境和对学习或休息的影响。'
    return '证据：问题、数据单位、时间范围、图表类型、来源和结论适用范围。'
  }

  private routeDataset(): string {
    if (this.routeId === 1) return '离线样例：午休 18 分钟空教室仍有照明；投影使用后待机 120 分钟；窗边自然光充足。'
    if (this.routeId === 2) return '离线样例：07:30，19℃，小雨，风力 4 级；15:00，27℃，无雨，紫外线较强。'
    if (this.routeId === 3) return '离线样例：同株叶片 09:00 舒展 4/5，13:00 5/5，17:00 3/5；土壤由湿润变偏干。'
    if (this.routeId === 4) return '离线样例：裸露铁件潮湿 7 天外观变化 6/10，涂层铁件 1/10，塑料外壳 0/10。'
    if (this.routeId === 5) return '离线样例：同一小车纸板 82 cm、布料 46 cm、光滑板 108 cm，均为三次平均。'
    if (this.routeId === 6) return '离线样例：甲 30 g 含钠 120 mg，乙 45 g 含钠 240 mg；先统一到相同份量。'
    if (this.routeId === 7) return '离线样例：路线甲经过 4 处高坠物区域；路线乙经过 1 处风险点并可到集合点。'
    if (this.routeId === 8) return '离线样例：材料 A 有作者、样本和引用；材料 B 只写“大家都说”；材料 C 写明限制。'
    if (this.routeId === 9) return '离线样例：走廊灯向下照射、22:00 自动关闭；庭院灯直射窗户、整夜常亮。'
    if (this.routeId === 10) return '离线样例：洗手 20 秒、刷牙持续开水 120 秒、清洗蔬菜后用于浇花（须符合卫生条件）。'
    if (this.routeId === 11) return '离线样例：自习区 35 分贝持续背景声；走廊高声交谈每次约 2 分钟，影响集中。'
    return '离线样例：一周温度 18、20、23、24、21、19、18℃；要呈现随时间变化，应保留单位和日期。'
  }

  private routeDeliverable(): string {
    if (this.routeId === 1) return '成果：节能行动卡，写明场景、证据、建议、执行者与不影响安全的边界。'
    if (this.routeId === 2) return '成果：出行决策卡，写明天气证据、准备物品、路线或时间调整与安全提醒。'
    if (this.routeId === 3) return '成果：三次植物观察日志，写明变量、记录、趋势和仍待验证的问题。'
    if (this.routeId === 4) return '成果：材料选型卡，写明使用环境、维护方式、回收去向和取舍理由。'
    if (this.routeId === 5) return '成果：运动证据图，写明变量、三次数据、谨慎结论和安全注意事项。'
    if (this.routeId === 6) return '成果：标签比较表，按同一份量呈现数据并说明不替代个体健康建议。'
    if (this.routeId === 7) return '成果：安全路线检查表，写明风险、出口、集合点、报告对象与官方指引来源。'
    if (this.routeId === 8) return '成果：信息核验卡，写明来源、证据、限制、判断与下一步查证问题。'
    if (this.routeId === 9) return '成果：友好照明建议卡，写明方向、时段、眩光处理和节能效果预期。'
    if (this.routeId === 10) return '成果：一周节水方案，写明场景、可减少动作、卫生边界和实际记录方法。'
    if (this.routeId === 11) return '成果：声音环境记录卡，写明来源、时间、影响、可协商改善方案。'
    return '成果：带标题、单位、来源和限制说明的一张图表，以及面向同伴的简短科学说明。'
  }

  private openTool(id: number): void {
    this.toolId = id
    this.toolFeedback = '工具已打开。请选择一个情境，系统会给出基于已知条件的学习解释，并将成果保存在本机。'
    this.section = 7
    this.pageScroller.scrollTo({ xOffset: 0, yOffset: 0 })
  }

  private toolTitle(): string {
    if (this.toolId === 1) return '能源账本：识别可减少的待机浪费'
    if (this.toolId === 2) return '天气决策卡：把数据转成安全准备'
    if (this.toolId === 3) return '营养标签换算练习：先统一份量'
    return '证据可靠度核验器：从主张回到来源'
  }

  private toolPrompt(): string {
    if (this.toolId === 1) return '选择一个典型使用情境。结果是学习用的相对能耗提示，不替代电器功率测量。'
    if (this.toolId === 2) return '选择天气情境。结果只用于学习准备，不替代当地预警、学校通知或监护建议。'
    if (this.toolId === 3) return '选择一组标签数据。结果演示统一份量的比较方法，不提供医疗或饮食诊断。'
    return '选择一条信息表现。结果帮助练习核验，不等于对机构、作者或结论作最终评价。'
  }

  private saveToolRecord(choice: number): void {
    const key: string = '工具' + this.toolId + '｜情境' + choice
    if (this.toolRecords.indexOf('\n' + key + '\n') < 0) {
      this.toolRecords = this.toolRecords.length === 0 ? '\n' + key + '\n' : this.toolRecords + key + '\n'
      this.studyCount += 1
      this.notebookCount += 1
      this.missionCount += 1
    }
    if (this.toolId === 1) this.toolFeedback = choice === 1 ? '结果：无人教室照明属于优先核对场景。先确认是否有人使用，再由负责人员执行关闭或定时；已保存。' : choice === 2 ? '结果：投影待机时间较长时，应记录用途与时长，并优先使用设备已有节能设置；已保存。' : '结果：自然光充足时可评估减少辅助照明，但不应降低看清黑板和安全通行的照度；已保存。'
    if (this.toolId === 2) this.toolFeedback = choice === 1 ? '结果：小雨和较强风力时，优先防滑、防水和避开高坠物区域；以官方预警为准；已保存。' : choice === 2 ? '结果：高温与强紫外线时，优先补水、遮阳、调整时段并遵从学校安排；已保存。' : '结果：雷雨预警时，不在空旷处、树下或水边停留，应按官方提示避险；已保存。'
    if (this.toolId === 3) this.toolFeedback = choice === 1 ? '结果：甲每 30 g 为 120 mg 钠；乙每 30 g 约为 160 mg。先统一份量，才可比较；已保存。' : choice === 2 ? '结果：每份不同不能直接比较。应先换算到相同克数，并结合总摄入与个人情况；已保存。' : '结果：标签能帮助理解份量，但不能单独决定食物好坏或替代专业健康建议；已保存。'
    if (this.toolId === 4) this.toolFeedback = choice === 1 ? '结果：有作者、原始来源、样本和限制说明的信息更便于复查；仍要看是否适用于当前问题；已保存。' : choice === 2 ? '结果：只有“大家都说”而无来源的主张，不能作为可靠证据，应继续追溯原始材料；已保存。' : '结果：夸大“适用于所有人”的结论常缺少边界，先核对样本、条件和潜在限制；已保存。'
  }

  private answerQuiz(correct: boolean): void {
    if (correct) {
      this.quizScore += 1
      if (this.quizScore === 1 || this.quizScore === 3 || this.quizScore === 6) {
        this.earnedBadges += 1
      }
      this.studyCount += 1
      this.quizFeedback = '回答正确！已记录到学习档案。试着把结论用自己的话解释给家人或同学听。'
    } else {
      this.quizFeedback = '再看一看本课核心概念：科学结论需要基于观察和可验证的证据。'
    }
  }

  private generateCertificate(): void {
    if (this.quizScore < 3) {
      this.quizFeedback = '完成 3 次知识小测后即可生成学习证书。当前还差 ' + (3 - this.quizScore) + ' 次。'
      return
    }
    this.showCertificate = true
  }

  private completeMission(name: string): void {
    this.missionCount += 1
    this.notebookCount += 1
    this.studyCount += 1
    this.quizFeedback = '已完成“' + name + '”并写入科学笔记。下一次观察时，尝试补充一个可测量的数据。'
  }

  private saveObservation(): void {
    if (this.observationDraft.trim().length < 8) {
      this.quizFeedback = '请至少写下 8 个字的观察记录，例如“下午三点，向阳叶片比背阴叶片更舒展”。'
      return
    }
    const isFirstSavedObservation: boolean = !this.observationSaved
    this.observationSaved = true
    this.lastObservation = this.observationDraft
    if (isFirstSavedObservation) {
      this.notebookCount += 1
      this.missionCount += 1
      this.studyCount += 1
    }
    this.quizFeedback = '观察记录已保存到设备本地学习档案。下次可以补充时间、条件和可比较的证据。'
  }

  private chooseVariable(variable: string, evidence: string): void {
    this.selectedVariable = variable
    this.selectedEvidence = evidence
  }

  private completedLessonTotal(): number {
    if (this.completedLessonKeys.length === 0) {
      return 0
    }
    return this.completedLessonKeys.split('\n').length - 2
  }

  private isCurrentLessonComplete(): boolean {
    return this.completedLessonKeys.indexOf('\n' + this.lessonTitle + '\n') >= 0
  }

  private completeCurrentLesson(): void {
    if (this.isCurrentLessonComplete()) {
      this.quizFeedback = '本课已完成并保存在本机学习路径中。可以继续修改随堂笔记或学习下一节课程。'
      return
    }
    this.completedLessonKeys = this.completedLessonKeys.length === 0 ? '\n' + this.lessonTitle + '\n' : this.completedLessonKeys + this.lessonTitle + '\n'
    this.studyCount += 1
    this.missionCount += 1
    const total: number = this.completedLessonTotal()
    if (total === 6 || total === 12 || total === 18 || total === 24 || total === 30) {
      this.earnedBadges += 1
    }
    this.quizFeedback = '已完成本课并加入学习路径。当前已完成 ' + total + '/30 节课程。'
  }

  private isReviewComplete(key: string): boolean {
    return this.reviewChallengeKeys.indexOf('\n' + key + '\n') >= 0
  }

  private completeReview(key: string, message: string): void {
    if (!this.isReviewComplete(key)) {
      this.reviewChallengeKeys = this.reviewChallengeKeys.length === 0 ? '\n' + key + '\n' : this.reviewChallengeKeys + key + '\n'
      this.studyCount += 1
      this.notebookCount += 1
    }
    this.reviewFeedback = message + ' 已写入本机学习档案。'
  }

  private assessmentKey(stage: string): string {
    return this.lessonTitle + '｜' + stage
  }

  private isAssessmentComplete(stage: string): boolean {
    return this.lessonAssessmentKeys.indexOf('\n' + this.assessmentKey(stage) + '\n') >= 0
  }

  private answerAssessment(stage: string, correct: boolean, success: string): void {
    if (!correct) {
      this.assessmentFeedback = '再想一想：请回到本课的核心概念、控制条件或生活任务，找出能被记录和复查的依据。'
      return
    }
    if (!this.isAssessmentComplete(stage)) {
      const key: string = this.assessmentKey(stage)
      this.lessonAssessmentKeys = this.lessonAssessmentKeys.length === 0 ? '\n' + key + '\n' : this.lessonAssessmentKeys + key + '\n'
      this.quizScore += 1
      this.studyCount += 1
      if (this.quizScore === 10 || this.quizScore === 20 || this.quizScore === 40 || this.quizScore === 60) {
        this.earnedBadges += 1
      }
    }
    this.assessmentFeedback = success + ' 已完成“' + stage + '”挑战并保存到本机。'
  }

  private saveLessonNote(): void {
    if (this.lessonNoteDraft.trim().length < 12) {
      this.quizFeedback = '请至少写下 12 个字，说明你观察到的证据、仍有疑问的地方或准备怎样验证。'
      return
    }
    const isNewCourseNote: boolean = this.lastLessonNoteTitle !== this.lessonTitle
    this.lastLessonNote = this.lessonNoteDraft
    this.lastLessonNoteTitle = this.lessonTitle
    if (isNewCourseNote) {
      this.notebookCount += 1
    }
    this.quizFeedback = '随堂笔记已保存到本机。下次进入本课时可继续补充和修订。'
  }

  private checkEvidence(): void {
    if (this.evidenceCheckCount < 3) {
      this.evidenceCheckCount += 1
    }
    if (this.evidenceCheckCount === 3) {
      this.quizFeedback = '证据检查已完成：你已确认变量、记录和可重复性。把这个习惯带到下一次观察中。'
    }
  }

  private makeWeeklySummary(): void {
    const courseCount: number = this.completedLessonTotal()
    const planName: string = this.selectedPlan === 1 ? '天气与体感' : this.selectedPlan === 2 ? '植物日记' : this.selectedPlan === 3 ? '家庭能源' : '尚未选择'
    this.weeklySummary = '本周已完成 ' + courseCount + ' 节课程、' + this.studyCount + ' 次学习活动、' + this.quizScore + ' 题正确答题、' + this.notebookCount + ' 条科学笔记。当前七日计划：' + planName + '。下周建议选择一个新主题，完成一次“变量—证据—结论”完整探究。'
  }

  private experimentScenario(): string {
    if (this.lessonTitle.includes('电磁')) return '研究线圈匝数是否会改变电磁铁吸起回形针的数量。'
    if (this.lessonTitle.includes('太阳能')) return '比较相同面积的太阳能板在晴天、阴天和不同朝向下的输出变化。'
    if (this.lessonTitle.includes('光合作用')) return '比较同种植物在不同光照时长下叶片颜色和舒展程度的变化。'
    if (this.lessonTitle.includes('水循环')) return '比较相同叶片在干燥和潮湿环境下透明袋内水珠出现的时间。'
    if (this.lessonTitle.includes('水的三态')) return '记录相同体积冰块在不同环境温度下完全融化所需的时间。'
    if (this.lessonTitle.includes('岩石')) return '比较不同大小颗粒在静水中沉降所需的时间与沉积位置。'
    if (this.lessonTitle.includes('腐蚀')) return '比较有保护层和无保护层的相同金属在潮湿环境中的外观变化。'
    if (this.lessonTitle.includes('电池')) return '比较不同设备的电池标签，归纳容量、用途和回收提示的关联。'
    if (this.lessonTitle.includes('冰晶')) return '用正规气象图片比较冰晶云与普通云的形态和出现条件。'
    if (this.lessonTitle.includes('风媒')) return '比较纸质种子模型在相同高度释放时的落地距离和旋转情况。'
    if (this.lessonTitle.includes('体感')) return '连续记录相同气温下风力、湿度与衣物选择之间的关系。'
    if (this.lessonTitle.includes('光泽')) return '使用可信图片资料比较两种矿物的光泽、颗粒和颜色特征。'
    if (this.lessonTitle.includes('用电安全')) return '核对插线板标识、插孔数量和使用场景，识别可能的过载风险。'
    if (this.lessonTitle.includes('声音')) return '保持橡皮筋材料与弹拨方式一致，只改变松紧程度并比较声音高低。'
    if (this.lessonTitle.includes('气压')) return '比较不同密封状态下的容器现象，并用压强差解释液体运动方向。'
    if (this.lessonTitle.includes('微生物')) return '比较两种食品标签的保存条件、保质期和卫生提醒。'
    if (this.lessonTitle.includes('循环利用')) return '连续记录一周内可减少、重复使用和正确分类的物品数量。'
    if (this.lessonTitle.includes('摩擦')) return '比较相同小车在纸板、布料和光滑塑料板上的滑行距离。'
    if (this.lessonTitle.includes('浮力')) return '比较相同体积的木块、橡皮泥团和空心小船在水中的浮沉状态。'
    if (this.lessonTitle.includes('镜面')) return '比较平面镜、弯曲镜面图片和透镜资料中的成像特征。'
    if (this.lessonTitle.includes('简单电路')) return '在离线电路图中比较串联与并联支路的开关控制范围。'
    if (this.lessonTitle.includes('热传递')) return '比较相同热水杯套上纸、布和空气层后温度下降的示例数据。'
    if (this.lessonTitle.includes('食物营养')) return '比较三份食品标签中的能量、蛋白质和钠含量，并按同一份量换算。'
    if (this.lessonTitle.includes('呼吸与运动')) return '比较静坐、步行和短暂活动后呼吸次数的公开示例记录。'
    if (this.lessonTitle.includes('月相')) return '比较同一月内不同日期月亮的受光面方向和可见形状。'
    if (this.lessonTitle.includes('地震')) return '比较三种家庭避险路线图中避开高坠物和出口位置的差异。'
    if (this.lessonTitle.includes('城市光')) return '比较不同地点夜空可见星数的记录，并控制观察时间与天气条件。'
    if (this.lessonTitle.includes('数据图表')) return '用同一组校园温度数据比较表格、柱状图和折线图能回答的问题。'
    if (this.lessonTitle.includes('科学传播')) return '比较一段科普图文中的事实、数据来源和推测性表达。'
    return '使用同一把工具连续测量三次，比较结果差异并记录可能的误差来源。'
  }

  // Each course owns a different research question, controlled condition, data set and
  // conclusion.  This avoids presenting the same generic "variable exploration" flow
  // across otherwise different lessons.
  private isCurrentCourseLabComplete(): boolean {
    return this.completedLabKeys.indexOf('\n' + this.lessonTitle + '\n') >= 0
  }

  private completeCourseLab(): void {
    if (!this.isCurrentCourseLabComplete()) {
      this.completedLabKeys = this.completedLabKeys.length === 0 ? '\n' + this.lessonTitle + '\n' : this.completedLabKeys + this.lessonTitle + '\n'
      this.studyCount += 1
      this.notebookCount += 1
    }
    this.labFeedback = '示例数据已生成：' + this.labConclusion() + ' 这条探究记录已保存到本机学习档案。'
  }

  private labVariable(): string {
    if (this.lessonTitle.includes('电磁')) return '自变量：线圈匝数（10、20、30 匝）'
    if (this.lessonTitle.includes('太阳能')) return '自变量：太阳能板朝向（东、南、西）'
    if (this.lessonTitle.includes('光合作用')) return '自变量：每日光照时长（2、5、8 小时）'
    if (this.lessonTitle.includes('植物的水循环')) return '自变量：叶片周围空气湿度（低、中、高）'
    if (this.lessonTitle.includes('水的三态')) return '自变量：环境温度（10、20、30℃）'
    if (this.lessonTitle.includes('岩石与地貌')) return '自变量：颗粒直径（大、中、小）'
    if (this.lessonTitle.includes('金属腐蚀')) return '自变量：表面保护方式（裸露、涂油、涂层）'
    if (this.lessonTitle.includes('矿物与电池')) return '自变量：设备待机功能（关闭、标准、常驻）'
    if (this.lessonTitle.includes('冰晶')) return '自变量：观察资料中的冰晶云量（少、中、多）'
    if (this.lessonTitle.includes('风媒')) return '自变量：纸质种子模型的翼展（小、中、大）'
    if (this.lessonTitle.includes('体感')) return '自变量：风力等级（1、3、5 级）'
    if (this.lessonTitle.includes('矿物光泽')) return '自变量：观察光源角度（正面、斜侧、背侧）'
    if (this.lessonTitle.includes('用电安全')) return '自变量：插线板同时使用的设备数量（1、3、5 台）'
    if (this.lessonTitle.includes('声音')) return '自变量：橡皮筋松紧程度（松、中、紧）'
    if (this.lessonTitle.includes('气压')) return '自变量：容器密封状态（开口、半密封、密封）'
    if (this.lessonTitle.includes('微生物')) return '自变量：食品标签的保存条件（常温、冷藏、冷冻）'
    if (this.lessonTitle.includes('循环利用')) return '自变量：一周内重复使用物品的次数（0、3、7 次）'
    if (this.lessonTitle.includes('摩擦')) return '自变量：接触表面材料（纸板、布料、塑料板）'
    if (this.lessonTitle.includes('浮力')) return '自变量：物体形状（实心团、扁平片、空心船）'
    if (this.lessonTitle.includes('镜面')) return '自变量：光学元件类型（平面镜、凸透镜、凹透镜）'
    if (this.lessonTitle.includes('简单电路')) return '自变量：电路连接方式（串联、并联）'
    if (this.lessonTitle.includes('热传递')) return '自变量：保温层材料（无、纸、布、空气层）'
    if (this.lessonTitle.includes('食物营养')) return '自变量：食品标签样本（甲、乙、丙）'
    if (this.lessonTitle.includes('呼吸与运动')) return '自变量：活动状态（静坐、步行、短暂活动）'
    if (this.lessonTitle.includes('月相')) return '自变量：观察日期（初三、初八、十五、二十三）'
    if (this.lessonTitle.includes('地震')) return '自变量：路线中的风险点数量（多、中、少）'
    if (this.lessonTitle.includes('城市光')) return '自变量：观察地点亮度（低、中、高）'
    if (this.lessonTitle.includes('数据图表')) return '自变量：数据表达方式（表格、柱状图、折线图）'
    if (this.lessonTitle.includes('科学传播')) return '自变量：信息表达类型（事实、推测、观点）'
    return '自变量：一次只改变一个可观察条件'
  }

  private labControl(): string {
    if (this.lessonTitle.includes('电磁')) return '控制条件：保持电池、铁芯和通电时间一致。'
    if (this.lessonTitle.includes('太阳能')) return '控制条件：保持板面面积、记录时段和天气资料一致。'
    if (this.lessonTitle.includes('光合作用')) return '控制条件：保持植物种类、浇水量和观察天数一致。'
    if (this.lessonTitle.includes('植物的水循环')) return '控制条件：保持叶片数量、袋子大小和观察时间一致。'
    if (this.lessonTitle.includes('水的三态')) return '控制条件：保持冰块体积、容器和计时方法一致。'
    if (this.lessonTitle.includes('岩石与地貌')) return '控制条件：保持水量、容器和投放高度一致。'
    if (this.lessonTitle.includes('金属腐蚀')) return '控制条件：保持金属种类、放置地点和观察周期一致。'
    if (this.lessonTitle.includes('矿物与电池')) return '控制条件：保持设备型号、屏幕亮度和计时长度一致。'
    if (this.lessonTitle.includes('冰晶')) return '控制条件：使用同一公开气象资料来源和同一观察时段。'
    if (this.lessonTitle.includes('风媒')) return '控制条件：保持纸张材质、释放高度和室内地点一致。'
    if (this.lessonTitle.includes('体感')) return '控制条件：保持气温区间、衣物层数和记录时段一致。'
    if (this.lessonTitle.includes('矿物光泽')) return '控制条件：保持同一矿物图片、屏幕亮度和描述词汇一致。'
    if (this.lessonTitle.includes('用电安全')) return '控制条件：只阅读标识，不插拔、不拆解、不进行带电操作。'
    if (this.lessonTitle.includes('声音')) return '控制条件：保持材料、长度和弹拨方式一致。'
    if (this.lessonTitle.includes('气压')) return '控制条件：保持容器大小、液体量和观察方式一致。'
    if (this.lessonTitle.includes('微生物')) return '控制条件：保持同一类食品、标签来源和比较维度一致。'
    if (this.lessonTitle.includes('循环利用')) return '控制条件：保持同一周、同一家庭场景和分类规则一致。'
    if (this.lessonTitle.includes('摩擦')) return '控制条件：保持小车质量、起始位置和推力一致。'
    if (this.lessonTitle.includes('浮力')) return '控制条件：保持材料总量、水量和容器大小一致。'
    if (this.lessonTitle.includes('镜面')) return '控制条件：保持观察距离、图像来源和记录角度一致。'
    if (this.lessonTitle.includes('简单电路')) return '控制条件：使用离线图示，不进行真实带电连接或拆装。'
    if (this.lessonTitle.includes('热传递')) return '控制条件：保持初始水温、杯子大小和记录间隔一致。'
    if (this.lessonTitle.includes('食物营养')) return '控制条件：按相同份量比较标签，不把不同规格直接相加。'
    if (this.lessonTitle.includes('呼吸与运动')) return '控制条件：保持计时长度、同一人和相同记录方法一致。'
    if (this.lessonTitle.includes('月相')) return '控制条件：保持观察方位、记录时段和同一地区资料一致。'
    if (this.lessonTitle.includes('地震')) return '控制条件：使用公开避险资料，不模拟跳楼、躲藏或危险动作。'
    if (this.lessonTitle.includes('城市光')) return '控制条件：保持天气、视野方向和观察时段尽量一致。'
    if (this.lessonTitle.includes('数据图表')) return '控制条件：使用同一组原始数据，不改变数据单位和时间范围。'
    if (this.lessonTitle.includes('科学传播')) return '控制条件：使用同一段材料，并区分原始来源与转述。'
    return '控制条件：一次只改变一个条件，其余条件保持一致。'
  }

  private labData(): string {
    if (this.lessonTitle.includes('电磁')) return '离线示例数据：10 匝吸起 2 枚回形针；20 匝吸起 5 枚；30 匝吸起 8 枚。'
    if (this.lessonTitle.includes('太阳能')) return '离线示例数据：东向 09:00 读数 42；南向 09:00 读数 58；西向 09:00 读数 31（相对单位）。'
    if (this.lessonTitle.includes('光合作用')) return '离线示例数据：第 7 天叶片舒展评分分别为 2、5、7；不能据此推断所有植物都相同。'
    if (this.lessonTitle.includes('植物的水循环')) return '离线示例数据：2 小时后低湿环境袋壁水珠 7 个、中湿 4 个、高湿 1 个。'
    if (this.lessonTitle.includes('水的三态')) return '离线示例数据：相同冰块融化时间分别为 46、24、13 分钟。'
    if (this.lessonTitle.includes('岩石与地貌')) return '离线示例数据：大颗粒 8 秒沉底、中颗粒 19 秒、小颗粒 43 秒后仍悬浮。'
    if (this.lessonTitle.includes('金属腐蚀')) return '离线示例数据：第 7 天外观变化评分：裸露 6、涂油 2、涂层 1。'
    if (this.lessonTitle.includes('矿物与电池')) return '离线示例数据：同一设备 30 分钟耗电：关闭常驻 2%、标准 4%、常驻 7%。'
    if (this.lessonTitle.includes('冰晶')) return '离线示例数据：资料中冰晶云量增多时，日晕特征记录从“无”到“可辨识”再到“明显”。'
    if (this.lessonTitle.includes('风媒')) return '离线示例数据：相同高度释放后，小翼展落点 0.8 米、中翼展 1.6 米、大翼展 2.1 米。'
    if (this.lessonTitle.includes('体感')) return '离线示例数据：同为 20℃，风力 1、3、5 级的体感记录依次为“舒适、偏凉、明显偏凉”。'
    if (this.lessonTitle.includes('矿物光泽')) return '离线示例数据：同一标本在正面光下“亮点少”、斜侧光下“反光带明显”、背侧光下“纹理更清楚”。'
    if (this.lessonTitle.includes('用电安全')) return '离线示例数据：标识核对发现：1 台低负载正常；3 台需合计功率；5 台同时使用已超过示例额定负载。'
    if (this.lessonTitle.includes('声音')) return '离线示例数据：松、中、紧三种状态的音高记录依次为“低、中、高”。'
    if (this.lessonTitle.includes('气压')) return '离线示例数据：开口容器无明显差异；半密封出现轻微形变；密封条件下压强差现象更明显。'
    if (this.lessonTitle.includes('微生物')) return '离线示例数据：三张标签分别提示“阴凉保存”“冷藏保存”“冷冻保存”，保质期提示不同。'
    if (this.lessonTitle.includes('循环利用')) return '离线示例数据：重复使用 0、3、7 次时，一次性用品使用量分别为 12、7、3 件。'
    if (this.lessonTitle.includes('摩擦')) return '离线示例数据：相同推力下，纸板滑行 82 厘米、布料 46 厘米、塑料板 108 厘米。'
    if (this.lessonTitle.includes('浮力')) return '离线示例数据：实心橡皮泥团下沉；压成船形后漂浮并可承载 6 枚相同硬币。'
    if (this.lessonTitle.includes('镜面')) return '离线示例数据：平面镜成像正立等大；凸透镜资料显示可会聚光线；凹透镜资料显示光线发散。'
    if (this.lessonTitle.includes('简单电路')) return '离线示例数据：串联图中任一开关断开两灯都熄灭；并联图中一条支路断开另一灯仍亮。'
    if (this.lessonTitle.includes('热传递')) return '离线示例数据：20 分钟后温降：无保温 18℃、纸层 14℃、布层 10℃、空气层 8℃。'
    if (this.lessonTitle.includes('食物营养')) return '离线示例数据：每 100 克钠含量：甲 120mg、乙 340mg、丙 610mg；需结合食用量解释。'
    if (this.lessonTitle.includes('呼吸与运动')) return '离线示例数据：一分钟呼吸次数：静坐 15、步行后 20、短暂活动后 27；数分钟后逐步恢复。'
    if (this.lessonTitle.includes('月相')) return '离线示例数据：初三细弯月、初八半月、十五接近满月、二十三再次半月，受光面方向随日期变化。'
    if (this.lessonTitle.includes('地震')) return '离线示例数据：路线甲经过玻璃柜和高书架 4 处风险点；路线乙经过 1 处并靠近开阔出口。'
    if (this.lessonTitle.includes('城市光')) return '离线示例数据：相同晴夜 20:00，可见星数记录：低亮度点 18、中亮度点 9、高亮度点 3。'
    if (this.lessonTitle.includes('数据图表')) return '离线示例数据：一周最高温表格为 20、22、25、24、21、19、20℃；折线图更容易看出先升后降。'
    if (this.lessonTitle.includes('科学传播')) return '离线示例数据：材料 A 标注原始论文链接与样本数；材料 B 只写“研究证明”；材料 C 使用“可能”并说明限制。'
    return '离线示例数据：请记录三次可比较的观察结果。'
  }

  private labConclusion(): string {
    if (this.lessonTitle.includes('电磁')) return '在本示例条件下，线圈匝数增加时吸起回形针数量增多。'
    if (this.lessonTitle.includes('太阳能')) return '板面朝向会改变同一时段的相对输出，仍需结合全天与天气数据判断。'
    if (this.lessonTitle.includes('光合作用')) return '在本示例中，较长光照时长与更高的叶片舒展评分同时出现，但不能忽略水分等条件。'
    if (this.lessonTitle.includes('植物的水循环')) return '袋壁水珠数量与环境湿度有关，蒸腾和凝结需要结合条件解释。'
    if (this.lessonTitle.includes('水的三态')) return '环境温度越高，示例冰块融化越快。'
    if (this.lessonTitle.includes('岩石与地貌')) return '颗粒大小会影响沉降速度，较大颗粒在本示例中先沉积。'
    if (this.lessonTitle.includes('金属腐蚀')) return '保护层能减缓外观变化，但真实防锈效果还受材料和环境影响。'
    if (this.lessonTitle.includes('矿物与电池')) return '更多常驻功能与更高耗电同时出现，节能需要结合实际用途取舍。'
    if (this.lessonTitle.includes('冰晶')) return '冰晶云量与光学现象记录存在对应关系，判断需基于正规资料而非直视太阳。'
    if (this.lessonTitle.includes('风媒')) return '在该纸质模型中，翼展增大与更远的落点同时出现。'
    if (this.lessonTitle.includes('体感')) return '相同气温下，风力增强会使体感更凉，天气决策不能只看气温。'
    if (this.lessonTitle.includes('矿物光泽')) return '光源角度会改变看到的反光特征，单一观察角度不足以判断材料。'
    if (this.lessonTitle.includes('用电安全')) return '设备数量增加会提高过载风险，应以额定功率和安全规则为准。'
    if (this.lessonTitle.includes('声音')) return '在材料和弹拨方式相同的前提下，橡皮筋越紧，声音越高。'
    if (this.lessonTitle.includes('气压')) return '压强差与容器密封状态有关，解释现象时要比较内外条件。'
    if (this.lessonTitle.includes('微生物')) return '食品保存条件不同，标签给出的安全提示也不同，不能把发酵等同于随意久放。'
    if (this.lessonTitle.includes('循环利用')) return '重复使用次数增加时，一次性用品使用量减少，仍应按当地规则分类处理。'
    if (this.lessonTitle.includes('摩擦')) return '接触表面不同会改变滑行距离；本示例中较光滑表面阻碍运动较少。'
    if (this.lessonTitle.includes('浮力')) return '物体能否漂浮与排开水的体积有关；同样材料改变形状后可能改变浮沉结果。'
    if (this.lessonTitle.includes('镜面')) return '不同光学元件对光路的作用不同，判断成像前需先分清元件和观察条件。'
    if (this.lessonTitle.includes('简单电路')) return '串联与并联的支路关系不同，开关位置会影响被控制的用电器范围。'
    if (this.lessonTitle.includes('热传递')) return '保温层能减慢热量交换；本示例中的空气层温降最小，但真实效果还受材料厚度影响。'
    if (this.lessonTitle.includes('食物营养')) return '标签数据需按相同份量比较，单项数值不能替代均衡饮食建议。'
    if (this.lessonTitle.includes('呼吸与运动')) return '活动会提高呼吸需求，恢复时间也能提示身体调节过程；不要把个别数据当作健康诊断。'
    if (this.lessonTitle.includes('月相')) return '月相变化来自太阳、地球和月球相对位置变化，并非月球自身形状每天改变。'
    if (this.lessonTitle.includes('地震')) return '避险路线应减少高坠物和拥挤风险，真实应急时必须遵从现场指挥和官方提示。'
    if (this.lessonTitle.includes('城市光')) return '夜间人造光增多时可见星数减少；还需考虑云量、空气质量和观察能力。'
    if (this.lessonTitle.includes('数据图表')) return '同一数据用不同图表呈现可回答不同问题；结论必须能追溯到原始数据。'
    if (this.lessonTitle.includes('科学传播')) return '可信科普应区分事实、推测和观点，并说明数据来源、适用范围与不确定性。'
    return '结论必须基于可比较的记录，并保留可能的误差来源。'
  }

  private inquiryLines(): string[] {
    const lines: string[] = this.inquiryList.split('\n')
    const result: string[] = []
    for (let i = 0; i < lines.length; i++) {
      if (lines[i].length > 0) result.push(lines[i])
    }
    return result
  }

  private inquiryTopicCount(): number {
    return this.inquiryLines().length
  }

  private inquiryById(id: string): string {
    const lines: string[] = this.inquiryLines()
    for (let i = 0; i < lines.length; i++) {
      if (lines[i].split('|')[0] === id) return lines[i]
    }
    return ''
  }

  private observationLines(id: string): string[] {
    const lines: string[] = this.inquiryData.split('\n')
    const result: string[] = []
    for (let i = 0; i < lines.length; i++) {
      if (lines[i].length > 0 && lines[i].split('|')[0] === id) result.push(lines[i])
    }
    return result
  }

  private observationTotal(): number {
    const lines: string[] = this.inquiryData.split('\n')
    let count: number = 0
    for (let i = 0; i < lines.length; i++) {
      if (lines[i].length > 0) count += 1
    }
    return count
  }

  private createInquiry(): void {
    const name: string = safeField(this.inquiryName.trim())
    const problem: string = safeField(this.inquiryProblem.trim())
    const variable: string = safeField(this.inquiryVariable.trim())
    const unit: string = safeField(this.inquiryUnit.trim())
    if (name.length < 2 || problem.length < 6 || variable.length < 2) {
      this.inquiryFeedback = '请填写课题名（至少 2 字）、研究问题（至少 6 字）和自变量，例如「光照时长」「不同光照下叶片每天舒展几小时」「小时」。'
      return
    }
    const id: string = '' + (this.inquiryTopicCount() + 1)
    const record: string = id + '|' + name + '|' + problem + '|' + variable + '|' + (unit.length === 0 ? '次' : unit)
    this.inquiryList = this.inquiryList.length === 0 ? '\n' + record + '\n' : this.inquiryList + record + '\n'
    this.inquiryActive = id
    this.inquiryReport = ''
    this.inquiryName = ''
    this.inquiryProblem = ''
    this.inquiryVariable = ''
    this.inquiryUnit = ''
    this.studyCount += 1
    this.inquiryFeedback = '课题已创建并保存在本机。现在录入第一组观测：写清条件、数值和看到的现象。'
  }

  private openInquiry(id: string): void {
    this.inquiryActive = id
    this.inquiryReport = ''
    const topic: string = this.inquiryById(id)
    this.inquiryFeedback = topic.length > 0 ? '已打开课题「' + topic.split('|')[1] + '」。继续录入观测，统计结果会即时更新。' : '课题不存在，请先创建。'
  }

  private addObservation(): void {
    if (this.inquiryActive.length === 0) {
      this.inquiryFeedback = '请先创建或选择一个课题。'
      return
    }
    const condition: string = safeField(this.inquiryCondition.trim())
    const note: string = safeField(this.inquiryNote.trim())
    const raw: string = this.inquiryValue.trim()
    const value: number = Number(raw)
    if (condition.length < 2 || note.length < 4 || raw.length === 0 || value !== value) {
      this.inquiryFeedback = '请填写观测条件（至少 2 字）、一个数字，以及现象记录（至少 4 字）。数值可带小数或负号。'
      return
    }
    const row: string = this.inquiryActive + '|' + condition + '|' + value.toFixed(2) + '|' + note
    this.inquiryData = this.inquiryData.length === 0 ? '\n' + row + '\n' : this.inquiryData + row + '\n'
    this.inquiryCondition = ''
    this.inquiryValue = ''
    this.inquiryNote = ''
    this.inquiryReport = ''
    this.studyCount += 1
    this.notebookCount += 1
    this.inquiryFeedback = '第 ' + this.observationLines(this.inquiryActive).length + ' 组观测已保存，统计量、趋势与证据链已即时更新。'
  }

  private inquiryStats(): string {
    if (this.inquiryActive.length === 0) return '尚未选择课题。创建课题并录入数据后，这里会显示由你的输入计算出的统计量。'
    const topic: string = this.inquiryById(this.inquiryActive)
    const unit: string = topic.length > 0 ? topic.split('|')[4] : '次'
    const rows: string[] = this.observationLines(this.inquiryActive)
    if (rows.length === 0) return '当前课题还没有观测数据。录入 2 组以上，应用才能计算平均值、极值与首末变化。'
    let sum: number = 0
    let max: number = Number(rows[0].split('|')[2])
    let min: number = max
    let first: number = max
    let last: number = max
    for (let i = 0; i < rows.length; i++) {
      const v: number = Number(rows[i].split('|')[2])
      sum += v
      if (v > max) max = v
      if (v < min) min = v
      if (i === 0) first = v
      last = v
    }
    const avg: number = sum / rows.length
    const change: number = last - first
    const trend: string = change > 0 ? '上升' : (change < 0 ? '下降' : '基本持平')
    const enough: string = rows.length >= 3 ? '数据已达 3 组，可以初步比较趋势。' : '目前不足 3 组，结论仍属初步，建议继续追加观测。'
    return '观测组数：' + rows.length + ' 组\n平均值：' + avg.toFixed(2) + ' ' + unit + '\n最大值：' + max.toFixed(2) + ' ' + unit + '｜最小值：' + min.toFixed(2) + ' ' + unit + '\n首末变化：' + (change >= 0 ? '+' : '') + change.toFixed(2) + ' ' + unit + '（整体' + trend + '）\n' + enough + '\n证据链：' + rows[0].split('|')[1] + ' → ' + first.toFixed(2) + ' ' + unit + '；' + rows[rows.length - 1].split('|')[1] + ' → ' + last.toFixed(2) + ' ' + unit + '。\n适用边界：结果只描述你自己录入的记录，不替代专业测量；条件不一致时不能把差异直接归因于自变量。'
  }

  private buildInquiryReport(): void {
    const topic: string = this.inquiryById(this.inquiryActive)
    const rows: string[] = this.observationLines(this.inquiryActive)
    if (topic.length === 0 || rows.length === 0) {
      this.inquiryFeedback = '请先选择课题并至少录入一组观测数据，才能生成探究报告。'
      return
    }
    const f: string[] = topic.split('|')
    let detail: string = ''
    for (let i = 0; i < rows.length; i++) {
      const r: string[] = rows[i].split('|')
      detail += '· 第 ' + (i + 1) + ' 组｜' + r[1] + '｜' + r[2] + ' ' + f[4] + '｜' + r[3] + '\n'
    }
    this.inquiryReport = '探究报告（本机生成）\n课题：' + f[1] + '\n研究问题：' + f[2] + '\n自变量：' + f[3] + '｜单位：' + f[4] + '\n\n观测记录\n' + detail + '\n自动统计与结论\n' + this.inquiryStats() + '\n\n下一步：把「条件—数据—解释」连起来，写下一个仍待验证的问题；如需精确结论，请补充重复测量与专业工具。'
    this.studyCount += 1
    this.missionCount += 1
    this.notebookCount += 1
    this.inquiryFeedback = '探究报告已生成并计入本机学习档案。你可以继续追加观测，报告会随数据重新生成。'
  }

  private dayList(): number[] {
    return [0, 1, 2, 3, 4, 5, 6]
  }

  private isPlanDayChecked(day: number): boolean {
    return this.planChecked.substring(day, day + 1) === '1'
  }

  private planCheckedCount(): number {
    let count: number = 0
    for (let i = 0; i < 7; i++) {
      if (this.isPlanDayChecked(i)) count += 1
    }
    return count
  }

  private choosePlanTopic(index: number): void {
    this.planTopic = index
    this.planChecked = '0000000'
    this.planFeedback = '已切换到「' + PLAN_TOPICS[index] + '」七日计划。每日任务与打卡进度保存在本机。'
  }

  private togglePlanDay(day: number): void {
    const was: boolean = this.isPlanDayChecked(day)
    this.planChecked = this.planChecked.substring(0, day) + (was ? '0' : '1') + this.planChecked.substring(day + 1)
    if (!was) this.studyCount += 1
    this.planFeedback = this.planCheckedCount() === 7 ? '七日计划已全部完成！可以生成周报，把证据链和待验证问题一起保存。' : '第 ' + (day + 1) + ' 天已更新，当前进度 ' + this.planCheckedCount() + '/7。'
  }

  private planSummary(): void {
    this.makeWeeklySummary()
    this.planFeedback = '本周学习报告已生成，可在「档案」查看；报告包含课程、探究、练习与成果记录。'
  }

  private currentPractice(): PracticeQuestion {
    return PRACTICE_QUESTIONS[this.practiceIndex % PRACTICE_QUESTIONS.length]
  }

  private practiceOptions(): PracticeOption[] {
    const q: PracticeQuestion = this.currentPractice()
    const mode: number = this.practiceIndex % 3
    if (mode === 0) return [new PracticeOption(q.correct, true), new PracticeOption(q.wrongA, false), new PracticeOption(q.wrongB, false)]
    if (mode === 1) return [new PracticeOption(q.wrongA, false), new PracticeOption(q.correct, true), new PracticeOption(q.wrongB, false)]
    return [new PracticeOption(q.wrongA, false), new PracticeOption(q.wrongB, false), new PracticeOption(q.correct, true)]
  }

  private wrongList(): string[] {
    const lines: string[] = this.practiceWrong.split('\n')
    const result: string[] = []
    for (let i = 0; i < lines.length; i++) {
      if (lines[i].length > 0 && result.indexOf(lines[i]) < 0) result.push(lines[i])
    }
    return result
  }

  private setWrongList(list: string[]): void {
    let value: string = ''
    for (let i = 0; i < list.length; i++) {
      value += list[i] + '\n'
    }
    this.practiceWrong = value
  }

  private practiceWrongCount(): number {
    return this.wrongList().length
  }

  private answerPractice(correct: boolean): void {
    if (this.practiceLocked) {
      this.practiceFeedback = '本题已作答。点「下一题」继续，或到错题本重做。'
      return
    }
    const q: PracticeQuestion = this.currentPractice()
    const key: string = '' + this.practiceIndex
    const wrong: string[] = this.wrongList()
    this.practiceAnswered += 1
    this.studyCount += 1
    this.practiceLocked = true
    if (correct) {
      this.practiceCorrect += 1
      if (wrong.indexOf(key) >= 0) {
        const rest: string[] = []
        for (let i = 0; i < wrong.length; i++) {
          if (wrong[i] !== key) rest.push(wrong[i])
        }
        this.setWrongList(rest)
      }
      this.practiceFeedback = '回答正确｜' + q.course + '：' + q.correct + ' 已计入本机练习档案，正确率即时更新。'
    } else {
      if (wrong.indexOf(key) < 0) wrong.push(key)
      this.setWrongList(wrong)
      this.practiceFeedback = '回答有误，已加入错题本。提示：' + q.course + ' 的关键在于区分「可比较的条件」与「凭印象下结论」。重做时请回到核心原理。'
    }
  }

  private nextPractice(): void {
    this.practiceIndex = (this.practiceIndex + 1) % PRACTICE_QUESTIONS.length
    this.practiceLocked = false
    this.practiceFeedback = '第 ' + (this.practiceIndex + 1) + ' / ' + PRACTICE_QUESTIONS.length + ' 题，选择一项最符合科学原理的结论。'
  }

  private redoWrong(key: string): void {
    const wrong: string[] = this.wrongList()
    const rest: string[] = []
    for (let i = 0; i < wrong.length; i++) {
      if (wrong[i] !== key) rest.push(wrong[i])
    }
    this.setWrongList(rest)
    this.practiceIndex = Number(key)
    this.practiceLocked = false
    this.practiceFeedback = '已进入错题重做：第 ' + (this.practiceIndex + 1) + ' 题。答对后该题会从错题本移除。'
  }

  private thinkingPairs(): string[] {
    const result: string[] = []
    for (let i = 0; i < PRACTICE_QUESTIONS.length; i++) {
      const course: string = PRACTICE_QUESTIONS[i].course
      const deep: LessonDeep | undefined = findLessonDeep(course)
      if (deep !== undefined) {
        result.push(course + '｜研究设计｜' + deep.quizBQuestion)
        result.push(course + '｜真实场景｜' + deep.quizCQuestion)
      }
    }
    return result
  }

  private todayPreview(): string {
    const deep: LessonDeep | undefined = findLessonDeep('电磁')
    if (deep === undefined) return ''
    const parts: string[] = deep.body.split('\n')
    return parts[0] + '\n' + parts[1]
  }

  build() {
    Column() {
      Column() {
        Row() {
          Column({ space: 4 }) {
            Text('电纪元 · 科学学习站').fontSize(26).fontWeight(FontWeight.Bold).fontColor('#FFFFFF')
            Text('自己提出问题、录入观测数据、按计划打卡、连续答题，全程离线').fontSize(13).fontColor('#D9E7FF')
          }.alignItems(HorizontalAlign.Start).layoutWeight(1)
          Text('🔬').fontSize(42)
        }.width('100%').alignItems(VerticalAlign.Center)
        Row({ space: 10 }) {
          Column({ space: 2 }) {
            Text('30 节专题课程').fontSize(16).fontWeight(FontWeight.Medium).fontColor('#FFFFFF')
            Text('已完成 ' + this.completedLessonTotal() + '/30 · 本机学习路径').fontSize(11).fontColor('#D9E7FF')
          }.alignItems(HorizontalAlign.Start).layoutWeight(1).padding(12).backgroundColor('#284A8D').borderRadius(14)
          Column({ space: 2 }) {
            Text('已学习 ' + this.studyCount + ' 次').fontSize(16).fontWeight(FontWeight.Medium).fontColor('#FFFFFF')
            Text('小测正确 ' + this.quizScore + ' 题').fontSize(11).fontColor('#D9E7FF')
          }.alignItems(HorizontalAlign.Start).layoutWeight(1).padding(12).backgroundColor('#284A8D').borderRadius(14)
        }.width('100%').margin({ top: 18 })
      }
      .width('100%').padding(20).backgroundColor('#102A5C')

      Column({ space: 8 }) {
        Row({ space: 8 }) {
          this.navTab('课程', 0, 0)
          this.navTab('单元', 1, 1)
          this.navTab('探索', 3, 3)
          this.navTab('复习', 4, 4)
        }.width('100%')
        Row({ space: 8 }) {
          this.navTab('路线', 6, 6)
          this.navTab('计算台', 7, 7)
          this.navTab('项目', 5, 5)
          this.navTab('档案', 2, 2)
        }.width('100%')
        Row({ space: 8 }) {
          this.navTab('探究', 10, 10)
          this.navTab('计划', 11, 11)
          this.navTab('练习', 12, 12)
          this.navTab('台账', 9, 9)
        }.width('100%')
      }.width('100%').padding({ left: 16, right: 16, top: 12, bottom: 10 }).backgroundColor('#EEF3FF')

      Scroll(this.pageScroller) {
        Column() {
          if (this.section === 0) {
            Column({ space: 14 }) {
              Text('科学学习工作台').fontSize(22).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
              Text('这里不只有课程：输入数据做计算、按路线完成探究、在项目中留下成果，全部可离线完成并保存在本机。').fontSize(14).fontColor('#59657A').lineHeight(21).width('100%').textAlign(TextAlign.Start)

              Column({ space: 10 }) {
                Text('我的工作台 · 本机进度').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Row({ space: 8 }) {
                  Column({ space: 2 }) {
                    Text('' + this.calcCount).fontSize(22).fontWeight(FontWeight.Bold).fontColor('#3167D8')
                    Text('次计算').fontSize(12).fontColor('#59657A')
                  }.layoutWeight(1).padding(12).backgroundColor('#EAF1FF').borderRadius(12)
                  Column({ space: 2 }) {
                    Text('' + this.missionCount).fontSize(22).fontWeight(FontWeight.Bold).fontColor('#17824B')
                    Text('项成果').fontSize(12).fontColor('#59657A')
                  }.layoutWeight(1).padding(12).backgroundColor('#EEF9F1').borderRadius(12)
                  Column({ space: 2 }) {
                    Text(this.completedLessonTotal() + '/30').fontSize(22).fontWeight(FontWeight.Bold).fontColor('#7C3AED')
                    Text('课程完成').fontSize(12).fontColor('#59657A')
                  }.layoutWeight(1).padding(12).backgroundColor('#F3EEFF').borderRadius(12)
                }.width('100%')
                Text(this.latestRecordLine()).fontSize(13).fontColor('#42536E').lineHeight(20).width('100%').textAlign(TextAlign.Start)
                Button('查看计算台账与学习报告').fontSize(15).fontColor('#FFFFFF').backgroundColor('#3167D8').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.navigateTo(9))
              }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)


              Column({ space: 10 }) {
                Row() {
                  Text('我的学习闭环').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#172033').layoutWeight(1)
                  Text('本机实时数据').fontSize(12).fontColor('#3167D8').padding({ left: 9, right: 9, top: 4, bottom: 4 }).backgroundColor('#EAF1FF').borderRadius(10)
                }.width('100%')
                Text('不是阅读清单：自己提出问题、录入数据、按计划打卡、连续答题，应用会即时计算并生成可复查的成果。').fontSize(13).fontColor('#59657A').lineHeight(20).width('100%').textAlign(TextAlign.Start)

                Column({ space: 7 }) {
                  Row() {
                    Text('01 · 我的探究').fontSize(15).fontWeight(FontWeight.Bold).fontColor('#0F5A54').layoutWeight(1)
                    Text(this.inquiryTopicCount() + ' 个课题').fontSize(12).fontColor('#0F766E').padding({ left: 9, right: 9, top: 4, bottom: 4 }).backgroundColor('#E8FAF7').borderRadius(10)
                  }.width('100%')
                  Text('自建研究问题 → 连续录入观测 → 自动计算平均值、极值与趋势 → 生成证据链结论和探究报告。').fontSize(13).fontColor('#4B5563').lineHeight(20)
                  Text('已录入 ' + this.observationTotal() + ' 组观测数据 · 全部由你输入，结果由应用即时计算').fontSize(13).fontColor('#344158').lineHeight(20)
                  Button('创建课题并录入观测').fontSize(14).fontColor('#FFFFFF').backgroundColor('#0F766E').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.navigateTo(10))
                }.width('100%').padding(14).backgroundColor('#F2FBF9').borderRadius(14)

                Column({ space: 7 }) {
                  Row() {
                    Text('02 · 七日学习计划').fontSize(15).fontWeight(FontWeight.Bold).fontColor('#7C3AED').layoutWeight(1)
                    Text(this.planCheckedCount() + '/7 已打卡').fontSize(12).fontColor('#7C3AED').padding({ left: 9, right: 9, top: 4, bottom: 4 }).backgroundColor('#F3EEFF').borderRadius(10)
                  }.width('100%')
                  Text('当前主题：' + PLAN_TOPICS[this.planTopic] + '。每天一项可执行任务，逐日打卡，进度重启后仍在。').fontSize(13).fontColor('#4B5563').lineHeight(20)
                  Button('查看任务并打卡').fontSize(14).fontColor('#FFFFFF').backgroundColor('#7C3AED').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.navigateTo(11))
                }.width('100%').padding(14).backgroundColor('#F8F5FF').borderRadius(14)

                Column({ space: 7 }) {
                  Row() {
                    Text('03 · 练习中心').fontSize(15).fontWeight(FontWeight.Bold).fontColor('#C2410C').layoutWeight(1)
                    Text(this.practiceCorrect + ' / ' + this.practiceAnswered + ' 题正确').fontSize(12).fontColor('#C2410C').padding({ left: 9, right: 9, top: 4, bottom: 4 }).backgroundColor('#FFF0E8').borderRadius(10)
                  }.width('100%')
                  Text('30 道独立选择题 + 60 道情境思考题；即时判分、错题自动收集、可一键重做。').fontSize(13).fontColor('#4B5563').lineHeight(20)
                  Text('当前错题本 ' + this.practiceWrongCount() + ' 题').fontSize(13).fontColor('#344158').lineHeight(20)
                  Button('开始连续答题').fontSize(14).fontColor('#FFFFFF').backgroundColor('#C2410C').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.navigateTo(12))
                }.width('100%').padding(14).backgroundColor('#FFF7F2').borderRadius(14)

                Text('配套内容：30 节含精读正文的专题课程、12 条学习路线、8 个真实场景项目、4 个可输入计算工具，全部离线可用。').fontSize(12).fontColor('#59657A').lineHeight(19)
              }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 8 }) {
                Row() {
                  Text('今日课程 · 电磁与能源').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').layoutWeight(1)
                  Text('第 1 课').fontSize(12).fontColor('#3167D8').padding({ left: 9, right: 9, top: 4, bottom: 4 }).backgroundColor('#EAF1FF').borderRadius(10)
                }.width('100%')
                Text(this.todayPreview()).fontSize(14).fontColor('#42536E').lineHeight(22).width('100%').textAlign(TextAlign.Start)
                Text('完整课程含五段精读正文、变量探究数据台、生活观察任务、三道独立小测与随堂笔记。').fontSize(13).fontColor('#59657A').lineHeight(20)
                Button('打开今日课程并阅读正文').fontSize(14).fontColor('#FFFFFF').backgroundColor('#3167D8').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.navigateTo(1))
              }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 10 }) {
                Row() {
                  Text('12 条连续学习路线').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#172033').layoutWeight(1)
                  Text('36 个可完成环节').fontSize(12).fontColor('#3167D8').padding({ left: 9, right: 9, top: 4, bottom: 4 }).backgroundColor('#EAF1FF').borderRadius(10)
                }.width('100%')
                Text('从现实问题进入：每条路线包含不同的证据清单、离线样例、行动成果与本机保存进度。它把课程知识用于能源、天气、生态、材料、健康、防灾、数据和信息判断。').fontSize(14).fontColor('#4B5563').lineHeight(21)
                Row({ space: 8 }) {
                  Button('能源与天气').fontSize(13).fontColor('#1E3F75').backgroundColor('#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openRoute(1))
                  Button('植物与材料').fontSize(13).fontColor('#17613B').backgroundColor('#EEF9F1').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openRoute(3))
                  Button('健康与安全').fontSize(13).fontColor('#9A3412').backgroundColor('#FFF0E8').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openRoute(6))
                }.width('100%')
                Row({ space: 8 }) {
                  Button('信息与数据').fontSize(13).fontColor('#5B21B6').backgroundColor('#F3EEFF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openRoute(8))
                  Button('水与光环境').fontSize(13).fontColor('#245B9A').backgroundColor('#EEF7FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openRoute(9))
                  Button('声音与表达').fontSize(13).fontColor('#0F5A54').backgroundColor('#E8FAF7').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openRoute(11))
                }.width('100%')
                Button('查看全部 12 条学习路线').fontSize(14).fontColor('#FFFFFF').backgroundColor('#3167D8').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openRoute(1))
              }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 8 }) {
                Text('离线科学计算台 · 4 个可输入工具').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text('四个工具都需要你自己输入数值或勾选条件：能源账本算耗电与费用、天气决策生成出行清单、标签换算统一份量比较、证据核验给出可靠度评分。结果含解释与适用边界，并写入本机档案。').fontSize(14).fontColor('#4B5563').lineHeight(21)
                Button('打开计算台：输入数值并查看结果').fontSize(14).fontColor('#0F5A54').backgroundColor('#E8FAF7').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openTool(1))
              }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 10 }) {
                Row() {
                  Text('8 个真实场景项目').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#172033').layoutWeight(1)
                  Text('24 个项目环节').fontSize(12).fontColor('#7C3AED').padding({ left: 9, right: 9, top: 4, bottom: 4 }).backgroundColor('#F3EEFF').borderRadius(10)
                }.width('100%')
                Text('先从一个完整项目开始：每个项目都有不同的研究问题、证据清单、离线数据工作台、成果任务和核验题，不是同一份课程的重复变体。').fontSize(14).fontColor('#4B5563').lineHeight(21)
                Row({ space: 8 }) {
                  Button('校园能源侦探').fontSize(13).fontColor('#1E3F75').backgroundColor('#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openProject(1))
                  Button('一周天气数据站').fontSize(13).fontColor('#245B9A').backgroundColor('#EEF7FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openProject(2))
                }.width('100%')
                Row({ space: 8 }) {
                  Button('植物生长观察所').fontSize(13).fontColor('#17613B').backgroundColor('#EEF9F1').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openProject(3))
                  Button('材料耐久设计室').fontSize(13).fontColor('#5B21B6').backgroundColor('#F3EEFF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openProject(4))
                }.width('100%')
                Row({ space: 8 }) {
                  Button('运动与摩擦挑战').fontSize(13).fontColor('#9A3412').backgroundColor('#FFF0E8').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openProject(5))
                  Button('食品标签数据工坊').fontSize(13).fontColor('#17613B').backgroundColor('#EEF9F1').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openProject(6))
                }.width('100%')
                Row({ space: 8 }) {
                  Button('安全路线规划员').fontSize(13).fontColor('#9A3412').backgroundColor('#FFF0E8').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openProject(7))
                  Button('科学信息核验台').fontSize(13).fontColor('#0F5A54').backgroundColor('#E8FAF7').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openProject(8))
                }.width('100%')
                Text('项目记录、成果草稿与完成进度仅保存在当前设备本地；每次杀进程后仍可继续。').fontSize(12).fontColor('#17613B').lineHeight(19).padding(10).backgroundColor('#EEF9F1').borderRadius(10)
              }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 8 }) {
                Row() {
                  Text('30 课完整课程目录').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').layoutWeight(1)
                  Text('5 大主题路径').fontSize(12).fontColor('#3167D8').padding({ left: 9, right: 9, top: 4, bottom: 4 }).backgroundColor('#EAF1FF').borderRadius(10)
                }.width('100%')
                Text('01—06 基础科学：电磁与能源、可再生能源、光合作用、植物水循环、水的三态、岩石地貌。\n07—12 进阶观察：金属腐蚀、矿物与电池、冰晶折射、风媒传播、体感温度、矿物光泽。\n13—18 方法与实践：用电安全、声音振动、空气气压、微生物发酵、循环利用、科学测量。\n19—24 力学与健康：摩擦运动、浮力密度、镜面透镜、简单电路、热传递、营养标签。\n25—30 地球与素养：呼吸运动、月相观察、地震防灾、城市光污染、数据图表、科学传播。').fontSize(13).fontColor('#42536E').lineHeight(21)
                Text('所有课程均可离线学习；每课配有约 400 字精读正文（现象、原理、证据案例、误解纠正、延伸思考五段）、独立变量探究、离线示例数据、生活任务和三道独立命题小测。').fontSize(13).fontColor('#17613B').lineHeight(20).padding(10).backgroundColor('#EEF9F1').borderRadius(10)
              }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 8 }) {
                Text('能量与技术').fontSize(16).fontWeight(FontWeight.Medium).fontColor('#3167D8').width('100%').textAlign(TextAlign.Start)
                Text('电流、磁场、光能与机械能如何在设备中转化。').fontSize(13).fontColor('#59657A').width('100%').textAlign(TextAlign.Start)
                Row({ space: 8 }) {
                  Button('电磁与能源').fontSize(14).fontColor('#1E3F75').backgroundColor('#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('电磁与能源：让电流变成力量', '能量与技术 · 第 1 课', '认识电流、磁场与线圈的关系，理解电磁铁在生活中的应用。', '通电导线周围会产生磁场；线圈和铁芯能让磁性更集中、更明显。', '观察家中的门铃、风扇或充电线：它们分别把哪一种能量转化成了哪一种能量？', '电磁铁的强弱与电流、线圈匝数和铁芯材料有关。工程师会在安全范围内调节这些条件。', '画出一个电铃或电磁起重机的工作流程：电能经过哪些环节，最后产生什么效果？', '要比较线圈匝数对磁性的影响，最合适的方案是？', '只改变线圈匝数，保持电池和铁芯相同。', '同时更换电池、铁芯和线圈。', '只凭手感判断，不做记录。'))
                  Button('太阳能与风能').fontSize(14).fontColor('#1E3F75').backgroundColor('#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('太阳能与风能：可再生能源的转换', '能量与技术 · 第 2 课', '理解光伏效应与风力发电的基本链路，认识设备的安全工作范围。', '太阳能板把光能转换为电能；风机先获得机械能，再由发电机产生电能。', '连续三天记录天气：晴天、阴天和有风时，哪些发电方式更可能有优势？', '能源系统需要考虑资源是否稳定、储能是否充分以及输送过程的损耗，不能只比较某一天的发电量。', '为学校屋顶设计一份能源观察表：天气、时段、风况、预计供电对象。', '为什么要连续记录多天的太阳能或风能条件？', '天气会变化，多天数据更能反映规律。', '一天的数据已经能代表全年。', '只需要记录设备的颜色。'))
                }.width('100%')
              }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 8 }) {
                Text('生命与环境').fontSize(16).fontWeight(FontWeight.Medium).fontColor('#17824B').width('100%').textAlign(TextAlign.Start)
                Text('从植物吸水、光合作用到生态环境中的能量流动。').fontSize(13).fontColor('#59657A').width('100%').textAlign(TextAlign.Start)
                Row({ space: 8 }) {
                  Button('光合作用').fontSize(14).fontColor('#17613B').backgroundColor('#EEF9F1').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('光合作用：植物如何制造养分', '生命与环境 · 第 3 课', '了解植物进行光合作用所需的条件，以及它在食物链中的意义。', '叶绿体利用光能，把水和二氧化碳转化为有机物，并释放氧气。', '观察阳台或校园植物：同一种植物在向阳和背阴位置的叶片有哪些差异？', '绿色植物不是“吃土”长大的；它们利用光能把空气和水中的原料转化为有机物，成为生态系统的重要生产者。', '制作“叶片的一天”观察卡：记录光照时段、叶片方向和叶色变化。', '光合作用中最关键的能量来源是？', '阳光提供的光能。', '土壤本身提供的光能。', '叶片的颜色自动产生能量。'))
                  Button('植物的水循环').fontSize(14).fontColor('#17613B').backgroundColor('#EEF9F1').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('植物的水循环：从根到叶的运输', '生命与环境 · 第 4 课', '理解根系吸水、导管运输和蒸腾作用如何配合。', '蒸腾作用会带动水分沿导管向上运输，叶片表面的气孔参与调节。', '给叶片套上透明袋并在成人指导下观察：袋壁水珠可能来自哪里？', '水从根部进入后并不是静止不动。蒸腾作用形成的拉力，帮助水分和无机盐沿导管向上移动。', '比较同一株植物早晚的叶片状态，写下温度、光照和叶片是否舒展。', '透明袋内出现水珠时，较合理的解释是？', '叶片释放的水汽在袋壁凝结。', '植物从袋外吸进了水珠。', '水珠证明叶片在制造塑料。'))
                }.width('100%')
              }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 8 }) {
                Text('地球、物质与天气').fontSize(16).fontWeight(FontWeight.Medium).fontColor('#A55B19').width('100%').textAlign(TextAlign.Start)
                Text('通过水的三态、岩石风化与天气现象认识持续变化的自然世界。').fontSize(13).fontColor('#59657A').width('100%').textAlign(TextAlign.Start)
                Row({ space: 8 }) {
                  Button('水的三态').fontSize(14).fontColor('#245B9A').backgroundColor('#EEF7FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('水的三态：状态变化与热量', '物态与天气 · 第 5 课', '区分熔化、凝固、蒸发和凝结，理解状态变化不等于物质变化。', '温度改变分子运动状态，水可以在固态、液态和气态之间转换。', '记录一杯冰水外壁的变化：水珠出现的位置和时间能说明什么？', '水蒸气遇到更冷的表面会凝结成液态水；这一过程常出现在杯壁、窗户和清晨的草叶上。', '设计“冰水杯观察卡”：画出水珠出现的位置，并标注室内外温度差异。', '冰水杯外壁的水珠主要来自哪里？', '空气中的水蒸气遇冷凝结。', '杯子内部的水穿过杯壁。', '冰块自动变成了杯外的水。'))
                  Button('岩石与地貌').fontSize(14).fontColor('#7A501E').backgroundColor('#FFF6E8').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('岩石与地貌：风化、搬运和沉积', '地球与物质 · 第 6 课', '认识风化和侵蚀如何塑造地貌，理解流水与风的长期作用。', '流水和风能搬运颗粒；当能量变弱时，颗粒会按大小逐步沉积。', '寻找附近的石块或沙粒，在不采集受保护物体的前提下比较它们的形状与大小。', '岩石表面会因冷热、流水、风和生物作用逐渐破碎。颗粒的大小和圆润程度，常能提示它们经历过怎样的搬运。', '用照片或速写比较两种石头：颜色、颗粒大小、边缘圆润程度和所在位置。', '流水速度逐渐变慢时，通常先沉积的是？', '颗粒较大、较重的材料。', '所有颗粒永远同时沉积。', '完全不受颗粒大小影响。'))
                }.width('100%')
              }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 10 }) {
                Text('进阶专题实验室').fontSize(16).fontWeight(FontWeight.Medium).fontColor('#7C3AED').width('100%').textAlign(TextAlign.Start)
                Text('6 个独立专题，覆盖材料、天气、生命与环境中的真实观察场景。').fontSize(13).fontColor('#59657A').width('100%').textAlign(TextAlign.Start)
                Row({ space: 8 }) {
                  Button('金属腐蚀').fontSize(13).fontColor('#5B21B6').backgroundColor('#F3EEFF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('金属腐蚀：铁为什么会生锈', '材料与工程 · 第 7 课', '认识水、氧气和表面保护对金属腐蚀的影响。', '铁锈的形成需要特定条件；涂层、干燥和合金材料能够减缓腐蚀。', '观察家中金属物品的不同表面：油漆、镀层或干燥存放如何影响外观？', '腐蚀是长期过程。比较时要关注材料、环境湿度、是否有保护层等条件，不能把不同物品简单归为一个原因。', '给一件常见金属工具设计“防锈方案卡”，说明环境、措施和理由。', '为了比较防锈效果，最需要保持相同的是？', '金属种类和观察时间。', '每组使用完全不同的金属。', '只拍一张照片就结束。'))
                  Button('矿物与电池').fontSize(13).fontColor('#5B21B6').backgroundColor('#F3EEFF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('矿物与电池：材料如何储存能量', '材料与工程 · 第 8 课', '了解矿物材料在电池、导线和电子设备中的作用。', '不同材料具有不同的导电性、稳定性和资源成本；电池把化学能转化为电能。', '在不拆解电池的前提下，查找一件电子设备标注的电池类型和回收提示。', '电池不是普通垃圾。安全使用、避免短路和按规定回收，是材料科学进入生活的重要一环。', '制作“我的设备能源标签”：设备用途、电池类型、充电习惯和回收方式。', '废旧电池更合适的处理方式是？', '按当地规则投放到指定回收渠道。', '拆开看看内部材料。', '和普通纸张混放。'))
                }.width('100%')
                Row({ space: 8 }) {
                  Button('冰晶折射').fontSize(13).fontColor('#245B9A').backgroundColor('#EEF7FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('冰晶折射：光在空气中的路径', '天气与光学 · 第 9 课', '认识光在不同介质中传播方向可能发生改变。', '光进入密度不同的介质时传播方向会改变，空气中的冰晶和水滴能形成丰富的光学现象。', '查看天气照片或科普资料，比较彩虹、日晕和普通云层的外观差别；不要直视太阳。', '观察光学现象时，安全比“拍到罕见画面”更重要。使用已有照片和正规资料也能进行科学比较。', '建立“天空现象图鉴”：时间、云况、太阳位置和现象描述。', '观察日晕时最安全的做法是？', '避开直视太阳，使用正规资料辅助判断。', '长时间盯着太阳看细节。', '用放大镜观察太阳。'))
                  Button('风媒传播').fontSize(13).fontColor('#17613B').backgroundColor('#EEF9F1').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('风媒传播：植物种子如何旅行', '生命与环境 · 第 10 课', '比较不同种子结构与传播方式的关系。', '翅、绒毛和轻小的结构有利于借助风力传播；果实与种子的结构通常与环境相适应。', '在校园或公园远距离观察两种植物的果实，不采摘、不投掷，也不接触未知植物。', '种子传播方式不只一种。风、水、动物和重力都会影响种子到达新地点的机会。', '画出两种种子的外形，并预测哪种更容易随风移动，写下理由。', '哪种特征更可能帮助种子借风传播？', '轻小、具有绒毛或翅状结构。', '更重且表面完全光滑。', '必须具有鲜艳颜色。'))
                }.width('100%')
                Row({ space: 8 }) {
                  Button('体感温度').fontSize(13).fontColor('#A55B19').backgroundColor('#FFF6E8').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('体感温度：风、湿度与人体感受', '天气与健康 · 第 11 课', '理解气温与体感温度并不完全相同，认识天气风险提示。', '风会加快皮肤表面的散热；湿度影响汗液蒸发，因此相同气温下人们的感觉可能不同。', '记录天气预报中的气温、风力和湿度，并写下当天衣物选择；不在极端天气下进行户外测试。', '天气观察应服务于安全决策。高温、强风、雷雨或寒潮时，应优先遵守预警和成人建议。', '完成一份“上学前天气决策卡”：温度、降水、风力、衣物与安全提醒。', '风力增大时，人体在相同气温下可能？', '散热更快，感觉更凉。', '一定感觉更热。', '完全没有任何影响。'))
                  Button('矿物光泽').fontSize(13).fontColor('#7A501E').backgroundColor('#FFF6E8').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('矿物光泽：用特征描述材料', '地球与物质 · 第 12 课', '学习用颜色、光泽、颗粒和硬度等多个特征描述矿物。', '单一颜色往往不足以判断矿物；科学分类需要组合多个可观察特征，并保留不确定性。', '使用图片或博物馆公开资料比较两种矿物的光泽和颗粒；不敲击、不私自采集标本。', '“像金属一样发亮”是一种观察描述，不等于已经确定了矿物名称。先描述，再查证，是可靠的学习方法。', '完成一张“矿物描述卡”：颜色、光泽、颗粒、来源和还需查证的问题。', '识别矿物时更可靠的做法是？', '结合多个特征，并使用可信资料核对。', '只看一种颜色就下结论。', '根据名字猜测成分。'))
                }.width('100%')
              }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 10 }) {
                Text('科学方法与生活实践').fontSize(16).fontWeight(FontWeight.Medium).fontColor('#0F766E').width('100%').textAlign(TextAlign.Start)
                Text('6 节方法课把课堂概念延伸到安全、测量、声音、空气、微生物与循环利用。').fontSize(13).fontColor('#59657A').width('100%').textAlign(TextAlign.Start)
                Row({ space: 8 }) {
                  Button('家庭用电安全').fontSize(13).fontColor('#0F5A54').backgroundColor('#E8FAF7').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('家庭用电安全：认识风险与保护', '科学方法与生活实践 · 第 13 课', '认识常见用电风险和安全习惯，理解保护装置的作用边界。', '安全用电的核心是避免接触带电部位、避免过载和受潮，并在发现异常时寻求成人或专业人员帮助。', '观察家中插线板的安全标识和开关位置；不插拔、不拆解、不用湿手触碰设备。', '保险装置和接地保护能降低风险，但它们不能替代正确的使用习惯。科学学习首先要知道哪些事情不应自行尝试。', '制作“用电安全提醒卡”：列出三个可执行习惯，并说明它们分别预防什么风险。', '发现电线外皮破损时，更合适的做法是？', '停止使用并告诉成人或专业人员处理。', '用胶带随意缠好后继续使用。', '用手测试是否仍然带电。'))
                  Button('声音与振动').fontSize(13).fontColor('#0F5A54').backgroundColor('#E8FAF7').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('声音与振动：听见现象背后的运动', '科学方法与生活实践 · 第 14 课', '理解声音由振动产生，认识音调和响度与不同条件的关系。', '物体振动会带动周围介质形成声波；振动频率和振幅会影响我们听到的声音特征。', '轻触正在发声的音箱外壳或橡皮筋，在安全音量下比较不同松紧程度的声音。', '同一个现象常有多个可观察量。记录声音时可以描述高低、强弱、持续时间和环境，而不是只写“很好听”。', '设计“声音观察表”：物体、动作、声音高低、声音强弱和你的解释。', '改变橡皮筋松紧后，最适合比较的变量是？', '保持材料相同，只改变松紧程度。', '同时换材料、长度和弹拨方式。', '不记录任何变化，只凭记忆判断。'))
                }.width('100%')
                Row({ space: 8 }) {
                  Button('空气与气压').fontSize(13).fontColor('#0F5A54').backgroundColor('#E8FAF7').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('空气与气压：看不见的推力', '科学方法与生活实践 · 第 15 课', '认识空气占据空间并具有压强，理解日常现象中的压强差。', '空气虽然看不见，却有质量并会向各个方向施加压力；压强差会影响液体和物体的运动。', '观察吸管饮水、密封袋或天气变化中的气压提示；不进行密闭容器加热或高压实验。', '解释压强现象时，需要说明容器内外条件是否不同。不能把“吸”当作唯一原因，而要考虑压力差。', '画一张压强示意图：标出容器内、容器外和可能的运动方向。', '使用吸管时，液体上升更合理的解释是？', '吸管内压强变小，外部空气压强推动液体上升。', '液体主动沿吸管爬上来。', '空气只会向上施加压力。'))
                  Button('微生物与发酵').fontSize(13).fontColor('#0F5A54').backgroundColor('#E8FAF7').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('微生物与发酵：食物中的生命活动', '科学方法与生活实践 · 第 16 课', '了解发酵食品与微生物活动的基础概念，建立食品卫生意识。', '某些微生物会在合适条件下利用糖类等物质并产生新的风味或气体；食品制作必须遵守卫生和保存规则。', '查看包装食品的配料表或保质期标识，比较酸奶、面包或泡菜的储存提示；不食用来源不明的发酵物。', '“发酵”不等于“放久了”。温度、卫生、原料和时间都会影响结果，异常气味或外观不应作为试吃理由。', '完成“食品标签阅读卡”：配料、保存条件、生产日期和你还想查证的问题。', '遇到来源不明、外观异常的发酵食品，正确做法是？', '不食用，并请成人按食品安全原则处理。', '先尝一口再判断。', '把它和其他食品混在一起保存。'))
                }.width('100%')
                Row({ space: 8 }) {
                  Button('循环利用').fontSize(13).fontColor('#0F5A54').backgroundColor('#E8FAF7').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('循环利用：材料的第二次生命', '科学方法与生活实践 · 第 17 课', '认识减少、重复使用和回收的优先顺序，理解分类与材料循环的关系。', '资源管理不仅是“扔进回收箱”。减少不必要消耗、延长物品使用时间和正确分类都能降低资源压力。', '记录一天中可重复使用的物品，例如水杯、购物袋或纸张；按当地规则处理电池、药品等特殊物品。', '回收体系需要干净、分类正确的材料。被食物污染的纸张或混装材料，可能降低后续处理效率。', '设计一份“低废弃一周计划”：选择一件可以减少、重复使用和正确回收的物品。', '处理废旧电池时，最合适的方式是？', '遵循当地规定交给指定回收渠道。', '拆开提取里面的材料。', '和厨余垃圾混合投放。'))
                  Button('科学测量与误差').fontSize(13).fontColor('#0F5A54').backgroundColor('#E8FAF7').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('科学测量与误差：让证据更可靠', '科学方法与生活实践 · 第 18 课', '学习用单位、重复测量和条件记录提升观察的可靠性。', '一次读数可能受工具、环境和操作影响。重复测量、记录单位和说明条件，能让结论更值得比较。', '选择一件安全物品，连续测量三次长度或时间，记录每次结果与测量工具；不要测量危险设备。', '误差并不一定意味着“做错了”。重要的是识别可能来源，并用更多可比较的数据改进判断。', '写一张“测量报告卡”：问题、工具、单位、三次结果、平均趋势与可能误差。', '为什么要记录单位和测量条件？', '它们让结果可以被理解、比较和复查。', '数字本身永远不需要背景。', '只要结果好看就可以省略。'))
                }.width('100%')
              }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 10 }) {
                Text('跨学科拓展课程库').fontSize(16).fontWeight(FontWeight.Medium).fontColor('#C2410C').width('100%').textAlign(TextAlign.Start)
                Text('12 节新课程把力学、光学、健康、天文、防灾、数据素养和科学传播连接到真实生活；每节均有不同的任务、数据台与安全边界。').fontSize(13).fontColor('#59657A').lineHeight(20).width('100%').textAlign(TextAlign.Start)
                Row({ space: 8 }) {
                  Button('摩擦与运动').fontSize(13).fontColor('#9A3412').backgroundColor('#FFF0E8').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('摩擦与运动：为什么物体会慢下来', '运动与力 · 第 19 课', '认识摩擦力对运动的影响，并学习用距离记录比较不同表面。', '物体接触面之间会产生摩擦。摩擦既能阻碍运动，也能帮助我们行走、刹车和抓握。', '用同一辆玩具小车在安全平整的纸板、布料和塑料板上滑行，记录停止前的大致距离。', '比较运动现象时，起点、推力、物体质量和接触面都会影响结果。先控制条件，再讨论摩擦。', '制作一张“生活中的摩擦”卡：写出鞋底、防滑垫和自行车刹车分别利用了什么作用。', '要比较表面对滑行距离的影响，应保持什么相同？', '小车、起点和推力。', '每次换一辆车并改变推力。', '只凭感觉说哪一面更滑。'))
                  Button('浮力与密度').fontSize(13).fontColor('#0F5A54').backgroundColor('#E8FAF7').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('浮力与密度：同样材料为什么能浮起来', '物质与力 · 第 20 课', '理解物体形状、排开水的体积与浮沉现象的关系。', '液体会向上托住物体；物体排开液体的多少与形状有关，因此同样材料改变形状可能改变浮沉状态。', '在成人陪同下用一小块橡皮泥做实心团和小船形，观察它们在清水中的状态；不要靠近深水。', '浮沉不是单看“重不重”。要同时考虑物体整体体积、形状和排开液体的体积。', '画出一艘小船的横截面，标出它排开水的区域，并写下为什么不宜超载。', '同样一块橡皮泥压成小船后更容易漂浮，主要因为？', '排开水的体积增大。', '橡皮泥的质量自动消失。', '水不再对它产生作用。'))
                }.width('100%')
                Row({ space: 8 }) {
                  Button('镜面与透镜').fontSize(13).fontColor('#245B9A').backgroundColor('#EEF7FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('镜面与透镜：光怎样改变我们看到的图像', '光学与视觉 · 第 21 课', '分辨平面镜和透镜的基本作用，理解光路与成像的关系。', '镜面反射光线，透镜能使光线会聚或发散。不同元件形成的图像特征不同，不能只凭“看起来放大”判断。', '查看眼镜、放大镜和后视镜的公开科普图，比较它们的外形与用途；不使用激光或强光实验。', '光学器件的作用与光路有关。观察时要说明元件、物距、角度和图像特征，而不是只给出结论。', '完成“我的光学工具清单”：选择三件工具，写出它们利用反射、会聚或发散中的哪一种现象。', '平面镜中的像通常具有哪种特征？', '正立且与物体大小相近。', '一定倒立且缩小。', '完全不受观察角度影响。'))
                  Button('简单电路').fontSize(13).fontColor('#1E3F75').backgroundColor('#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('简单电路：开关如何控制用电器', '能量与技术 · 第 22 课', '通过离线电路图理解串联、并联与开关控制范围。', '闭合回路才可能让电流持续通过；串联电路共享一条路径，并联电路拥有多个支路。', '阅读应用内电路图，找出开关断开时会受影响的灯泡；不连接真实电源、不拆解电器。', '电路学习先从图示与安全习惯开始。现实电器内部结构复杂，不能自行拆装或用裸导线尝试。', '画一张“房间照明规划图”：用符号标出两个灯和各自开关，说明为什么选择这种控制方式。', '并联电路中一条支路断开时，另一条支路通常？', '仍可能继续工作。', '一定同时停止。', '会把电能变成磁铁。'))
                }.width('100%')
                Row({ space: 8 }) {
                  Button('热传递与保温').fontSize(13).fontColor('#A55B19').backgroundColor('#FFF6E8').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('热传递与保温：热量如何移动', '物态与天气 · 第 23 课', '认识传导、对流和辐射的基本差别，理解保温设计。', '热量会从温度较高处向较低处传递。材料、空气层和表面积会影响热量传递的快慢。', '比较保温杯、纸杯套和衣物标签中的保温设计；不触碰高温器具，不自行加热密闭容器。', '好的保温方案并非“让热消失”，而是减慢热量交换。比较时应使用相同初温和相同记录间隔。', '设计“午餐保温方案”：容器、保温层、预计时间和安全提醒。', '保温层主要起到什么作用？', '减慢热量交换。', '让热量完全消失。', '让所有物体温度立刻相同。'))
                  Button('食物营养标签').fontSize(13).fontColor('#17613B').backgroundColor('#EEF9F1').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('食物营养标签：用数据理解一餐', '生命与健康 · 第 24 课', '学会读取食品营养成分表，理解份量与均衡饮食的关系。', '营养标签中的数值通常以每份或每百克计。比较前要先统一份量，并结合完整饮食结构理解。', '选取三种包装食品的标签，记录能量、蛋白质、脂肪、钠和建议食用量；不把标签当作医疗建议。', '科学阅读标签不是给食物简单贴“好坏”标签，而是理解份量、频率和个体需要，遇到健康问题应咨询专业人员。', '完成“早餐标签对比卡”：选择两种食品，按同一份量写出一项相同点和一项不同点。', '比较两份食品的钠含量前，最先要确认什么？', '是否按相同份量标示。', '包装颜色是否相同。', '广告语是否吸引人。'))
                }.width('100%')
                Row({ space: 8 }) {
                  Button('呼吸与运动').fontSize(13).fontColor('#17613B').backgroundColor('#EEF9F1').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('呼吸与运动：身体怎样调节供氧', '生命与健康 · 第 25 课', '认识活动强度与呼吸变化的关系，建立安全运动记录意识。', '活动时肌肉需要更多能量和氧气，呼吸与心率会随之改变；每个人的反应存在差异。', '在身体舒适和成人同意的前提下，记录静坐与正常步行后的一分钟呼吸次数；如感到不适立即停止。', '个人记录只能用于了解趋势，不用于诊断。出现胸闷、头晕或持续不适时，应停止活动并寻求成人或医疗帮助。', '绘制“活动—呼吸—恢复”时间线，标出你使用的计时方式和安全停止条件。', '运动后呼吸加快更合理的解释是？', '身体对氧气和能量的需求增加。', '肺部停止工作。', '所有人的数值必然完全相同。'))
                  Button('月相观察').fontSize(13).fontColor('#5B21B6').backgroundColor('#F3EEFF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('月相观察：月亮为什么每天不一样', '地球与宇宙 · 第 26 课', '理解月相来自日地月相对位置变化，学会连续记录天空观察。', '月球一半始终被太阳照亮；从地球看到的受光部分随三者相对位置变化而改变。', '连续一个月用公开天文日历或安全观察记录月亮的形状和位置；夜间外出须由成人陪同。', '月相是周期性变化。一次看到的月亮不能代表整个月，连续记录能帮助我们发现规律。', '制作“月相四格卡”：初月、上弦、满月、下弦，写下你看到的受光面变化。', '月相变化的主要原因是？', '日地月相对位置变化。', '月球每天改变自身形状。', '云层把月亮切成不同形状。'))
                }.width('100%')
                Row({ space: 8 }) {
                  Button('地震与防灾').fontSize(13).fontColor('#9A3412').backgroundColor('#FFF0E8').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('地震与防灾：提前认识安全行动', '地球与安全 · 第 27 课', '认识地震风险与避险原则，学习阅读家庭和学校的安全路线。', '地震会造成摇晃与坠物风险。真正的应急行动必须遵从学校、社区和现场指挥的正式指引。', '查看家庭或学校的官方疏散示意图，标出开阔区域、易坠物区域和集合点；不要自行模拟危险避险动作。', '防灾学习的目标是提前认识风险与路线，而不是制造恐慌。不同场所的行动要求可能不同，应以当地官方指南为准。', '制作“安全路线检查表”：出口、集合点、需要避开的物体和向谁报告。', '设计避险路线时，更应该优先避开什么？', '玻璃、高书架和可能坠落物。', '开阔出口与集合点。', '老师或现场指挥的提醒。'))
                  Button('城市光污染').fontSize(13).fontColor('#5B21B6').backgroundColor('#F3EEFF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('城市光污染：夜空与照明设计', '环境与数据 · 第 28 课', '认识人造光如何影响夜空、生态与生活，学习记录可见度数据。', '夜间过强或方向不合理的照明会增加天空亮度，也可能影响动物活动和人类休息。', '在安全地点与成人陪同下，比较不同区域夜空的亮度或可见星数；不进入车道、工地和偏僻区域。', '照明并不是越亮越好。向下照射、按需开启和避免眩光，能在安全与节能之间取得更好平衡。', '设计“友好夜间照明卡”：光源方向、开灯时段、避免眩光的方法和预期效果。', '减少不必要光污染的做法是？', '让光向下照射并按需开启。', '把所有灯永久调到最亮。', '用强光直射邻居窗户。'))
                }.width('100%')
                Row({ space: 8 }) {
                  Button('数据图表').fontSize(13).fontColor('#245B9A').backgroundColor('#EEF7FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('数据图表：让数字讲清楚故事', '科学方法 · 第 29 课', '学习根据问题选择表格、柱状图或折线图，并保留数据来源。', '表格适合查找精确数值，柱状图适合比较类别，折线图适合观察随时间的变化趋势。', '把一周温度或用水量记录分别画成表格和折线图，比较哪一种更容易看出变化；数据不要求联网。', '图表可以突出趋势，也可能掩盖细节。坐标起点、单位、时间范围和数据来源都应写清楚。', '完成“数据表达选择卡”：写下一个问题，并选择最适合的图表类型和理由。', '想观察一周温度如何变化，通常更适合用？', '折线图。', '只写一个形容词。', '没有单位的随机图片。'))
                  Button('科学传播').fontSize(13).fontColor('#0F5A54').backgroundColor('#E8FAF7').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openLesson('科学传播：怎样判断一条科普信息', '科学方法 · 第 30 课', '学会区分事实、推测与观点，形成追溯来源和说明限制的习惯。', '可信科普会说明信息来源、证据类型和适用范围；不确定的内容应使用恰当措辞而不是夸大结论。', '选择一篇公开科普图文，标出其中的事实句、推测句和需要核对来源的句子；不传播未经核实的说法。', '科学传播的价值不只是“讲得有趣”，还要让读者知道证据从哪里来、哪些地方仍有不确定性。', '制作“科普信息核对卡”：来源、作者、证据、限制、我还要查证的问题。', '看到“研究证明所有人都必须这样做”时，第一步更合适的是？', '核对研究来源、样本和适用范围。', '立刻转发给所有人。', '只因标题醒目就相信。'))
                }.width('100%')
              }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 6 }) {
                Text('课程地图').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text('30 节课程覆盖能源、材料、生命、天气、地球科学、健康、防灾、数据素养与科学方法。每个主题都有约 400 字精读正文、场景任务、控制变量练习和三道独立命题小测。').fontSize(14).fontColor('#59657A').lineHeight(21)
              }.width('100%').padding(16).backgroundColor('#F7F9FC').borderRadius(18)
            }
          }

          if (this.section === 6) {
            Column({ space: 14 }) {
              Button('← 返回课程与学习路线').fontSize(14).fontColor('#3167D8').backgroundColor('#EAF1FF').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.navigateTo(0))
              Text('连续学习路线 · ' + this.routeId + ' / 12').fontSize(14).fontColor('#3167D8').fontWeight(FontWeight.Medium).width('100%').textAlign(TextAlign.Start)
              Text(this.routeTitle()).fontSize(25).fontWeight(FontWeight.Bold).fontColor('#172033').lineHeight(33).width('100%').textAlign(TextAlign.Start)
              Text('目标：' + this.routeGoal()).fontSize(15).fontColor('#4B5563').lineHeight(23).width('100%').textAlign(TextAlign.Start)

              Column({ space: 8 }) {
                Text('选择路线').fontSize(16).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Row({ space: 6 }) {
                  Button('能源').fontSize(12).fontColor(this.routeId === 1 ? '#FFFFFF' : '#1E3F75').backgroundColor(this.routeId === 1 ? '#3167D8' : '#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openRoute(1))
                  Button('天气').fontSize(12).fontColor(this.routeId === 2 ? '#FFFFFF' : '#245B9A').backgroundColor(this.routeId === 2 ? '#3167D8' : '#EEF7FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openRoute(2))
                  Button('植物').fontSize(12).fontColor(this.routeId === 3 ? '#FFFFFF' : '#17613B').backgroundColor(this.routeId === 3 ? '#17824B' : '#EEF9F1').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openRoute(3))
                  Button('材料').fontSize(12).fontColor(this.routeId === 4 ? '#FFFFFF' : '#5B21B6').backgroundColor(this.routeId === 4 ? '#7C3AED' : '#F3EEFF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openRoute(4))
                }.width('100%')
                Row({ space: 6 }) {
                  Button('运动').fontSize(12).fontColor(this.routeId === 5 ? '#FFFFFF' : '#9A3412').backgroundColor(this.routeId === 5 ? '#C2410C' : '#FFF0E8').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openRoute(5))
                  Button('食品').fontSize(12).fontColor(this.routeId === 6 ? '#FFFFFF' : '#17613B').backgroundColor(this.routeId === 6 ? '#17824B' : '#EEF9F1').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openRoute(6))
                  Button('防灾').fontSize(12).fontColor(this.routeId === 7 ? '#FFFFFF' : '#9A3412').backgroundColor(this.routeId === 7 ? '#C2410C' : '#FFF0E8').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openRoute(7))
                  Button('核验').fontSize(12).fontColor(this.routeId === 8 ? '#FFFFFF' : '#0F5A54').backgroundColor(this.routeId === 8 ? '#0F766E' : '#E8FAF7').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openRoute(8))
                }.width('100%')
                Row({ space: 6 }) {
                  Button('光环境').fontSize(12).fontColor(this.routeId === 9 ? '#FFFFFF' : '#5B21B6').backgroundColor(this.routeId === 9 ? '#7C3AED' : '#F3EEFF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openRoute(9))
                  Button('节水').fontSize(12).fontColor(this.routeId === 10 ? '#FFFFFF' : '#245B9A').backgroundColor(this.routeId === 10 ? '#3167D8' : '#EEF7FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openRoute(10))
                  Button('声音').fontSize(12).fontColor(this.routeId === 11 ? '#FFFFFF' : '#0F5A54').backgroundColor(this.routeId === 11 ? '#0F766E' : '#E8FAF7').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openRoute(11))
                  Button('表达').fontSize(12).fontColor(this.routeId === 12 ? '#FFFFFF' : '#1E3F75').backgroundColor(this.routeId === 12 ? '#3167D8' : '#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openRoute(12))
                }.width('100%')
              }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 8 }) {
                Row({ space: 6 }) {
                  Button('1 观察问题').fontSize(13).fontColor(this.routeStep === 0 ? '#FFFFFF' : '#1E3F75').backgroundColor(this.routeStep === 0 ? '#3167D8' : '#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.routeStep = 0)
                  Button('2 比较证据').fontSize(13).fontColor(this.routeStep === 1 ? '#FFFFFF' : '#1E3F75').backgroundColor(this.routeStep === 1 ? '#3167D8' : '#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.routeStep = 1)
                  Button('3 行动成果').fontSize(13).fontColor(this.routeStep === 2 ? '#FFFFFF' : '#1E3F75').backgroundColor(this.routeStep === 2 ? '#3167D8' : '#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.routeStep = 2)
                }.width('100%')
                Text('进度：' + (this.isRouteStepComplete(0) ? '✓' : '○') + ' 问题  ' + (this.isRouteStepComplete(1) ? '✓' : '○') + ' 证据  ' + (this.isRouteStepComplete(2) ? '✓' : '○') + ' 成果').fontSize(13).fontColor('#59657A').width('100%').textAlign(TextAlign.Start)
              }.width('100%').padding(14).backgroundColor('#F7F9FC').borderRadius(16)

              if (this.routeStep === 0) {
                Column({ space: 10 }) {
                  Text('环节 1｜从真实问题开始').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                  Text(this.routeGoal()).fontSize(15).fontColor('#344158').lineHeight(23)
                  Text('本路线要收集的证据：' + this.routeEvidence()).fontSize(14).fontColor('#4B5563').lineHeight(22).padding(12).backgroundColor('#F7F9FC').borderRadius(12)
                  Text('实践边界：先观察和记录，不拆解设备、不进入危险区域；涉及安全、健康、防灾的行动始终以官方指引和成人或专业人员建议为准。').fontSize(13).fontColor('#8A5A1D').lineHeight(20).padding(12).backgroundColor('#FFF6E8').borderRadius(12)
                  Button(this.isRouteStepComplete(0) ? '✓ 已完成问题与证据清单' : '完成问题与证据清单').fontSize(14).fontColor('#FFFFFF').backgroundColor(this.isRouteStepComplete(0) ? '#17824B' : '#3167D8').borderRadius(12).width('100%').labelStyle({ maxLines: 3, overflow: TextOverflow.None }).height(56).padding({ left: 4, right: 4 }).onClick(() => this.completeRouteStep(0))
                }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)
              }

              if (this.routeStep === 1) {
                Column({ space: 10 }) {
                  Text('环节 2｜用样例练习比较').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                  Text(this.routeDataset()).fontSize(15).fontColor('#344158').lineHeight(23).padding(12).backgroundColor('#EEF4FF').borderRadius(12)
                  Text('比较提示：写清楚相同条件、不同条件、单位或时间范围。样例数据只用于学习方法，不能替代现场测量或专业判断。').fontSize(14).fontColor('#4B5563').lineHeight(22)
                  Button(this.isRouteStepComplete(1) ? '✓ 已完成数据比较' : '完成数据比较练习').fontSize(14).fontColor('#FFFFFF').backgroundColor(this.isRouteStepComplete(1) ? '#17824B' : '#3167D8').borderRadius(12).width('100%').labelStyle({ maxLines: 3, overflow: TextOverflow.None }).height(56).padding({ left: 4, right: 4 }).onClick(() => this.completeRouteStep(1))
                }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)
              }

              if (this.routeStep === 2) {
                Column({ space: 10 }) {
                  Text('环节 3｜形成可执行成果').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                  Text(this.routeDeliverable()).fontSize(15).fontColor('#344158').lineHeight(23).padding(12).backgroundColor('#EEF9F1').borderRadius(12)
                  TextInput({ text: this.routeDraft, placeholder: '写下你的成果：至少包含一条证据和一项可执行行动…' }).fontSize(14).fontColor('#172033').placeholderColor('#8C96A8').backgroundColor('#F7F9FC').border({ width: 1, color: '#D8E0EF', radius: 12 }).height(112).width('100%').onChange((value: string) => this.routeDraft = value)
                  Button(this.isRouteStepComplete(2) ? '✓ 已保存本路线成果' : '保存路线成果到学习档案').fontSize(14).fontColor('#FFFFFF').backgroundColor(this.isRouteStepComplete(2) ? '#17824B' : '#3167D8').borderRadius(12).width('100%').labelStyle({ maxLines: 3, overflow: TextOverflow.None }).height(56).padding({ left: 4, right: 4 }).onClick(() => {
                    if (this.routeDraft.trim().length < 12) {
                      this.routeFeedback = '请先写至少 12 个字的成果，包含一条证据或仍待核对的问题。'
                      return
                    }
                    this.completeRouteStep(2)
                  })
                }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)
              }
              Text(this.routeFeedback).fontSize(14).fontColor('#344158').lineHeight(21).padding(12).backgroundColor('#F7F9FC').borderRadius(12)
            }
          }

          if (this.section === 7) {
            Column({ space: 14 }) {
              Button('← 返回功能地图').fontSize(14).fontColor('#3167D8').backgroundColor('#EAF1FF').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).onClick(() => this.navigateTo(0))
              Text('离线科学计算台 · 输入 → 计算 → 保存').fontSize(14).fontColor('#0F766E').fontWeight(FontWeight.Medium).width('100%').textAlign(TextAlign.Start)
              Text(this.toolTitle()).fontSize(23).fontWeight(FontWeight.Bold).fontColor('#172033').lineHeight(31).width('100%').textAlign(TextAlign.Start)
              Text(this.toolPrompt()).fontSize(14).fontColor('#4B5563').lineHeight(22).width('100%').textAlign(TextAlign.Start)
              Text('下面每个数值都由你自己填写，结果由应用即时计算生成，不是预置文案；计算全程离线，输入不会上传。').fontSize(13).fontColor('#17613B').lineHeight(20).padding(12).backgroundColor('#EEF9F1').borderRadius(12).width('100%')
              Column({ space: 8 }) {
                Row({ space: 8 }) {
                  this.toolTab('能源账本', 1)
                  this.toolTab('天气决策', 2)
                }.width('100%')
                Row({ space: 8 }) {
                  this.toolTab('标签换算', 3)
                  this.toolTab('证据核验', 4)
                }.width('100%')
              }.width('100%')

              if (this.toolId === 1) {
                Column({ space: 10 }) {
                  Text('① 输入用电条件，估算耗电与费用').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                  Text('设备额定功率（W）').fontSize(14).fontColor('#42536E').width('100%').textAlign(TextAlign.Start)
                  TextInput({ text: this.energyPower, placeholder: '例如 40' }).fontSize(15).fontColor('#172033').backgroundColor('#F7F9FC').border({ width: 1, color: '#D8E0EF', radius: 12 }).height(48).width('100%').onChange((v: string) => { this.energyPower = v })
                  Text('每天使用时长（小时）').fontSize(14).fontColor('#42536E').width('100%').textAlign(TextAlign.Start)
                  TextInput({ text: this.energyHours, placeholder: '例如 8' }).fontSize(15).fontColor('#172033').backgroundColor('#F7F9FC').border({ width: 1, color: '#D8E0EF', radius: 12 }).height(48).width('100%').onChange((v: string) => { this.energyHours = v })
                  Text('电价（元/度）').fontSize(14).fontColor('#42536E').width('100%').textAlign(TextAlign.Start)
                  TextInput({ text: this.energyPrice, placeholder: '例如 0.60' }).fontSize(15).fontColor('#172033').backgroundColor('#F7F9FC').border({ width: 1, color: '#D8E0EF', radius: 12 }).height(48).width('100%').onChange((v: string) => { this.energyPrice = v })
                  Button('计算并保存到本机档案').fontSize(16).fontColor('#FFFFFF').backgroundColor('#3167D8').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.computeEnergy())
                }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)
              }

              if (this.toolId === 2) {
                Column({ space: 10 }) {
                  Text('② 输入天气条件，生成出行准备清单').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                  Text('气温（℃）').fontSize(14).fontColor('#42536E').width('100%').textAlign(TextAlign.Start)
                  TextInput({ text: this.weatherTemp, placeholder: '例如 19' }).fontSize(15).fontColor('#172033').backgroundColor('#F7F9FC').border({ width: 1, color: '#D8E0EF', radius: 12 }).height(48).width('100%').onChange((v: string) => { this.weatherTemp = v })
                  Text('风力（级）').fontSize(14).fontColor('#42536E').width('100%').textAlign(TextAlign.Start)
                  TextInput({ text: this.weatherWind, placeholder: '例如 4' }).fontSize(15).fontColor('#172033').backgroundColor('#F7F9FC').border({ width: 1, color: '#D8E0EF', radius: 12 }).height(48).width('100%').onChange((v: string) => { this.weatherWind = v })
                  Row({ space: 8 }) {
                  Button(this.weatherRain ? '有降雨 ✓' : '无降雨').fontSize(13).fontColor('#1E3F75').backgroundColor('#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => { this.weatherRain = !this.weatherRain })
                  Button(this.weatherAlert ? '有官方预警 ✓' : '无官方预警').fontSize(13).fontColor('#1E3F75').backgroundColor('#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => { this.weatherAlert = !this.weatherAlert })
                  }.width('100%')
                  Button('计算并保存到本机档案').fontSize(16).fontColor('#FFFFFF').backgroundColor('#3167D8').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.computeWeather())
                }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)
              }

              if (this.toolId === 3) {
                Column({ space: 10 }) {
                  Text('③ 输入两种食品标签，换算到同一份量').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                  Text('食品 A：每 100 g 钠含量（mg）').fontSize(14).fontColor('#42536E').width('100%').textAlign(TextAlign.Start)
                  TextInput({ text: this.labelA100, placeholder: '例如 400' }).fontSize(15).fontColor('#172033').backgroundColor('#F7F9FC').border({ width: 1, color: '#D8E0EF', radius: 12 }).height(48).width('100%').onChange((v: string) => { this.labelA100 = v })
                  Text('食品 A：实际食用量（g）').fontSize(14).fontColor('#42536E').width('100%').textAlign(TextAlign.Start)
                  TextInput({ text: this.labelAGram, placeholder: '例如 30' }).fontSize(15).fontColor('#172033').backgroundColor('#F7F9FC').border({ width: 1, color: '#D8E0EF', radius: 12 }).height(48).width('100%').onChange((v: string) => { this.labelAGram = v })
                  Text('食品 B：每 100 g 钠含量（mg）').fontSize(14).fontColor('#42536E').width('100%').textAlign(TextAlign.Start)
                  TextInput({ text: this.labelB100, placeholder: '例如 530' }).fontSize(15).fontColor('#172033').backgroundColor('#F7F9FC').border({ width: 1, color: '#D8E0EF', radius: 12 }).height(48).width('100%').onChange((v: string) => { this.labelB100 = v })
                  Text('食品 B：实际食用量（g）').fontSize(14).fontColor('#42536E').width('100%').textAlign(TextAlign.Start)
                  TextInput({ text: this.labelBGram, placeholder: '例如 45' }).fontSize(15).fontColor('#172033').backgroundColor('#F7F9FC').border({ width: 1, color: '#D8E0EF', radius: 12 }).height(48).width('100%').onChange((v: string) => { this.labelBGram = v })
                  Button('计算并保存到本机档案').fontSize(16).fontColor('#FFFFFF').backgroundColor('#3167D8').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.computeLabel())
                }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)
              }

              if (this.toolId === 4) {
                Column({ space: 10 }) {
                  Text('④ 勾选信息要素，得到可靠度评分').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                  Text('这条信息具备哪些要素？逐项勾选后计算。').fontSize(14).fontColor('#42536E').width('100%').textAlign(TextAlign.Start)
                  Row({ space: 8 }) {
                  Button(this.evidenceAuthor ? '有作者 ✓' : '缺作者').fontSize(13).fontColor('#1E3F75').backgroundColor('#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => { this.evidenceAuthor = !this.evidenceAuthor })
                  Button(this.evidenceSource ? '有原始来源 ✓' : '缺原始来源').fontSize(13).fontColor('#1E3F75').backgroundColor('#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => { this.evidenceSource = !this.evidenceSource })
                  }.width('100%')
                  Row({ space: 8 }) {
                  Button(this.evidenceSample ? '有样本数据 ✓' : '缺样本数据').fontSize(13).fontColor('#1E3F75').backgroundColor('#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => { this.evidenceSample = !this.evidenceSample })
                  Button(this.evidenceLimit ? '有适用边界 ✓' : '缺适用边界').fontSize(13).fontColor('#1E3F75').backgroundColor('#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => { this.evidenceLimit = !this.evidenceLimit })
                  }.width('100%')
                  Button('计算并保存到本机档案').fontSize(16).fontColor('#FFFFFF').backgroundColor('#3167D8').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.computeEvidence())
                }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)
              }

              Column({ space: 8 }) {
                Text('计算结果 · 已写入本机档案').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text(this.calcResult).fontSize(15).fontColor('#172033').lineHeight(24).width('100%').textAlign(TextAlign.Start)
              }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)
              Row({ space: 8 }) {
                Button('把结果记成观察').fontSize(14).fontColor('#1E3F75').backgroundColor('#EAF1FF').borderRadius(12).layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.navigateTo(3))
                Button('查看台账与报告').fontSize(14).fontColor('#0F5A54').backgroundColor('#E8FAF7').borderRadius(12).layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.navigateTo(9))
              }.width('100%')
              Text('本机已保存 ' + this.calcCount + ' 条计算成果。可在「档案」查看学习活动与成果统计；删除应用即可清除。').fontSize(13).fontColor('#17613B').lineHeight(20).padding(12).backgroundColor('#EEF9F1').borderRadius(12).width('100%')
              Text('适用边界：所有工具为离线课堂练习，结果不替代电表读数、气象预警、医疗营养建议或专业信息核验。').fontSize(13).fontColor('#9A3412').lineHeight(20).padding(12).backgroundColor('#FFF0E8').borderRadius(12).width('100%')
            }
          }


          if (this.section === 9) {
            Column({ space: 14 }) {
              Button('← 返回工作台').fontSize(14).fontColor('#3167D8').backgroundColor('#EAF1FF').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.navigateTo(0))
              Text('计算台账与学习报告').fontSize(23).fontWeight(FontWeight.Bold).fontColor('#172033').lineHeight(31).width('100%').textAlign(TextAlign.Start)
              Text('每次计算的输入、结果与顺序号都会留在本机。可以按工具筛选、对比最近 7 次趋势，并把计算记录、观察与学习进度汇总成一份可复查的学习报告。').fontSize(14).fontColor('#4B5563').lineHeight(22).width('100%').textAlign(TextAlign.Start)

              Column({ space: 10 }) {
                Text('① 本机学习报告').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text(this.reportFeedback).fontSize(13).fontColor('#42536E').lineHeight(20).width('100%').textAlign(TextAlign.Start)
                Button('生成 / 更新学习报告').fontSize(16).fontColor('#FFFFFF').backgroundColor('#3167D8').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(50).padding({ left: 4, right: 4 }).onClick(() => this.buildReport())
                if (this.reportText.length > 0) {
                  Text(this.reportText).fontSize(13).fontColor('#172033').lineHeight(22).width('100%').textAlign(TextAlign.Start).padding(14).backgroundColor('#F7F9FC').borderRadius(12)
                }
              }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)

              if (this.trendRows().length > 0) {
                Column({ space: 8 }) {
                  Text('② 最近 7 次「' + this.toolShortName(this.toolId) + '」对比（' + this.metricUnit() + '）').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                  Text('切换「计算台」里的工具后回到本页，即可查看该工具的记录趋势。柱高按同组最大值归一化，仅用于自己比较。').fontSize(12).fontColor('#59657A').lineHeight(19).width('100%').textAlign(TextAlign.Start)
                  Row({ space: 6 }) {
                    ForEach(this.trendRows(), (row: string) => {
                      Column() {
                        Text(this.field(row, 4)).fontSize(10).fontColor('#3167D8').textAlign(TextAlign.Center).width('100%')
                        Column().width('100%').height(this.barHeight(row)).backgroundColor('#3167D8').borderRadius(4)
                        Text('#' + this.field(row, 3)).fontSize(10).fontColor('#59657A').textAlign(TextAlign.Center).width('100%')
                      }.layoutWeight(1).height(108).justifyContent(FlexAlign.End)
                    }, (row: string) => row)
                  }.width('100%').padding({ top: 8 }).backgroundColor('#F7F9FC').borderRadius(12)
                }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)
              }

              Column({ space: 8 }) {
                Text('③ 计算台账（最近 20 条）').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Row({ space: 6 }) {
                  Button('全部').fontSize(13).fontColor(this.historyFilter === 0 ? '#FFFFFF' : '#1E3F75').backgroundColor(this.historyFilter === 0 ? '#3167D8' : '#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(46).padding({ left: 4, right: 4 }).onClick(() => { this.historyFilter = 0 })
                  Button('能源账本').fontSize(13).fontColor(this.historyFilter === 1 ? '#FFFFFF' : '#1E3F75').backgroundColor(this.historyFilter === 1 ? '#3167D8' : '#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(46).padding({ left: 4, right: 4 }).onClick(() => { this.historyFilter = 1 })
                  Button('天气决策').fontSize(13).fontColor(this.historyFilter === 2 ? '#FFFFFF' : '#1E3F75').backgroundColor(this.historyFilter === 2 ? '#3167D8' : '#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(46).padding({ left: 4, right: 4 }).onClick(() => { this.historyFilter = 2 })
                }.width('100%')
                Row({ space: 6 }) {
                  Button('标签换算').fontSize(13).fontColor(this.historyFilter === 3 ? '#FFFFFF' : '#1E3F75').backgroundColor(this.historyFilter === 3 ? '#3167D8' : '#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(46).padding({ left: 4, right: 4 }).onClick(() => { this.historyFilter = 3 })
                  Button('证据核验').fontSize(13).fontColor(this.historyFilter === 4 ? '#FFFFFF' : '#1E3F75').backgroundColor(this.historyFilter === 4 ? '#3167D8' : '#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(46).padding({ left: 4, right: 4 }).onClick(() => { this.historyFilter = 4 })
                }.width('100%')
                if (this.historyRows().length === 0) {
                  Text('当前筛选下暂无记录。去「计算台」输入自己的数值完成一次计算，记录会自动出现在这里。').fontSize(13).fontColor('#59657A').lineHeight(20).width('100%').textAlign(TextAlign.Start).padding(14).backgroundColor('#F7F9FC').borderRadius(12)
                } else {
                  ForEach(this.historyRows(), (row: string) => {
                    Column({ space: 4 }) {
                      Text('#' + this.field(row, 3) + ' · ' + this.field(row, 0)).fontSize(15).fontWeight(FontWeight.Medium).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                      Text('输入：' + this.field(row, 1)).fontSize(12).fontColor('#42536E').lineHeight(19).width('100%').textAlign(TextAlign.Start)
                      Text('结果：' + this.field(row, 2)).fontSize(12).fontColor('#42536E').lineHeight(19).width('100%').textAlign(TextAlign.Start)
                    }.width('100%').padding(14).backgroundColor('#F7F9FC').borderRadius(12)
                  }, (row: string) => row)
                }
              }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)

              Button('清空本机台账').fontSize(14).fontColor('#9A3412').backgroundColor('#FFF0E8').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.clearHistory())
              Text('台账、趋势图与学习报告全部在当前设备生成和保存，不登录、不联网、不上传；删除应用即可清除。').fontSize(13).fontColor('#17613B').lineHeight(20).padding(12).backgroundColor('#EEF9F1').borderRadius(12).width('100%')
            }
          }

          if (this.section === 5) {
            Column({ space: 14 }) {
              Button('← 返回项目课程库').fontSize(14).fontColor('#3167D8').backgroundColor('#EAF1FF').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.navigateTo(0))
              Text('项目 ' + this.projectId + ' / 8 · 真实场景学习').fontSize(14).fontColor('#7C3AED').fontWeight(FontWeight.Medium).width('100%').textAlign(TextAlign.Start)
              Text(this.projectTitle()).fontSize(25).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
              Text(this.projectTagline()).fontSize(15).fontColor('#4B5563').lineHeight(23).width('100%').textAlign(TextAlign.Start)

              Column({ space: 8 }) {
                Row({ space: 6 }) {
                  Button('1 问题与证据').fontSize(13).fontColor(this.projectStep === 0 ? '#FFFFFF' : '#1E3F75').backgroundColor(this.projectStep === 0 ? '#3167D8' : '#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.projectStep = 0)
                  Button('2 数据工作台').fontSize(13).fontColor(this.projectStep === 1 ? '#FFFFFF' : '#1E3F75').backgroundColor(this.projectStep === 1 ? '#3167D8' : '#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.projectStep = 1)
                  Button('3 成果与核验').fontSize(13).fontColor(this.projectStep === 2 ? '#FFFFFF' : '#1E3F75').backgroundColor(this.projectStep === 2 ? '#3167D8' : '#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.projectStep = 2)
                }.width('100%')
                Text('进度：' + (this.isProjectStepComplete(0) ? '✓' : '○') + ' 证据  ' + (this.isProjectStepComplete(1) ? '✓' : '○') + ' 数据  ' + (this.isProjectStepComplete(2) ? '✓' : '○') + ' 成果').fontSize(13).fontColor('#59657A').width('100%').textAlign(TextAlign.Start)
              }.width('100%').padding(14).backgroundColor('#F7F9FC').borderRadius(16)

              if (this.projectStep === 0) {
                Column({ space: 10 }) {
                  Text('研究问题').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                  Text(this.projectQuestion()).fontSize(16).fontColor('#344158').lineHeight(24)
                  Text('开始前需要的证据').fontSize(15).fontWeight(FontWeight.Medium).fontColor('#3167D8')
                  Text(this.projectEvidence()).fontSize(14).fontColor('#4B5563').lineHeight(22)
                  Text('探究边界：先使用应用内离线示例数据或安全的日常观察；不拆解电器、电池和未知物品，不进行高温、高压或危险操作。').fontSize(13).fontColor('#8A5A1D').lineHeight(20).padding(11).backgroundColor('#FFF6E8').borderRadius(12)
                  Button(this.isProjectStepComplete(0) ? '✓ 已完成证据准备' : '完成证据准备').fontSize(15).fontColor('#FFFFFF').backgroundColor(this.isProjectStepComplete(0) ? '#17824B' : '#3167D8').borderRadius(12).width('100%').labelStyle({ maxLines: 3, overflow: TextOverflow.None }).height(56).padding({ left: 4, right: 4 }).onClick(() => this.completeProjectStep(0))
                }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)
              }

              if (this.projectStep === 1) {
                Column({ space: 10 }) {
                  Text('离线数据工作台').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                  Text('以下数据为本项目独立配置的学习样例。请先读数据，再解释“在这些条件下能说明什么”，不要把相关性直接当作因果。').fontSize(14).fontColor('#4B5563').lineHeight(21)
                  Text(this.projectDataset()).fontSize(15).fontColor('#344158').lineHeight(23).padding(14).backgroundColor('#EEF4FF').borderRadius(12)
                  Text(this.projectInsight()).fontSize(14).fontColor('#17613B').lineHeight(21).padding(12).backgroundColor('#EEF9F1').borderRadius(12)
                  Button(this.isProjectStepComplete(1) ? '✓ 已完成数据解读' : '完成数据解读').fontSize(15).fontColor('#FFFFFF').backgroundColor(this.isProjectStepComplete(1) ? '#17824B' : '#3167D8').borderRadius(12).width('100%').labelStyle({ maxLines: 3, overflow: TextOverflow.None }).height(56).padding({ left: 4, right: 4 }).onClick(() => this.completeProjectStep(1))
                }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)
              }

              if (this.projectStep === 2) {
                Column({ space: 10 }) {
                  Text('成果与知识核验').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                  Text(this.projectDeliverable()).fontSize(15).fontColor('#344158').lineHeight(23)
                  TextInput({ placeholder: '写下你的证据、结论和仍需验证的问题（至少 12 个字）', text: this.projectDraft })
                    .fontSize(14).fontColor('#172033').placeholderColor('#526072').caretColor('#3167D8').width('100%').height(96).backgroundColor('#FFFFFF').border({ width: 1, color: '#8AA4D5' }).borderRadius(12)
                    .onChange((value: string) => this.projectDraft = value)
                  Text('核验题：' + this.projectQuiz()).fontSize(15).fontWeight(FontWeight.Medium).fontColor('#172033').lineHeight(22)
                  Button(this.projectCorrect()).fontSize(14).fontColor('#1E3F75').backgroundColor('#EAF1FF').borderRadius(12).width('100%').labelStyle({ maxLines: 3, overflow: TextOverflow.None }).height(56).padding({ left: 4, right: 4 }).onClick(() => this.projectFeedback = '回答正确。把判断建立在可追溯的证据上，才是这个项目的核心能力。')
                  Button('只凭一次印象或标题作出结论。').fontSize(14).fontColor('#344158').backgroundColor('#F5F7FB').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.projectFeedback = '这不是可靠的科学判断。请回到数据、条件与来源，补充可以复查的依据。')
                  Button(this.isProjectStepComplete(2) ? '✓ 项目成果已保存' : '保存成果并完成项目').fontSize(15).fontColor('#FFFFFF').backgroundColor(this.isProjectStepComplete(2) ? '#17824B' : '#3167D8').borderRadius(12).width('100%').labelStyle({ maxLines: 3, overflow: TextOverflow.None }).height(56).padding({ left: 4, right: 4 }).onClick(() => {
                    if (this.projectDraft.trim().length < 12) {
                      this.projectFeedback = '请先写至少 12 个字的项目成果，包含一条证据或仍待验证的问题。'
                      return
                    }
                    this.completeProjectStep(2)
                  })
                }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)
              }

              Text(this.projectFeedback).fontSize(14).fontColor('#344158').lineHeight(21).padding(12).backgroundColor('#F7F9FC').borderRadius(12)
              Column({ space: 8 }) {
                Text('项目完成后可以做什么？').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text('1. 回到“课程”补充相关专题知识；2. 在“探索”把样例变成自己的安全观察；3. 在“复习”做跨学科挑战；4. 在“档案”查看长期保存在本机的学习轨迹。').fontSize(14).fontColor('#4B5563').lineHeight(22)
              }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)
            }
          }

          if (this.section === 1) {
            Column({ space: 14 }) {
              Text(this.lessonCategory).fontSize(14).fontColor('#3167D8').fontWeight(FontWeight.Medium).width('100%').textAlign(TextAlign.Start)
              Text(this.lessonTitle).fontSize(24).fontWeight(FontWeight.Bold).fontColor('#172033').lineHeight(32).width('100%').textAlign(TextAlign.Start)
              Text('学习目标：' + this.lessonGoal).fontSize(15).fontColor('#4B5563').lineHeight(22).width('100%').textAlign(TextAlign.Start)

              Column({ space: 8 }) {
                Row() {
                  Text('本课学习路径').fontSize(16).fontWeight(FontWeight.Bold).fontColor('#172033').layoutWeight(1)
                  Text(this.isCurrentLessonComplete() ? '已完成' : '进行中').fontSize(13).fontWeight(FontWeight.Medium).fontColor(this.isCurrentLessonComplete() ? '#17613B' : '#1E3F75').padding({ left: 10, right: 10, top: 5, bottom: 5 }).backgroundColor(this.isCurrentLessonComplete() ? '#DDF6E6' : '#EAF1FF').borderRadius(12)
                }.width('100%')
                Text('完成精读正文、核心概念、变量探究、三道独立小测和随堂笔记后，将本课加入本机学习路径。当前总进度：' + this.completedLessonTotal() + '/30。').fontSize(14).fontColor('#42536E').lineHeight(21)
                Button(this.isCurrentLessonComplete() ? '已加入学习路径' : '完成本课并加入学习路径').fontSize(14).fontColor('#FFFFFF').backgroundColor(this.isCurrentLessonComplete() ? '#17824B' : '#3167D8').borderRadius(12).width('100%').labelStyle({ maxLines: 3, overflow: TextOverflow.None }).height(56).padding({ left: 4, right: 4 }).onClick(() => this.completeCurrentLesson())
              }.width('100%').padding(16).backgroundColor('#F0F6FF').borderRadius(18)

              Column({ space: 8 }) {
                Text('本课单元地图').fontSize(16).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text('单元 1｜现象与问题：' + this.observationTask + '\n单元 2｜核心原理：' + this.lessonConcept + '\n单元 3｜证据练习：用本课的专属变量、控制条件和离线示例数据完成解释。\n单元 4｜生活应用：把结论转化为一条安全、可执行的场景任务。').fontSize(14).fontColor('#42536E').lineHeight(22).width('100%').textAlign(TextAlign.Start)
              }.width('100%').padding(16).backgroundColor('#F7F9FC').borderRadius(18)

              Column({ space: 8 }) {
                Text('01 · 核心概念').fontSize(16).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text(this.lessonConcept).fontSize(16).fontColor('#42536E').lineHeight(24)
                Text('提示：科学解释需要同时说明“发生了什么”和“为什么会发生”。').fontSize(13).fontColor('#3167D8').lineHeight(20)
              }.width('100%').padding(18).backgroundColor('#EAF1FF').borderRadius(18)

              Column({ space: 8 }) {
                Row() {
                  Text('02 · 精读正文').fontSize(16).fontWeight(FontWeight.Bold).fontColor('#172033').layoutWeight(1)
                  Text('共 ' + this.lessonBodyParagraphs.join('').length + ' 字 · ' + this.lessonBodyParagraphs.length + ' 段').fontSize(12).fontWeight(FontWeight.Medium).fontColor('#3167D8').padding({ left: 9, right: 9, top: 4, bottom: 4 }).backgroundColor('#EAF1FF').borderRadius(10)
                }.width('100%')
                ForEach(this.lessonBodyParagraphs, (paragraph: string) => {
                  Text(paragraph).fontSize(15).fontColor('#4B5563').lineHeight(23).width('100%').textAlign(TextAlign.Start)
                }, (paragraph: string, index: number) => index.toString())
                Text('阅读提示：' + this.lessonReading).fontSize(13).fontColor('#6B7280').lineHeight(20).padding(10).backgroundColor('#F7F9FC').borderRadius(10)
                Text('带着问题读：这节课中有哪些“条件—变化—结果”的因果链？哪些结论还需要更多证据？').fontSize(13).fontColor('#6B7280').lineHeight(20)
              }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 8 }) {
                Text('03 · 生活观察任务').fontSize(16).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text(this.observationTask).fontSize(15).fontColor('#4B5563').lineHeight(22)
                Text('记录方法：写下时间、地点、看到的现象；不要凭一次观察直接下结论。').fontSize(13).fontColor('#6B7280').lineHeight(20)
                Button('完成观察并写入科学笔记').fontSize(14).fontColor('#1E3F75').backgroundColor('#EAF1FF').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.completeMission('生活观察任务'))
              }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 10 }) {
                Row() {
                  Text('04 · 变量探究学习').fontSize(16).fontWeight(FontWeight.Bold).fontColor('#172033').layoutWeight(1)
                  Text(this.isCurrentCourseLabComplete() ? '已完成' : '待完成').fontSize(12).fontWeight(FontWeight.Medium).fontColor(this.isCurrentCourseLabComplete() ? '#17613B' : '#1E3F75').padding({ left: 9, right: 9, top: 4, bottom: 4 }).backgroundColor(this.isCurrentCourseLabComplete() ? '#DDF6E6' : '#EAF1FF').borderRadius(10)
                }.width('100%')
                Text('本课研究问题：' + this.experimentScenario()).fontSize(15).fontColor('#344158').lineHeight(23)
                Column({ space: 5 }) {
                  Text(this.labVariable()).fontSize(14).fontWeight(FontWeight.Medium).fontColor('#3167D8').lineHeight(21)
                  Text(this.labControl()).fontSize(14).fontColor('#4B5563').lineHeight(21)
                  Text('学习方式：本页展示的是离线示例数据，用于练习研究设计与证据解释，不替代危险或专业实验。').fontSize(13).fontColor('#59657A').lineHeight(20)
                }.width('100%').padding(12).backgroundColor('#F0F6FF').borderRadius(12)
                Button(this.isCurrentCourseLabComplete() ? '查看本课示例数据' : '运行本课示例数据').fontSize(16).fontWeight(FontWeight.Medium).fontColor('#FFFFFF').backgroundColor(this.isCurrentCourseLabComplete() ? '#17824B' : '#3167D8').borderRadius(14).width('100%').labelStyle({ maxLines: 3, overflow: TextOverflow.None }).height(56).padding({ left: 4, right: 4 }).onClick(() => this.completeCourseLab())
                if (this.isCurrentCourseLabComplete()) {
                  Column({ space: 7 }) {
                    Text('数据台').fontSize(14).fontWeight(FontWeight.Bold).fontColor('#172033')
                    Text(this.labData()).fontSize(14).fontColor('#344158').lineHeight(21)
                    Text('本课结论：' + this.labConclusion()).fontSize(14).fontColor('#17613B').lineHeight(21)
                  }.width('100%').padding(12).backgroundColor('#EEF9F1').borderRadius(12)
                }
                Text(this.labFeedback).fontSize(13).fontColor('#59657A').lineHeight(20).padding(10).backgroundColor('#F7F9FC').borderRadius(10)
                Text('安全提醒：涉及用电、加热、化学品或锋利工具的真实操作，必须由成人或专业人员指导。本应用不提供危险实验操作步骤。').fontSize(12).fontColor('#8A5A1D').lineHeight(19).padding(10).backgroundColor('#FFF6E8').borderRadius(10)
              }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 10 }) {
                Text('05 · 真实场景任务').fontSize(16).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text(this.challengePrompt).fontSize(15).fontColor('#4B5563').lineHeight(22)
                Text('提交前自查：任务是否包含“场景、一个可比较条件、记录方式和安全边界”？').fontSize(13).fontColor('#59657A').lineHeight(20).padding(10).backgroundColor('#F7F9FC').borderRadius(10)
                Button('完成场景任务并写入科学笔记').fontSize(14).fontColor('#17613B').backgroundColor('#EEF9F1').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.completeMission('本课真实场景任务'))
              }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 10 }) {
                Text('06 · 随堂科学笔记').fontSize(16).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text('写下一条证据、一处疑问或一个准备验证的想法。笔记只保存在当前设备本地。').fontSize(14).fontColor('#4B5563').lineHeight(21)
                TextInput({ placeholder: '例如：我发现“条件相同”比“结果好看”更重要，因为……', text: this.lessonNoteDraft })
                  .fontSize(14).fontColor('#172033').placeholderColor('#526072').caretColor('#3167D8').width('100%').height(92).backgroundColor('#FFFFFF').border({ width: 1, color: '#8AA4D5' }).borderRadius(12)
                  .onChange((value: string) => this.lessonNoteDraft = value)
                Button('保存随堂笔记').fontSize(14).fontColor('#FFFFFF').backgroundColor('#3167D8').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.saveLessonNote())
                if (this.lastLessonNoteTitle === this.lessonTitle && this.lastLessonNote.length > 0) {
                  Text('已保存：' + this.lastLessonNote).fontSize(13).fontColor('#344158').lineHeight(20).padding(10).backgroundColor('#EEF4FF').borderRadius(10)
                }
              }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 12 }) {
                Row() {
                  Text('07 · 三维知识挑战').fontSize(16).fontWeight(FontWeight.Bold).fontColor('#172033').layoutWeight(1)
                  Text('概念 · 方法 · 场景').fontSize(12).fontColor('#7C3AED').padding({ left: 9, right: 9, top: 4, bottom: 4 }).backgroundColor('#F3EEFF').borderRadius(10)
                }.width('100%')
                Text('每门课程配置三道独立命题的测试题：概念理解、研究设计与真实场景，题干与全部选项均按课单独编写，不共用模板。完成后保存到本机学习档案，用于形成更完整的学习轨迹。').fontSize(14).fontColor('#59657A').lineHeight(21)

                Column({ space: 7 }) {
                  Text('挑战 A｜概念理解').fontSize(14).fontWeight(FontWeight.Medium).fontColor('#1E3F75')
                  Text(this.quizQuestion).fontSize(15).fontWeight(FontWeight.Medium).fontColor('#172033').lineHeight(22)
                  Button(this.isAssessmentComplete('概念理解') ? '✓ ' + this.quizCorrect : this.quizCorrect).fontSize(14).fontColor(this.isAssessmentComplete('概念理解') ? '#17613B' : '#1E3F75').backgroundColor(this.isAssessmentComplete('概念理解') ? '#DDF6E6' : '#EAF1FF').borderRadius(12).width('100%').labelStyle({ maxLines: 3, overflow: TextOverflow.None }).height(56).padding({ left: 4, right: 4 }).onClick(() => this.answerAssessment('概念理解', true, '概念判断正确。你已经把本课的关键原理与现象建立了联系。'))
                  Button(this.quizWrongA).fontSize(14).fontColor('#344158').backgroundColor('#F5F7FB').borderRadius(12).width('100%').labelStyle({ maxLines: 3, overflow: TextOverflow.None }).height(56).padding({ left: 4, right: 4 }).onClick(() => this.answerAssessment('概念理解', false, ''))
                  Button(this.quizWrongB).fontSize(14).fontColor('#344158').backgroundColor('#F5F7FB').borderRadius(12).width('100%').labelStyle({ maxLines: 3, overflow: TextOverflow.None }).height(56).padding({ left: 4, right: 4 }).onClick(() => this.answerAssessment('概念理解', false, ''))
                }.width('100%').padding(12).backgroundColor('#F7F9FC').borderRadius(12)

                Column({ space: 7 }) {
                  Text('挑战 B｜研究设计').fontSize(14).fontWeight(FontWeight.Medium).fontColor('#17613B')
                  Text(this.quizBQuestion).fontSize(15).fontWeight(FontWeight.Medium).fontColor('#172033').lineHeight(22)
                  Button(this.isAssessmentComplete('研究设计') ? '✓ ' + this.labControl() : this.labControl()).fontSize(14).fontColor(this.isAssessmentComplete('研究设计') ? '#17613B' : '#17613B').backgroundColor(this.isAssessmentComplete('研究设计') ? '#DDF6E6' : '#EEF9F1').borderRadius(12).width('100%').labelStyle({ maxLines: 3, overflow: TextOverflow.None }).height(56).padding({ left: 4, right: 4 }).onClick(() => this.answerAssessment('研究设计', true, '研究设计正确。控制条件可以帮助我们判断结果是否主要来自正在比较的变量。'))
                  Button(this.quizBWrongA).fontSize(14).fontColor('#344158').backgroundColor('#F5F7FB').borderRadius(12).width('100%').labelStyle({ maxLines: 3, overflow: TextOverflow.None }).height(56).padding({ left: 4, right: 4 }).onClick(() => this.answerAssessment('研究设计', false, ''))
                  Button(this.quizBWrongB).fontSize(14).fontColor('#344158').backgroundColor('#F5F7FB').borderRadius(12).width('100%').labelStyle({ maxLines: 3, overflow: TextOverflow.None }).height(56).padding({ left: 4, right: 4 }).onClick(() => this.answerAssessment('研究设计', false, ''))
                }.width('100%').padding(12).backgroundColor('#F7F9FC').borderRadius(12)

                Column({ space: 7 }) {
                  Text('挑战 C｜真实场景').fontSize(14).fontWeight(FontWeight.Medium).fontColor('#7A501E')
                  Text(this.quizCQuestion).fontSize(15).fontWeight(FontWeight.Medium).fontColor('#172033').lineHeight(22)
                  Button(this.isAssessmentComplete('真实场景') ? '✓ ' + this.observationTask : this.observationTask).fontSize(14).fontColor(this.isAssessmentComplete('真实场景') ? '#17613B' : '#7A501E').backgroundColor(this.isAssessmentComplete('真实场景') ? '#DDF6E6' : '#FFF6E8').borderRadius(12).width('100%').labelStyle({ maxLines: 3, overflow: TextOverflow.None }).height(56).padding({ left: 4, right: 4 }).onClick(() => this.answerAssessment('真实场景', true, '场景判断正确。安全、可执行且能留下记录的任务，才适合转化为科学学习。'))
                  Button(this.quizCWrongA).fontSize(14).fontColor('#344158').backgroundColor('#F5F7FB').borderRadius(12).width('100%').labelStyle({ maxLines: 3, overflow: TextOverflow.None }).height(56).padding({ left: 4, right: 4 }).onClick(() => this.answerAssessment('真实场景', false, ''))
                  Button(this.quizCWrongB).fontSize(14).fontColor('#344158').backgroundColor('#F5F7FB').borderRadius(12).width('100%').labelStyle({ maxLines: 3, overflow: TextOverflow.None }).height(56).padding({ left: 4, right: 4 }).onClick(() => this.answerAssessment('真实场景', false, ''))
                }.width('100%').padding(12).backgroundColor('#F7F9FC').borderRadius(12)

                Text(this.assessmentFeedback).fontSize(13).fontColor('#344158').lineHeight(20).padding(11).backgroundColor('#EEF4FF').borderRadius(10)
              }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 8 }) {
                Text('08 · 知识网络与迁移').fontSize(16).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text('核心原理：' + this.lessonConcept + '\n研究证据：' + this.labVariable() + '；' + this.labControl() + '\n生活迁移：' + this.challengePrompt + '\n下一步：完成这三类挑战后，把本课的方法带到“探索”页的真实观察中。').fontSize(14).fontColor('#42536E').lineHeight(22).width('100%').textAlign(TextAlign.Start)
                Text('学习提醒：当结果与预测不同，先检查条件、记录和误差来源；这比匆忙修改结论更接近科学方法。').fontSize(13).fontColor('#3167D8').lineHeight(20).padding(10).backgroundColor('#EAF1FF').borderRadius(10)
              }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)
            }
          }

          if (this.section === 4) {
            Column({ space: 14 }) {
              Text('跨学科复习中心').fontSize(22).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
              Text('这里不是重复课文：用不同主题之间的共同方法，完成推理、数据阅读、风险判断与信息核验。每项完成状态仅保存在当前设备。').fontSize(14).fontColor('#59657A').lineHeight(21).width('100%').textAlign(TextAlign.Start)

              Column({ space: 9 }) {
                Row() {
                  Text('30 课能力地图').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').layoutWeight(1)
                  Text('已完成 ' + this.completedLessonTotal() + ' 节').fontSize(13).fontColor('#3167D8')
                }.width('100%')
                Text('能量与技术 4 课 · 生命与健康 7 课 · 地球与环境 8 课 · 物质与力 5 课 · 科学方法与安全 6 课。每条路径都回到同一套能力：提出问题、控制条件、记录证据、谨慎解释与安全行动。').fontSize(14).fontColor('#4B5563').lineHeight(21)
                Row({ space: 8 }) {
                  Column({ space: 3 }) {
                    Text('观察').fontSize(14).fontWeight(FontWeight.Medium).fontColor('#1E3F75')
                    Text('描述现象，不抢先下结论').fontSize(12).fontColor('#59657A').lineHeight(18)
                  }.alignItems(HorizontalAlign.Start).layoutWeight(1).padding(12).backgroundColor('#EAF1FF').borderRadius(12)
                  Column({ space: 3 }) {
                    Text('比较').fontSize(14).fontWeight(FontWeight.Medium).fontColor('#17613B')
                    Text('一次只改变一个条件').fontSize(12).fontColor('#59657A').lineHeight(18)
                  }.alignItems(HorizontalAlign.Start).layoutWeight(1).padding(12).backgroundColor('#EEF9F1').borderRadius(12)
                  Column({ space: 3 }) {
                    Text('解释').fontSize(14).fontWeight(FontWeight.Medium).fontColor('#7A501E')
                    Text('结论能追溯到记录').fontSize(12).fontColor('#59657A').lineHeight(18)
                  }.alignItems(HorizontalAlign.Start).layoutWeight(1).padding(12).backgroundColor('#FFF6E8').borderRadius(12)
                }.width('100%')
              }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 10 }) {
                Text('跨课挑战 · 从事实到结论').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text('挑战 1｜能源与天气：同一块太阳能板上午与下午输出不同。先检查哪一组记录最有价值？').fontSize(14).fontColor('#4B5563').lineHeight(21)
                Button(this.isReviewComplete('能源天气') ? '✓ 已完成：记录朝向、时段、天气与遮挡' : '选择：记录朝向、时段、天气与遮挡').fontSize(14).fontColor(this.isReviewComplete('能源天气') ? '#17613B' : '#1E3F75').backgroundColor(this.isReviewComplete('能源天气') ? '#DDF6E6' : '#EAF1FF').borderRadius(12).width('100%').labelStyle({ maxLines: 3, overflow: TextOverflow.None }).height(56).padding({ left: 4, right: 4 }).onClick(() => this.completeReview('能源天气', '正确。不同输出可能同时受到太阳高度、云量、朝向和遮挡影响，应先把条件记录完整。'))
                Button('选择：只记录“今天比较亮”').fontSize(14).fontColor('#344158').backgroundColor('#F5F7FB').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.reviewFeedback = '这条描述太笼统。请补充可比较的时段、方向、天气或读数。')
              }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 10 }) {
                Text('跨课挑战 · 数据与图表').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text('挑战 2｜一周最高温为 20、22、25、24、21、19、20℃。若想看出升温和降温趋势，怎样呈现更合适？').fontSize(14).fontColor('#4B5563').lineHeight(21)
                Button(this.isReviewComplete('数据图表') ? '✓ 已完成：折线图，并标注日期与单位' : '选择：折线图，并标注日期与单位').fontSize(14).fontColor(this.isReviewComplete('数据图表') ? '#17613B' : '#1E3F75').backgroundColor(this.isReviewComplete('数据图表') ? '#DDF6E6' : '#EAF1FF').borderRadius(12).width('100%').labelStyle({ maxLines: 3, overflow: TextOverflow.None }).height(56).padding({ left: 4, right: 4 }).onClick(() => this.completeReview('数据图表', '正确。折线图可呈现连续日期中的变化趋势，日期和摄氏度单位让读者能复查含义。'))
                Button('选择：只写“忽冷忽热”').fontSize(14).fontColor('#344158').backgroundColor('#F5F7FB').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.reviewFeedback = '结论需要回到原始数据。先保留数字、单位和日期，再用图表辅助解释。')
              }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 10 }) {
                Text('跨课挑战 · 安全与行动').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text('挑战 3｜观察到插线板有多个设备、线缆发热或外皮破损，下一步应怎么做？').fontSize(14).fontColor('#4B5563').lineHeight(21)
                Button(this.isReviewComplete('安全行动') ? '✓ 已完成：停止使用并寻求成人或专业人员处理' : '选择：停止使用并寻求成人或专业人员处理').fontSize(14).fontColor(this.isReviewComplete('安全行动') ? '#17613B' : '#1E3F75').backgroundColor(this.isReviewComplete('安全行动') ? '#DDF6E6' : '#EAF1FF').borderRadius(12).width('100%').labelStyle({ maxLines: 3, overflow: TextOverflow.None }).height(56).padding({ left: 4, right: 4 }).onClick(() => this.completeReview('安全行动', '正确。风险场景不应由未成年人自行排查或拆装；记录现象并交由成人或专业人员处理。'))
                Button('选择：自行拆开检查线路').fontSize(14).fontColor('#344158').backgroundColor('#F5F7FB').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.reviewFeedback = '不建议这样做。涉及带电设备、过热或破损时，应停止使用并寻求专业帮助。')
              }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 10 }) {
                Text('跨课挑战 · 信息核验').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text('挑战 4｜看到“某种食品能让所有人立刻更健康”的短视频，怎样进行科学核验？').fontSize(14).fontColor('#4B5563').lineHeight(21)
                Button(this.isReviewComplete('信息核验') ? '✓ 已完成：核对来源、样本、限制和适用人群' : '选择：核对来源、样本、限制和适用人群').fontSize(14).fontColor(this.isReviewComplete('信息核验') ? '#17613B' : '#1E3F75').backgroundColor(this.isReviewComplete('信息核验') ? '#DDF6E6' : '#EAF1FF').borderRadius(12).width('100%').labelStyle({ maxLines: 3, overflow: TextOverflow.None }).height(56).padding({ left: 4, right: 4 }).onClick(() => this.completeReview('信息核验', '正确。科学结论需要知道证据来源、样本和适用范围；健康相关信息尤其不应被夸大或照搬。'))
                Button('选择：标题很吸引人，所以直接相信').fontSize(14).fontColor('#344158').backgroundColor('#F5F7FB').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.reviewFeedback = '标题不是证据。请寻找来源、样本、方法与限制，并注意它是否适用于当前情形。')
                Text(this.reviewFeedback).fontSize(13).fontColor('#344158').lineHeight(20).padding(10).backgroundColor('#F7F9FC').borderRadius(10)
              }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 9 }) {
                Text('离线科普阅读导航').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text('选择一个主题，获得一条本机可用的阅读方向与核验提示。它不联网、不推荐第三方内容，也不收集阅读行为。').fontSize(14).fontColor('#4B5563').lineHeight(21)
                Row({ space: 8 }) {
                  Button('能量').fontSize(13).fontColor(this.resourceTopic === '能量' ? '#FFFFFF' : '#1E3F75').backgroundColor(this.resourceTopic === '能量' ? '#3167D8' : '#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.resourceTopic = '能量')
                  Button('生命').fontSize(13).fontColor(this.resourceTopic === '生命' ? '#FFFFFF' : '#17613B').backgroundColor(this.resourceTopic === '生命' ? '#17824B' : '#EEF9F1').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.resourceTopic = '生命')
                  Button('地球').fontSize(13).fontColor(this.resourceTopic === '地球' ? '#FFFFFF' : '#7A501E').backgroundColor(this.resourceTopic === '地球' ? '#A55B19' : '#FFF6E8').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.resourceTopic = '地球')
                }.width('100%')
                Text(this.resourceTopic === '能量' ? '阅读线索：观察一种设备中的能量转换，画出输入、过程、输出；核验时区分“能量消失”与“能量转化”。' : this.resourceTopic === '生命' ? '阅读线索：从结构、条件、现象三方面描述植物或人体过程；核验时避免把单次观察解释成普遍规律。' : '阅读线索：连续记录天气、月相或夜空；核验时保留地点、日期、天气和观察方向。').fontSize(14).fontColor('#344158').lineHeight(21).padding(12).backgroundColor('#F7F9FC').borderRadius(12)
              }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)
            }
          }

          if (this.section === 3) {
            Column({ space: 14 }) {
              Text('科学探索工具').fontSize(22).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
              Text('把“看见了什么”整理成可比较的记录。记录仅保存在当前设备本地，不上传、不共享；重新打开应用后仍可继续查看和修改。').fontSize(14).fontColor('#59657A').lineHeight(21).width('100%').textAlign(TextAlign.Start)

              Column({ space: 10 }) {
                Text('观察记录卡').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text('建议按“时间｜地点｜现象｜可能原因”记录。先写事实，再写推测；不要把猜想当成结论。').fontSize(14).fontColor('#4B5563').lineHeight(21)
                TextInput({ placeholder: '例如：16:00 阳台，向阳叶片较舒展；可能与光照和蒸腾有关。', text: this.observationDraft })
                  .fontSize(14).fontColor('#172033').placeholderColor('#526072').caretColor('#3167D8').width('100%').height(96).backgroundColor('#FFFFFF').border({ width: 1, color: '#8AA4D5' }).borderRadius(12)
                  .onChange((value: string) => this.observationDraft = value)
                Button(this.observationSaved ? '已保存本次观察记录' : '保存到学习档案').fontSize(15).fontColor('#FFFFFF').backgroundColor('#3167D8').borderRadius(12).width('100%').labelStyle({ maxLines: 3, overflow: TextOverflow.None }).height(56).padding({ left: 4, right: 4 }).onClick(() => this.saveObservation())
                if (this.observationSaved && this.lastObservation.length > 0) {
                  Text('最近保存：' + this.lastObservation).fontSize(13).fontColor('#344158').lineHeight(20).padding(10).backgroundColor('#EEF4FF').borderRadius(10)
                }
              }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 10 }) {
                Text('变量设计器').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text('一次探究只改变一个条件。选择你准备改变的变量，工具会提示应保留的证据。').fontSize(14).fontColor('#4B5563').lineHeight(21)
                Row({ space: 8 }) {
                  Button('光照').fontSize(14).fontColor(this.selectedVariable === '光照' ? '#FFFFFF' : '#1E3F75').backgroundColor(this.selectedVariable === '光照' ? '#3167D8' : '#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.chooseVariable('光照', '记录时段、光照方向、叶片或温度变化'))
                  Button('温度').fontSize(14).fontColor(this.selectedVariable === '温度' ? '#FFFFFF' : '#1E3F75').backgroundColor(this.selectedVariable === '温度' ? '#3167D8' : '#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.chooseVariable('温度', '记录温度、持续时间与相同材料'))
                  Button('材料').fontSize(14).fontColor(this.selectedVariable === '材料' ? '#FFFFFF' : '#1E3F75').backgroundColor(this.selectedVariable === '材料' ? '#3167D8' : '#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.chooseVariable('材料', '记录材料类别、大小、数量与相同操作'))
                }.width('100%')
                Column({ space: 5 }) {
                  Text('当前变量：' + this.selectedVariable).fontSize(15).fontWeight(FontWeight.Medium).fontColor('#3167D8')
                  Text('建议证据：' + this.selectedEvidence).fontSize(14).fontColor('#59657A').lineHeight(21)
                  Text('检查清单：保持其他条件一致 · 重复至少 3 次 · 写下异常情况 · 不进行危险操作。').fontSize(13).fontColor('#8A5A1D').lineHeight(20)
                }.width('100%').padding(12).backgroundColor('#FFF6E8').borderRadius(12)
              }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 10 }) {
                Text('证据质量检查').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text('把观察记录升级为可复查的科学证据。每完成一项检查，系统会提示下一步。').fontSize(14).fontColor('#4B5563').lineHeight(21)
                Row({ space: 8 }) {
                  Button(this.evidenceCheckCount >= 1 ? '✓ 变量明确' : '1 变量明确').fontSize(13).fontColor(this.evidenceCheckCount >= 1 ? '#17613B' : '#1E3F75').backgroundColor(this.evidenceCheckCount >= 1 ? '#DDF6E6' : '#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 3, overflow: TextOverflow.None }).height(56).padding({ left: 4, right: 4 }).onClick(() => this.checkEvidence())
                  Button(this.evidenceCheckCount >= 2 ? '✓ 条件可比' : '2 条件可比').fontSize(13).fontColor(this.evidenceCheckCount >= 2 ? '#17613B' : '#1E3F75').backgroundColor(this.evidenceCheckCount >= 2 ? '#DDF6E6' : '#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 3, overflow: TextOverflow.None }).height(56).padding({ left: 4, right: 4 }).onClick(() => this.checkEvidence())
                  Button(this.evidenceCheckCount >= 3 ? '✓ 结论谨慎' : '3 结论谨慎').fontSize(13).fontColor(this.evidenceCheckCount >= 3 ? '#17613B' : '#1E3F75').backgroundColor(this.evidenceCheckCount >= 3 ? '#DDF6E6' : '#EAF1FF').layoutWeight(1).labelStyle({ maxLines: 3, overflow: TextOverflow.None }).height(56).padding({ left: 4, right: 4 }).onClick(() => this.checkEvidence())
                }.width('100%')
                Text(this.evidenceCheckCount === 0 ? '先确认：这一次只改变了一个条件吗？' : this.evidenceCheckCount === 1 ? '下一步：材料、时间、地点或操作方式能否保持一致？' : this.evidenceCheckCount === 2 ? '最后一步：结论是否基于记录，而不是一次偶然现象？' : '检查完成。若结果与预测不同，也是一条有价值的证据。').fontSize(13).fontColor('#344158').lineHeight(20).padding(10).backgroundColor('#F7F9FC').borderRadius(10)
              }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 10 }) {
                Text('科普资源导航').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text('能源：从“能量转换”开始，比较电能、光能和机械能。\n生命：用叶片、种子与食品标签建立观察问题。\n地球：用水、岩石、天气记录认识快慢不同的自然变化。\n方法：把问题、假设、变量、证据和结论连成完整链路。').fontSize(14).fontColor('#4B5563').lineHeight(24)
                Text('安全边界：不拆解电器、电池和未知物品；不直视太阳；涉及加热、化学品、锋利工具或密闭容器时，必须由成人或专业人员指导。').fontSize(13).fontColor('#8A5A1D').lineHeight(20).padding(12).backgroundColor('#FFF6E8').borderRadius(12)
              }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 8 }) {
                Text('本周学习建议').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text('第 1 天：完成一节能量课程并记录一个设备的能量链。\n第 2—3 天：选择一项生活观察，连续记录相同条件。\n第 4 天：使用变量设计器改进观察方案。\n第 5—6 天：完成两节跨主题课程，比较相同的科学方法。\n第 7 天：回顾证据，写下一个仍待验证的问题。').fontSize(14).fontColor('#4B5563').lineHeight(24)
              }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)
            }
          }

          if (this.section === 2) {
            Column({ space: 14 }) {
              Text('我的学习档案').fontSize(22).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
              Text('学习记录保存在当前设备本地，可在重新打开应用后继续查看；不注册、不登录、不上传个人信息。').fontSize(14).fontColor('#59657A').lineHeight(21).width('100%').textAlign(TextAlign.Start)
              Row({ space: 10 }) {
                Column({ space: 4 }) {
                  Text('学习活动').fontSize(13).fontColor('#6B7280')
                  Text(this.studyCount + ' 次').fontSize(25).fontWeight(FontWeight.Bold).fontColor('#3167D8')
                }.alignItems(HorizontalAlign.Start).layoutWeight(1).padding(16).backgroundColor('#EAF1FF').borderRadius(16)
                Column({ space: 4 }) {
                  Text('正确答题').fontSize(13).fontColor('#6B7280')
                  Text(this.quizScore + ' 题').fontSize(25).fontWeight(FontWeight.Bold).fontColor('#17824B')
                }.alignItems(HorizontalAlign.Start).layoutWeight(1).padding(16).backgroundColor('#EEF9F1').borderRadius(16)
                Column({ space: 4 }) {
                  Text('获得徽章').fontSize(13).fontColor('#6B7280')
                  Text(this.earnedBadges + ' 枚').fontSize(25).fontWeight(FontWeight.Bold).fontColor('#A55B19')
                }.alignItems(HorizontalAlign.Start).layoutWeight(1).padding(16).backgroundColor('#FFF6E8').borderRadius(16)
              }.width('100%')

              Column({ space: 10 }) {
                Row() {
                  Text('学习进度地图').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').layoutWeight(1)
                  Text(this.completedLessonTotal() + ' / 30 节').fontSize(14).fontWeight(FontWeight.Medium).fontColor('#3167D8')
                }.width('100%')
                Text('课程按能量与技术、生命与环境、地球与物质、科学方法与生活实践四条路径组织。每完成一课，进度会保存在当前设备本地。').fontSize(14).fontColor('#4B5563').lineHeight(21)
                Row({ space: 8 }) {
                  Column({ space: 4 }) {
                    Text('能量与技术').fontSize(13).fontWeight(FontWeight.Medium).fontColor('#1E3F75')
                    Text('电磁 · 可再生能源 · 电池').fontSize(12).fontColor('#59657A').lineHeight(18)
                  }.alignItems(HorizontalAlign.Start).layoutWeight(1).padding(12).backgroundColor('#EAF1FF').borderRadius(12)
                  Column({ space: 4 }) {
                    Text('生命与环境').fontSize(13).fontWeight(FontWeight.Medium).fontColor('#17613B')
                    Text('植物 · 种子 · 食品科学').fontSize(12).fontColor('#59657A').lineHeight(18)
                  }.alignItems(HorizontalAlign.Start).layoutWeight(1).padding(12).backgroundColor('#EEF9F1').borderRadius(12)
                }.width('100%')
                Row({ space: 8 }) {
                  Column({ space: 4 }) {
                    Text('地球与物质').fontSize(13).fontWeight(FontWeight.Medium).fontColor('#7A501E')
                    Text('水 · 岩石 · 矿物 · 光学').fontSize(12).fontColor('#59657A').lineHeight(18)
                  }.alignItems(HorizontalAlign.Start).layoutWeight(1).padding(12).backgroundColor('#FFF6E8').borderRadius(12)
                  Column({ space: 4 }) {
                    Text('科学方法').fontSize(13).fontWeight(FontWeight.Medium).fontColor('#5B21B6')
                    Text('测量 · 声音 · 安全 · 循环').fontSize(12).fontColor('#59657A').lineHeight(18)
                  }.alignItems(HorizontalAlign.Start).layoutWeight(1).padding(12).backgroundColor('#F3EEFF').borderRadius(12)
                }.width('100%')
              }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)

              Row({ space: 10 }) {
                Column({ space: 4 }) {
                  Text('科学笔记').fontSize(13).fontColor('#6B7280')
                  Text(this.notebookCount + ' 条').fontSize(25).fontWeight(FontWeight.Bold).fontColor('#7C3AED')
                }.alignItems(HorizontalAlign.Start).layoutWeight(1).padding(16).backgroundColor('#F3EEFF').borderRadius(16)
                Column({ space: 4 }) {
                  Text('完成任务').fontSize(13).fontColor('#6B7280')
                  Text(this.missionCount + ' 项').fontSize(25).fontWeight(FontWeight.Bold).fontColor('#17824B')
                }.alignItems(HorizontalAlign.Start).layoutWeight(1).padding(16).backgroundColor('#EEF9F1').borderRadius(16)
              }.width('100%')

              Column({ space: 10 }) {
                Text('路线与工具成果').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text('已完成的学习路线环节：' + (this.routeProgressKeys.length === 0 ? '0' : '已开始保存') + '；离线工具成果：' + (this.toolRecords.length === 0 ? '0' : '已开始保存') + '。这些记录可在杀进程或重新打开应用后继续查看。').fontSize(14).fontColor('#4B5563').lineHeight(21)
                Row({ space: 8 }) {
                  Button('继续学习路线').fontSize(14).fontColor('#FFFFFF').backgroundColor('#3167D8').borderRadius(12).layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openRoute(1))
                  Button('打开科学计算台').fontSize(14).fontColor('#0F5A54').backgroundColor('#E8FAF7').borderRadius(12).layoutWeight(1).labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.openTool(1))
                }.width('100%')
              }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 10 }) {
                Text('七日科学观察计划').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text('选择一个计划，连续记录 7 天。选择与学习记录保存在当前设备本地，便于下次继续完成。').fontSize(14).fontColor('#59657A').lineHeight(21)
                Button('天气与体感 · 温度、风力、衣物选择').fontSize(14).fontColor(this.selectedPlan === 1 ? '#FFFFFF' : '#1E3F75').backgroundColor(this.selectedPlan === 1 ? '#3167D8' : '#EAF1FF').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.selectedPlan = 1)
                Button('植物日记 · 光照、叶片、土壤湿度').fontSize(14).fontColor(this.selectedPlan === 2 ? '#FFFFFF' : '#17613B').backgroundColor(this.selectedPlan === 2 ? '#17824B' : '#EEF9F1').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.selectedPlan = 2)
                Button('家庭能源 · 电器用途、节能行为、安全提示').fontSize(14).fontColor(this.selectedPlan === 3 ? '#FFFFFF' : '#7A501E').backgroundColor(this.selectedPlan === 3 ? '#A55B19' : '#FFF6E8').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.selectedPlan = 3)
                if (this.selectedPlan > 0) {
                  Text('已选择计划。第 1 天从“时间、地点、现象、可能原因”四项开始记录；第 7 天再回看是否发现规律。').fontSize(13).fontColor('#59657A').lineHeight(20).padding(10).backgroundColor('#F7F9FC').borderRadius(10)
                }
              }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 8 }) {
                Text('推荐学习路径').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text('1. 先完成“电磁与能源”与“光合作用”，练习能量转换的共同思路。').fontSize(14).fontColor('#4B5563').lineHeight(21)
                Text('2. 再学习“水的三态”“岩石与地貌”与“空气与气压”，比较短期变化和长期变化。').fontSize(14).fontColor('#4B5563').lineHeight(21)
                Text('3. 在“探索工具”中完成一条观察记录，再使用变量设计器改进方案。').fontSize(14).fontColor('#4B5563').lineHeight(21)
                Text('4. 选择一个七日观察计划，将学习从屏幕延伸到真实生活；完成至少 3 次小测后生成应用内学习证书。').fontSize(14).fontColor('#4B5563').lineHeight(21)
              }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 10 }) {
                Text('本周学习周报').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text('把学习活动整理为一段可回顾的周报，帮助你发现下周最值得继续探索的问题。周报只保存在当前设备本地。').fontSize(14).fontColor('#4B5563').lineHeight(21)
                Button('生成本周学习周报').fontSize(14).fontColor('#FFFFFF').backgroundColor('#3167D8').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.makeWeeklySummary())
                if (this.weeklySummary.length > 0) {
                  Text(this.weeklySummary).fontSize(14).fontColor('#344158').lineHeight(22).padding(12).backgroundColor('#EEF4FF').borderRadius(12)
                }
              }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 10 }) {
                Text('科学词汇表').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text('变量：在探究中可能影响结果的条件。\n控制变量：保持其他条件不变，只改变一个条件。\n证据：支持或修正解释的观察、测量和重复结果。\n能量转换：一种形式的能量转化为另一种形式。').fontSize(14).fontColor('#4B5563').lineHeight(23)
              }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)

              if (this.observationSaved && this.lastObservation.length > 0) {
                Column({ space: 8 }) {
                  Text('已保存的观察记录').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                  Text(this.lastObservation).fontSize(14).fontColor('#344158').lineHeight(21)
                  Text('该记录仅保存在本机。你可以回到“探索”继续修改并再次保存。').fontSize(13).fontColor('#59657A').lineHeight(20)
                }.width('100%').padding(18).backgroundColor('#EEF4FF').borderRadius(18)
              }

              Column({ space: 10 }) {
                Text('科学探索学习证书').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text('完成 3 次知识小测即可生成。证书仅用于展示当前学习进度，不含个人身份信息。').fontSize(14).fontColor('#59657A').lineHeight(21)
                Button('生成学习证书').fontSize(16).fontWeight(FontWeight.Medium).fontColor('#FFFFFF').backgroundColor('#3167D8').borderRadius(14).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.generateCertificate())
                if (this.showCertificate) {
                  Stack({ alignContent: Alignment.Center }) {
                    Image($r('app.media.learning_certificate')).width('100%').height(330).objectFit(ImageFit.Contain)
                    Column({ space: 8 }) {
                      Text('电纪元').fontSize(15).fontWeight(FontWeight.Medium).fontColor('#315B9C')
                      Text('科学探索学习证书').fontSize(23).fontWeight(FontWeight.Bold).fontColor('#172033')
                      Text('已完成 ' + this.quizScore + ' 次知识小测').fontSize(16).fontColor('#3167D8')
                      Text('保持好奇，用观察验证想法。').fontSize(13).fontColor('#59657A')
                    }.alignItems(HorizontalAlign.Center)
                  }.width('100%').height(330)
                }
              }.width('100%').padding(18).backgroundColor('#FFFFFF').borderRadius(18)
            }
          }

          if (this.section === 10) {
            Column({ space: 14 }) {
              Text('我的探究').fontSize(24).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
              Text('自己提出研究问题 → 连续录入观测数据 → 应用即时计算统计量 → 生成证据链结论与探究报告 → 保存在本机。').fontSize(14).fontColor('#4B5563').lineHeight(22).width('100%').textAlign(TextAlign.Start)
              Text('全部计算在本机离线完成，不联网、不上传。删除应用即可清除记录。').fontSize(12).fontColor('#17613B').lineHeight(19).padding(10).backgroundColor('#EEF9F1').borderRadius(10)

              Column({ space: 9 }) {
                Text('① 新建研究课题').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text('示例：课题「光照与叶片舒展」｜问题「不同光照时长下叶片每天舒展几小时」｜自变量「光照时长」｜单位「小时」。').fontSize(13).fontColor('#59657A').lineHeight(20)
                TextInput({ placeholder: '课题名，例如：光照与叶片舒展', text: this.inquiryName })
                  .fontSize(14).fontColor('#172033').placeholderColor('#526072').caretColor('#0F766E').width('100%').height(48).backgroundColor('#FFFFFF').border({ width: 1, color: '#8AA4D5' }).borderRadius(12)
                  .onChange((value: string) => this.inquiryName = value)
                TextInput({ placeholder: '研究问题：你想验证什么？', text: this.inquiryProblem })
                  .fontSize(14).fontColor('#172033').placeholderColor('#526072').caretColor('#0F766E').width('100%').height(48).backgroundColor('#FFFFFF').border({ width: 1, color: '#8AA4D5' }).borderRadius(12)
                  .onChange((value: string) => this.inquiryProblem = value)
                TextInput({ placeholder: '只改变的自变量，例如：光照时长', text: this.inquiryVariable })
                  .fontSize(14).fontColor('#172033').placeholderColor('#526072').caretColor('#0F766E').width('100%').height(48).backgroundColor('#FFFFFF').border({ width: 1, color: '#8AA4D5' }).borderRadius(12)
                  .onChange((value: string) => this.inquiryVariable = value)
                TextInput({ placeholder: '数值单位，例如：小时 / cm / ℃', text: this.inquiryUnit })
                  .fontSize(14).fontColor('#172033').placeholderColor('#526072').caretColor('#0F766E').width('100%').height(48).backgroundColor('#FFFFFF').border({ width: 1, color: '#8AA4D5' }).borderRadius(12)
                  .onChange((value: string) => this.inquiryUnit = value)
                Button('创建课题并保存到本机').fontSize(15).fontColor('#FFFFFF').backgroundColor('#0F766E').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(52).padding({ left: 4, right: 4 }).onClick(() => this.createInquiry())
                Text(this.inquiryFeedback).fontSize(13).fontColor('#344158').lineHeight(20).padding(10).backgroundColor('#F7F9FC').borderRadius(10)
              }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 8 }) {
                Text('② 我的课题 · ' + this.inquiryTopicCount() + ' 个').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                if (this.inquiryTopicCount() === 0) {
                  Text('还没有课题。先在上方创建一个，之后每次打开都能继续追加观测。').fontSize(13).fontColor('#59657A').lineHeight(20)
                }
                ForEach(this.inquiryLines(), (line: string) => {
                  Button((this.inquiryActive === line.split('|')[0] ? '● ' : '') + line.split('|')[1] + '｜' + line.split('|')[2]).fontSize(13).fontColor(this.inquiryActive === line.split('|')[0] ? '#FFFFFF' : '#0F5A54').backgroundColor(this.inquiryActive === line.split('|')[0] ? '#0F766E' : '#E8FAF7').borderRadius(12).width('100%').labelStyle({ maxLines: 3, overflow: TextOverflow.None }).height(56).padding({ left: 8, right: 8 }).onClick(() => this.openInquiry(line.split('|')[0]))
                }, (line: string, index: number) => line + index)
              }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)

              if (this.inquiryActive.length > 0) {
                Column({ space: 9 }) {
                  Text('③ 录入一组观测').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                  Text('当前课题：' + this.inquiryById(this.inquiryActive).split('|')[1] + '｜自变量：' + this.inquiryById(this.inquiryActive).split('|')[3] + '｜单位：' + this.inquiryById(this.inquiryActive).split('|')[4]).fontSize(13).fontColor('#59657A').lineHeight(20)
                  TextInput({ placeholder: '观测条件，例如：第 1 天 / 向阳 / 2 小时', text: this.inquiryCondition })
                    .fontSize(14).fontColor('#172033').placeholderColor('#526072').caretColor('#0F766E').width('100%').height(48).backgroundColor('#FFFFFF').border({ width: 1, color: '#8AA4D5' }).borderRadius(12)
                    .onChange((value: string) => this.inquiryCondition = value)
                  TextInput({ placeholder: '测得的数值（可含小数或负号）', text: this.inquiryValue })
                    .fontSize(14).fontColor('#172033').placeholderColor('#526072').caretColor('#0F766E').width('100%').height(48).backgroundColor('#FFFFFF').border({ width: 1, color: '#8AA4D5' }).borderRadius(12)
                    .onChange((value: string) => this.inquiryValue = value)
                  TextInput({ placeholder: '看到的现象，例如：叶片略有舒展', text: this.inquiryNote })
                    .fontSize(14).fontColor('#172033').placeholderColor('#526072').caretColor('#0F766E').width('100%').height(48).backgroundColor('#FFFFFF').border({ width: 1, color: '#8AA4D5' }).borderRadius(12)
                    .onChange((value: string) => this.inquiryNote = value)
                  Button('保存这组观测并重新计算').fontSize(15).fontColor('#FFFFFF').backgroundColor('#3167D8').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(52).padding({ left: 4, right: 4 }).onClick(() => this.addObservation())
                }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)

                Column({ space: 8 }) {
                  Text('④ 观测数据台 · ' + this.observationLines(this.inquiryActive).length + ' 组').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                  ForEach(this.observationLines(this.inquiryActive), (row: string) => {
                    Text('· ' + row.split('|')[1] + '｜' + row.split('|')[2] + ' ' + this.inquiryById(this.inquiryActive).split('|')[4] + '｜' + row.split('|')[3]).fontSize(13).fontColor('#344158').lineHeight(20).width('100%').textAlign(TextAlign.Start)
                  }, (row: string, index: number) => row + index)
                  if (this.observationLines(this.inquiryActive).length === 0) {
                    Text('暂无观测数据。录入 2 组以上，即可看到统计量与趋势。').fontSize(13).fontColor('#59657A').lineHeight(20)
                  }
                }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)

                Column({ space: 8 }) {
                  Text('⑤ 自动统计与证据结论').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                  Text(this.inquiryStats()).fontSize(14).fontColor('#344158').lineHeight(22).width('100%').textAlign(TextAlign.Start).padding(12).backgroundColor('#F0F6FF').borderRadius(12)
                  Button('生成探究报告并写入学习档案').fontSize(15).fontColor('#FFFFFF').backgroundColor('#17824B').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(52).padding({ left: 4, right: 4 }).onClick(() => this.buildInquiryReport())
                  if (this.inquiryReport.length > 0) {
                    Text(this.inquiryReport).fontSize(13).fontColor('#344158').lineHeight(21).width('100%').textAlign(TextAlign.Start).padding(12).backgroundColor('#EEF9F1').borderRadius(12)
                  }
                }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)
              }
              Button('← 返回首页').fontSize(14).fontColor('#3167D8').backgroundColor('#EAF1FF').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.navigateTo(0))
            }
          }

          if (this.section === 11) {
            Column({ space: 14 }) {
              Text('七日学习计划').fontSize(24).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
              Text('选择一个真实主题，应用生成 7 天可执行任务；逐日打卡后进度、成果与周报都保存在本机。').fontSize(14).fontColor('#4B5563').lineHeight(22).width('100%').textAlign(TextAlign.Start)

              Column({ space: 8 }) {
                Text('① 选择学习主题').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                ForEach(PLAN_TOPICS, (topic: string, index: number) => {
                  Button((this.planTopic === index ? '● ' : '') + topic).fontSize(14).fontColor(this.planTopic === index ? '#FFFFFF' : '#5B21B6').backgroundColor(this.planTopic === index ? '#7C3AED' : '#F3EEFF').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 8, right: 8 }).onClick(() => this.choosePlanTopic(index))
                }, (topic: string, index: number) => topic + index)
                Text('主题重点：' + PLAN_FOCUS[this.planTopic]).fontSize(13).fontColor('#59657A').lineHeight(20).padding(10).backgroundColor('#F7F9FC').borderRadius(10)
              }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 8 }) {
                Text('② 本机打卡进度 · ' + this.planCheckedCount() + '/7').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Row({ space: 6 }) {
                  ForEach(this.dayList(), (day: number) => {
                    Text('' + (day + 1)).fontSize(13).fontWeight(FontWeight.Medium).fontColor(this.isPlanDayChecked(day) ? '#FFFFFF' : '#59657A').textAlign(TextAlign.Center).layoutWeight(1).padding({ top: 10, bottom: 10 }).backgroundColor(this.isPlanDayChecked(day) ? '#7C3AED' : '#EEF1F7').borderRadius(10)
                  }, (day: number) => day.toString())
                }.width('100%')
                Text(this.planFeedback).fontSize(13).fontColor('#344158').lineHeight(20).padding(10).backgroundColor('#F8F5FF').borderRadius(10)
              }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 9 }) {
                Text('③ 每日任务清单').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                ForEach(this.dayList(), (day: number) => {
                  Column({ space: 7 }) {
                    Text(planTaskText(day, PLAN_TOPICS[this.planTopic])).fontSize(14).fontColor('#344158').lineHeight(21).width('100%').textAlign(TextAlign.Start)
                    Button(this.isPlanDayChecked(day) ? '✓ 已完成 · 点击取消' : '完成这一项并打卡').fontSize(13).fontColor(this.isPlanDayChecked(day) ? '#17613B' : '#FFFFFF').backgroundColor(this.isPlanDayChecked(day) ? '#DDF6E6' : '#3167D8').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(44).padding({ left: 4, right: 4 }).onClick(() => this.togglePlanDay(day))
                  }.width('100%').padding(12).backgroundColor('#F7F9FC').borderRadius(12)
                }, (day: number) => day.toString())
                if (this.planCheckedCount() === 7) {
                  Text('七日计划已完成。把「问题—证据—结论—待验证」写进周报，形成可回看的学习成果。').fontSize(13).fontColor('#17613B').lineHeight(20).padding(10).backgroundColor('#EEF9F1').borderRadius(10)
                }
                Button('生成本周学习报告').fontSize(15).fontColor('#FFFFFF').backgroundColor('#17824B').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(52).padding({ left: 4, right: 4 }).onClick(() => this.planSummary())
              }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)
              Button('← 返回首页').fontSize(14).fontColor('#3167D8').backgroundColor('#EAF1FF').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.navigateTo(0))
            }
          }

          if (this.section === 12) {
            Column({ space: 14 }) {
              Text('练习中心').fontSize(24).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
              Text('30 道独立选择题可连续作答、即时判分；60 道情境思考题按课独立命题，用于把方法带回真实场景。').fontSize(14).fontColor('#4B5563').lineHeight(22).width('100%').textAlign(TextAlign.Start)
              Row({ space: 8 }) {
                Column({ space: 2 }) {
                  Text('90').fontSize(20).fontWeight(FontWeight.Bold).fontColor('#C2410C')
                  Text('题库总量').fontSize(11).fontColor('#59657A')
                }.layoutWeight(1).padding(10).backgroundColor('#FFF0E8').borderRadius(12)
                Column({ space: 2 }) {
                  Text('' + this.practiceAnswered).fontSize(20).fontWeight(FontWeight.Bold).fontColor('#3167D8')
                  Text('已作答').fontSize(11).fontColor('#59657A')
                }.layoutWeight(1).padding(10).backgroundColor('#EAF1FF').borderRadius(12)
                Column({ space: 2 }) {
                  Text('' + this.practiceCorrect).fontSize(20).fontWeight(FontWeight.Bold).fontColor('#17824B')
                  Text('答对').fontSize(11).fontColor('#59657A')
                }.layoutWeight(1).padding(10).backgroundColor('#EEF9F1').borderRadius(12)
                Column({ space: 2 }) {
                  Text('' + this.practiceWrongCount()).fontSize(20).fontWeight(FontWeight.Bold).fontColor('#7C3AED')
                  Text('错题').fontSize(11).fontColor('#59657A')
                }.layoutWeight(1).padding(10).backgroundColor('#F3EEFF').borderRadius(12)
              }.width('100%')

              Column({ space: 9 }) {
                Text('① 连续答题 · 第 ' + (this.practiceIndex + 1) + ' / 30 题').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text('来自课程：' + this.currentPractice().course).fontSize(12).fontColor('#C2410C')
                Text(this.currentPractice().question).fontSize(15).fontWeight(FontWeight.Medium).fontColor('#172033').lineHeight(22).width('100%').textAlign(TextAlign.Start)
                ForEach(this.practiceOptions(), (option: PracticeOption) => {
                  Button(option.text).fontSize(14).fontColor('#1E3F75').backgroundColor('#F0F6FF').borderRadius(12).width('100%').labelStyle({ maxLines: 3, overflow: TextOverflow.None }).height(56).padding({ left: 8, right: 8 }).onClick(() => this.answerPractice(option.isCorrect))
                }, (option: PracticeOption, index: number) => option.text + index)
                Text(this.practiceFeedback).fontSize(13).fontColor('#344158').lineHeight(20).padding(10).backgroundColor('#FFF7F2').borderRadius(10)
                Button('下一题 →').fontSize(15).fontColor('#FFFFFF').backgroundColor('#C2410C').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.nextPractice())
              }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 8 }) {
                Text('② 错题本 · ' + this.practiceWrongCount() + ' 题').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                if (this.practiceWrongCount() === 0) {
                  Text('暂无错题。答错的题会自动收进这里，答对后自动移除。').fontSize(13).fontColor('#59657A').lineHeight(20)
                }
                ForEach(this.wrongList(), (key: string) => {
                  Button('重做第 ' + (Number(key) + 1) + ' 题 · ' + PRACTICE_QUESTIONS[Number(key) % PRACTICE_QUESTIONS.length].course).fontSize(13).fontColor('#7C3AED').backgroundColor('#F3EEFF').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 8, right: 8 }).onClick(() => this.redoWrong(key))
                }, (key: string) => key)
                Text('答题记录、正确数、错题本均保存在本机，重启后可继续。').fontSize(12).fontColor('#17613B').lineHeight(19).padding(10).backgroundColor('#EEF9F1').borderRadius(10)
              }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)

              Column({ space: 8 }) {
                Text('③ 情境思考题库 · 60 题').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
                Text('每课两道独立命题：研究设计与真实场景。可在「我的探究」中把这些任务变成自己的观测记录。').fontSize(13).fontColor('#59657A').lineHeight(20)
                ForEach(this.thinkingPairs(), (line: string) => {
                  Text('· ' + line).fontSize(13).fontColor('#344158').lineHeight(20).width('100%').textAlign(TextAlign.Start)
                }, (line: string, index: number) => line + index)
                Text('参考要点｜研究设计：只改变一个自变量，其余条件保持一致并留下可复查的记录。\n参考要点｜真实场景：任务应安全可执行，涉及用电、加热、野外或身体不适时先寻求成人帮助。').fontSize(13).fontColor('#42536E').lineHeight(20).padding(10).backgroundColor('#F0F6FF').borderRadius(10)
              }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(18)
              Button('← 返回首页').fontSize(14).fontColor('#3167D8').backgroundColor('#EAF1FF').borderRadius(12).width('100%').labelStyle({ maxLines: 2, overflow: TextOverflow.None }).height(48).padding({ left: 4, right: 4 }).onClick(() => this.navigateTo(0))
            }
          }

          Button(this.showPrivacy ? '收起隐私说明' : '查看隐私说明').fontSize(14).fontColor('#42618F').backgroundColor('#F2F5FA').margin({ top: 4, bottom: this.showPrivacy ? 12 : 20 }).labelStyle({ maxLines: 3, overflow: TextOverflow.None }).height(56).padding({ left: 4, right: 4 }).onClick(() => this.showPrivacy = !this.showPrivacy)
          if (this.showPrivacy) {
            Column({ space: 8 }) {
              Text('电纪元隐私说明').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#172033').width('100%').textAlign(TextAlign.Start)
              Text('生效日期：2026年10月28日').fontSize(12).fontColor('#6B7280').width('100%').textAlign(TextAlign.Start)
              Text('电纪元是一款离线科学探究与科普学习应用，提供自建探究课题与观测数据台、七日学习计划与打卡、90 题练习中心与错题本、30 节专题课程、12 条连续学习路线、8 个真实场景项目、4 个可输入计算工具、跨学科复习与本机学习档案。不要求注册或登录，不主动收集、上传或共享个人信息，未集成广告、统计或社交类第三方 SDK。').fontSize(14).fontColor('#4B5563').lineHeight(22)
              Text('学习活动、答题次数、三维挑战完成状态、观察记录、随堂笔记、课程与复习完成状态、计划选择、周报、证书进度、项目/路线学习进度、工具成果与成果草稿，以及本版新增的探究课题与观测数据、七日计划打卡状态、练习答题记录与错题本，均仅保存在当前设备本地，用于下次继续学习；删除应用即可清除这些本地记录。请勿在课题、观察记录或成果草稿中填写不必要的个人信息。如有隐私问题，请联系：495792030@qq.com。').fontSize(14).fontColor('#4B5563').lineHeight(22)
            }.width('100%').padding(18).margin({ bottom: 24 }).backgroundColor('#FFFFFF').borderRadius(18)
          }
        }
        .width('100%').padding({ left: 16, right: 16, top: 18 })
      }
      .layoutWeight(1).backgroundColor('#F5F7FB').scrollBar(BarState.Off)
    }
    .width('100%').height('100%').backgroundColor('#F5F7FB')
  }
}
