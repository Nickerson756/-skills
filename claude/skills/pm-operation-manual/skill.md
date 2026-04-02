---
name: pm-operation-manual
description: >
  You MUST use this skill when users ask to generate, write, or create operation manuals or user guides.
  Triggers: (1) "生成操作手册" "写操作手册" "创建操作手册" "用户手册",
  (2) "使用说明" "功能说明文档" "快速入门" "用户指南",
  (3) "导出操作手册" "操作手册导出Word" "用户手册转Word",
  (4) Generate system administrator operation manual,
  (5) Generate end-user manual or quick start guide.
  Generates operation manuals based on requirements documents and existing frontend pages, supports automatic browser screenshots embedded in documents.
---

# 操作手册生成

## 支持的手册类型

| 类型 | 受众 | 特点 |
|------|------|------|
| 用户操作手册 | 终端用户 | 图文步骤，通俗语言，场景导向 |
| 管理员手册 | 系统管理员 | 完整功能，配置说明，权限管理 |
| 快速入门指南 | 新用户 | 10分钟上手，只覆盖核心功能 |
| 功能说明文档 | 所有用户 | 功能索引，参考查阅型 |

---


## Step 0: 主动扫描项目上下文（必须第一步，不要等用户提供）

**不要等用户手动描述需求，先主动用工具扫描项目，找到已有文档后再开始工作。**

### 扫描顺序（优先级从高到低）

| 优先级 | 文件类型 | Glob 查找方式 |
|--------|---------|-------------|
| 最高 | 需求说明书 | `Glob("**/*需求*说明书*.md")` / `Glob("**/*spec*.md")` |
| 高 | 功能清单 | `Glob("**/*功能*清单*.md")` / `Glob("**/*功能清单*")` |
| 高 | CHANGELOG | `Glob("**/CHANGELOG*.md")` |
| 中 | README | `Glob("**/README*.md")` |
| 中 | 设计方案 | `Glob("**/*设计*方案*.md")` / `Glob("**/*系统设计*.md")` |
| 低 | 路由配置 | `src/router/modules/` |
| 低 | 项目代码 | `src/views/`、`src/api/`、`src/mock/` |

### 扫描完成后

1. **汇报找到了哪些文档**（文件路径 + 一句话说明内容）
2. **直接基于文档内容开始工作**，不需要用户再重复描述
3. **如果没找到任何文档**，再用 AskUserQuestion 向用户询问必要信息
4. **如果文档内容不足以完成任务**，只询问缺失的部分，不要重复问已有的信息

## 工作流程

### Step 1: 主动扫描项目上下文（必须第一步）

**不要等用户手动描述需求，先主动用工具扫描项目，找到已有文档后再开始工作。**

扫描顺序：需求说明书 > 功能清单 > CHANGELOG > README > 路由配置 > 页面代码

```
Glob: **/*需求*说明书*.md, **/*spec*.md, **/CHANGELOG*.md, src/router/modules/**
```

扫描完成后：
1. 汇报找到了哪些文档
2. **自动判断手册类型**（从需求说明书的受众描述判断，默认"用户操作手册"）
3. **只询问一件事**：是否需要自动截图（需要用户先启动开发服务器）

```
操作手册内容已准备好，是否需要自动截图嵌入手册？
（需要先运行 pnpm dev 启动服务，默认地址 http://localhost:5173）
```

### Step 2: 解析功能模块 & 输出执行计划

**分析需求，列出所有功能模块，输出执行计划，再开始执行。**

```
📋 操作手册生成计划
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
项目：[项目名称]   功能模块：N 个

串行（主Agent）：
  [框架]  → 文档骨架（封面 + 文档信息 + 系统简介 + 快速开始）

并行（每个功能模块 1 个 Agent）：
  Agent 1 [功能A]  → 4.X 功能A 操作说明（概述+新增+查询+编辑+删除）
  Agent 2 [功能B]  → 4.X 功能B 操作说明
  ...

串行（主Agent 后处理）：
  [合并]  → 补全常见问题 + 联系支持章节
  [截图]  → 如需截图，生成截图计划并执行
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🚀 开始执行...
```

### Step 3: 主Agent 生成文档骨架（串行）

主Agent 先写入文件：
1. YAML frontmatter + 手动目录
2. 一、文档信息表格
3. 二、系统简介（系统概述 + 主要功能表格 + 系统访问）
4. 三、快速开始（登录 + 界面导航，截图位置用 `> **[截图:login]**` 占位）
5. 四、功能详解（只写章节标题占位）
6. 五、常见问题（通用问题模板）
7. 六、联系支持

### Step 4: 多 Agent 并行生成功能章节（核心）

**骨架写完后，立即在同一条消息中启动所有功能模块的 Agent，全部并行。**

每个 Agent 负责一个功能模块，生成 `### 4.X [功能名]` 完整内容：
- **4.X.1 功能概述**：1-2句说明作用 + 适用角色
- **4.X.2 新增**：步骤列表 + 截图占位 + 注意事项
- **4.X.3 查询**：步骤 + 筛选条件表格
- **4.X.4 编辑**：步骤列表
- **4.X.5 删除**：步骤 + ⚠️ 警告
- 其他特殊操作（状态切换、导入导出等）

**截图占位格式**：`> **[截图:功能名-操作]**：说明`

**Agent Prompt 精简模板：**
```
在操作手册文件 [文件路径] 中，追加 ### 4.X [功能名] 的完整操作说明。

功能描述：[功能简述]
主要操作：新增/查询/编辑/删除[+其他特殊操作]
主要字段：[字段列表]
适用角色：[角色]

要求：
1. 语言友好，用"您"，操作步骤用数字列表
2. 界面元素用【】标注
3. 截图位置用 > **[截图:xxx]** 占位
4. 使用 Edit 工具追加到文档对应位置
```

### Step 5: 截图处理（可选，用户确认后执行）

用户确认需要截图时：
1. 生成 `docs/screenshot-plan.json`（根据手册中所有占位标记）
2. 执行截图脚本
3. 将占位标记替换为实际图片引用

### Step 6: 完成

告知用户操作手册已生成，说明覆盖了哪些功能模块，然后询问：
> 操作手册已生成完毕，是否需要导出为 Word 文档？

### Step 4: 自动截图（关键流程）

截图方案按优先级自动选择：

| 优先级 | 方案 | 能截弹窗 | 需要安装 | 适用场景 |
|--------|------|---------|---------|---------|
| ⭐ 最优 | **OpenClaw（browser-use / Clawd Cursor）** | ✅ 能 | 仅需 OpenClaw 客户端 | 最完整，可操作真实浏览器 |
| 次选 | **Playwright** | ❌ 静态页 | npm install | 跨平台，零配置 |
| 备选 | **Puppeteer** | ❌ 静态页 | npm install | 同上 |
| 兜底 | **本机浏览器（脚本自动探测）** | ❌ 静态页 | 无 | 本机有 Chrome/Edge 等 |

#### 方案 A：OpenClaw 模式（推荐，支持弹窗截图）

**前提**：用户安装了 [OpenClaw](https://github.com/openclaw/openclaw)（或 [openclaw-china](https://github.com/BytePioneer-AI/openclaw-china) 中国版）。

**工作方式**：OpenClaw 是本地运行的 AI Agent 平台，通过 `browser-use` skill 或 `Clawd Cursor` 能力直接控制真实浏览器，能：
- 截取任意页面静态截图
- 点击按钮触发弹窗后截图（新增/编辑弹窗等）
- 展开下拉菜单后截图
- 模拟完整操作流程并逐步截图
- 支持表单填写、数据抓取、页面导航等自动化操作

**截图指令格式**（AI 直接执行，无需脚本）：

```
请使用 OpenClaw 的 browser-use skill 按以下步骤截图并保存到 docs/images/screenshots/：
1. 打开浏览器访问 http://localhost:5173/login
2. 截图保存为 login.png，标注输入框和登录按钮位置
3. 输入账号 admin / 密码 123456，点击登录
4. 等待页面加载完成，截图保存为 dashboard.png
5. 点击左侧菜单"用户管理"，截图保存为 user-list.png
6. 点击"新增"按钮，等待弹窗出现，截图保存为 user-add-dialog.png
7. ...
```

> OpenClaw 模式下，AI 会自动完成所有截图操作，并将图片路径反馈给你，无需手动操作。

**参考资源：**
- [OpenClaw Browser 自动化指南](https://help.apiyi.com/en/openclaw-browser-automation-guide-en.html)
- [browser-use skill 文档](https://playbooks.com/skills/openclaw/skills/browser-use)
- [Clawd Cursor 桌面控制](https://clawdcursor.com/)

#### 方案 B：脚本模式（无 OpenClaw 时使用）

脚本自动检测可用驱动，优先级：**Playwright > Puppeteer > 本机浏览器兜底**。

**推荐（跨平台，自带 Chromium）：**
```bash
npm install playwright --save-dev
npx playwright install chromium
```

**备选（Puppeteer，自动下载 Chromium）：**
```bash
npm install puppeteer --save-dev
```

**兜底（无需安装，脚本自动探测本机 Chrome/Edge/Brave）：**
- macOS / Linux / Windows 均支持
- 无任何浏览器时才报错退出

> 脚本模式只能截静态页面，**无法截弹窗**。弹窗类截图用文字描述代替，或升级到 OpenClaw 方案。

#### 4.2 生成截图计划文件

根据手册内容，生成 `docs/screenshot-plan.json`：

```json
{
  "baseUrl": "http://localhost:5173",
  "outputDir": "docs/images/screenshots",
  "loginUrl": "/login",
  "loginCredentials": {
    "username": "admin",
    "password": "123456"
  },
  "usernameSelector": "input[type='text']",
  "passwordSelector": "input[type='password']",
  "loginButtonSelector": "button[type='submit']",
  "viewport": { "width": 1440, "height": 900 },
  "pages": [
    {
      "name": "login",
      "url": "/login",
      "description": "登录页面",
      "waitFor": ".login-form",
      "highlight": ["input[type='text']", "input[type='password']", "button[type='submit']"],
      "skipLogin": true
    },
    {
      "name": "dashboard",
      "url": "/",
      "description": "系统首页",
      "waitFor": ".layout-content",
      "highlight": []
    }
  ]
}
```

**`pages` 字段说明：**

| 字段 | 说明 |
|------|------|
| `name` | 截图文件名（不含扩展名），对应手册中 `[截图:name]` |
| `url` | 页面路径（相对于 baseUrl）|
| `description` | 截图说明，会作为 alt 文本 |
| `waitFor` | 等待该 CSS 选择器出现后再截图 |
| `highlight` | 需要红色边框标注的元素选择器数组 |
| `skipLogin` | 是否跳过登录（登录页设为 true）|
| `fullPage` | 是否截取整页（默认 false）|

#### 4.3 执行截图

```bash
# 通用方式（项目根目录下执行）
node .claude/skills/pm-operation-manual/scripts/screenshot.cjs --config docs/screenshot-plan.json

# 注：如项目 package.json 包含 "type": "module"，必须使用 .cjs 版本
#     否则可直接使用 screenshot.js
```

截图保存到 `docs/images/screenshots/`，同时生成 `docs/images/screenshots/screenshot-refs.md`。

#### 4.4 将截图嵌入手册

截图完成后，将手册中的占位标记替换为实际图片引用：

```markdown
<!-- 替换前 -->
> **[截图:login]**：登录页面

<!-- 替换后 -->
![登录页面](docs/images/screenshots/login.png)
```

> 如截图失败（页面未启动、路由不存在等），保留占位标记并在手册末尾附上失败清单，提示用户手动补充。

---

## 手册模板

### 模板 A：用户操作手册（完整版）

```markdown
---
title: "操作手册"
subtitle: "[项目名称]\n\n[客户名称]"
author: "编制单位：[编制单位名称]"
date: "[年月]"
lang: zh-CN
toc: true
toc-depth: 3
numbersections: false
geometry: "left=3.17cm,right=3.17cm,top=2.54cm,bottom=2.54cm"
---

## 目录

- [一、文档信息](#一文档信息)
- [二、系统简介](#二系统简介)
- [三、快速开始](#三快速开始)
- [四、功能详解](#四功能详解)
- [五、常见问题](#五常见问题)
- [六、联系支持](#六联系支持)

---

## 一、文档信息

| 项目名称 | [项目名称] |
|---------|-----------|
| 文档版本 | V1.0 |
| 编制日期 | [YYYY-MM-DD] |
| 编制人 | [编制人] |
| 审核人 | - |
| 批准人 | - |
| 客户单位 | [客户单位名称] |
| 编制单位 | [编制单位名称] |
| 适用范围 | [适用角色描述] |
| 适用版本 | [系统版本号] |
| 文档状态 | 草稿 |

---

## 二、系统简介

### 2.1 系统概述

[2-3句话描述系统是什么、解决什么问题]

### 2.2 主要功能

| 功能模块 | 功能说明 |
|---------|---------|
| [模块A] | [简要说明] |
| [模块B] | [简要说明] |

### 2.3 系统访问

- **访问地址**：[URL]
- **支持浏览器**：Chrome、Firefox、Safari、Edge（最新版）
- **推荐分辨率**：1920×1080 及以上

---

## 三、快速开始

### 3.1 登录系统

1. 打开浏览器，访问 [系统地址]
2. 输入账号（用户名/手机号/邮箱）
3. 输入密码
4. 点击【登录】按钮

![登录页面](docs/images/screenshots/login.png)

> **提示**：首次登录请使用初始密码，登录后请立即修改密码

### 3.2 界面导航

![系统首页](docs/images/screenshots/dashboard.png)

- **左侧菜单**：点击展开/收起各功能模块
- **内容区域**：显示当前功能的操作界面
- **顶部导航**：个人设置、消息通知、退出登录

---

## 四、功能详解

### 4.1 [功能模块A名称]

#### 4.1.1 功能概述

[1-2句话说明这个模块的作用]

**适用角色**：[管理员 / 普通用户 / 所有用户]

#### 4.1.2 新增

1. 在左侧菜单中点击 **[模块名]**
2. 点击页面右上角的 **【+ 新增】** 按钮
3. 在弹出的表单中填写以下信息：
   - **[字段1]**（必填）：[填写说明]
   - **[字段2]**（必填）：[填写说明]
   - **[字段3]**（选填）：[填写说明]
4. 确认信息无误后，点击 **【保存】**
5. 系统提示"保存成功"，数据出现在列表中

![新增弹窗](docs/images/screenshots/module-a-add.png)

> **注意**：[字段1] 不能超过50个字符

#### 4.1.3 查询

1. 进入 **[模块名]** 页面
2. 在搜索栏输入关键词，或选择筛选条件
3. 点击 **【查询】** 按钮

**支持的筛选条件：**

| 筛选项 | 说明 |
|--------|------|
| [字段A] | 支持模糊搜索 |
| [状态] | 下拉选择，默认"全部" |

#### 4.1.4 编辑

1. 在列表中找到要修改的数据
2. 点击操作列的 **【编辑】** 按钮
3. 修改相应字段后点击 **【保存】**

#### 4.1.5 删除

1. 点击操作列【删除】按钮
2. 系统弹出确认对话框，点击 **【确定】**

> **⚠️ 重要提示**：删除操作不可撤销，请谨慎操作！

---

## 五、常见问题

### Q：忘记密码怎么办？

点击登录页的【忘记密码】，按提示重置密码。

### Q：为什么某些功能按钮显示为灰色或不可见？

您的账号没有该功能的操作权限，请联系系统管理员开通。

### Q：数据保存后在列表中看不到？

检查当前筛选条件，点击【重置】清空后重新查询。

---

## 六、联系支持

| 支持方式 | 联系信息 |
|---------|---------|
| 技术支持邮箱 | [邮箱地址] |
| 客服热线 | [电话] |
| 服务时间 | 工作日 9:00-18:00 |
```

---

## 截图常见问题处理

| 问题 | 原因 | 解决方案 |
|------|------|---------|
| 页面空白 | 开发服务器未启动 | 先运行 `pnpm dev` |
| 登录失败 | 选择器不匹配 | 检查实际登录页的 input 选择器 |
| 页面跳转到404 | 路由路径错误 | 查看 `src/router/modules/` 确认路径 |
| 截图内容不完整 | 页面有懒加载 | 在 `waitFor` 中指定具体内容的选择器 |
| 弹窗未出现 | 需要先点击按钮 | 目前脚本不支持交互操作，用 fullPage 截整页代替 |

> **弹窗截图说明**：当前脚本截取的是页面静态状态，无法截取需要点击后才出现的弹窗。对于新增/编辑弹窗，建议在截图计划中使用整页截图（`"fullPage": true`），或在手册中用文字说明代替截图。

---

## 输出规范

**Markdown 文件命名格式：**

```
YYYYMMDD-{项目名称}-{手册类型}-V{版本号}.md
```

**示例：**
- `20260330-危险厂区巡检系统-用户操作手册-V1.0.md`
- `20260330-危险厂区巡检系统-管理员手册-V1.0.md`
- `20260330-危险厂区巡检系统-快速入门-V1.0.md`

**文件保存路径：**
- Markdown 文件：`docs/YYYYMMDD-{项目名称}-{手册类型}-V{版本号}.md`
- Word 文件：`docs/YYYYMMDD-{项目名称}-{手册类型}-V{版本号}.docx`
- 截图文件：`docs/images/screenshots/`

**命名规则：**
- 日期使用8位数字格式（YYYYMMDD），从文档「编制日期」字段读取
- 项目名称使用中文全称
- 手册类型：用户操作手册 / 管理员手册 / 快速入门
- 使用短横线（-）分隔各部分
- 版本号格式：V + 主版本号 + . + 次版本号

---

## 写作原则

**语言风格：**
- 用第二人称（"您"），口吻友好
- 操作步骤用数字列表，每步一个动作
- 界面元素用【】标注（如【保存】按钮）
- 重要提示用"注意："或"⚠️"标注
- 不省略步骤，即使看起来"显而易见"

**避免：**
- 不用"点击按钮"，用"点击【按钮名称】"
- 不说"系统会自动"，说"系统将显示/提示/跳转到"

---

## Word 导出功能

生成 Markdown 文档后，主动询问用户是否需要导出 Word：

> 操作手册已生成完毕，是否需要导出为 Word 文档？

### 导出文件命名规范

**Word 文件命名格式：**

```
YYYYMMDD-{项目名称}-{手册类型}-V{版本号}.docx
```

**示例：**
- `20260330-危险厂区巡检系统-用户操作手册-V1.0.docx`
- `20260330-危险厂区巡检系统-管理员手册-V1.0.docx`

**字段说明：**
- `YYYYMMDD`：文档编制日期（8位数字，从文档信息表的「编制日期」字段读取）
- `项目名称`：项目名称（从文档信息表的「项目名称」字段读取）
- `手册类型`：用户操作手册 / 管理员手册 / 快速入门
- `版本号`：从文档信息表的「文档版本」字段读取（如 V1.0、V1.1）

**文件保存位置：**
- Word 文件保存到 `docs/` 目录下
- 与 Markdown 文件在同一目录

### 导出命令

```bash
bash .claude/skills/common/doc-export/scripts/export-word.sh docs/operation-manual-user.md
```

### 文件命名规范

```
{客户名称}{项目名称}{文档类型}_V{版本号}.docx
```

示例：`AgentPM科技有限公司安全风险智能分析平台操作手册_V1.0.docx`

脚本自动从文档信息表读取 `客户单位`、`项目名称`、`文档版本` 字段，无需手动指定文件名。
