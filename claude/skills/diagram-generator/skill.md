---
name: diagram-generator
description: >
  You MUST use this skill when users ask to generate, create, draw, or insert ANY type of diagram into documents. This includes ALL diagram types supported by Kroki.
  CRITICAL: When generating requirements documents (需求说明书) via req-doc skill, you MUST use this skill to generate ALL diagrams (activity diagrams, sequence diagrams). Never generate diagrams manually without this skill.
  Triggers:
  (1) 流程图/活动图: "生成流程图" "画流程图" "重新生成流程图" "插入流程图" "生成活动图" "用户操作流程图",
  (2) 架构图: "生成架构图" "画架构图" "插入架构图" "系统架构图",
  (3) 时序图: "生成时序图" "画时序图" "插入时序图" "系统交互时序",
  (4) 泳道图: "生成泳道图" "画泳道图" "插入泳道图",
  (5) 脑图: "生成脑图" "画脑图" "思维导图",
  (6) 甘特图: "生成甘特图" "项目进度图",
  (7) ER图: "生成ER图" "实体关系图" "数据库设计图",
  (8) UML图: "生成UML" "类图" "用例图" "状态图",
  (9) 网络拓扑图: "生成网络图" "网络拓扑" "网络架构图",
  (10) WBS工作分解图: "生成WBS" "工作分解结构",
  (11) BPMN业务流程图: "生成BPMN" "业务流程建模",
  (12) C4架构图: "生成C4图" "C4架构",
  (13) Any request to visualize business processes, system architecture, data flows, or any other diagram in documents.
---

# Diagram Generator

## 渲染策略

### 流程图引擎选择（⚠️ 必须询问用户）

**当用户请求生成活动图/流程图/泳道图时，必须先询问使用哪种引擎：**

> 请问您希望使用哪种引擎生成流程图？
> 1. **D2 + ELK**（本地渲染，需要安装 D2，布局自动优化，适合架构图/泳道图）
> 2. **PlantUML**（在线渲染，无需额外安装，通过 Kroki 服务，适合活动图/流程图）

- 用户选择 **D2** → 使用 D2 + ELK 引擎，生成 `.d2` 源文件
- 用户选择 **PlantUML** → 使用 PlantUML 通过 Kroki 渲染，生成 `.puml` 源文件
- **时序图固定使用 PlantUML**，无需询问

**所有图表统一通过 Kroki 自建服务渲染（Python 脚本）：**
```bash
# Windows - 使用 find-python.sh 自动检测 Python 路径
PYTHON=$(bash .claude/skills/diagram-generator/scripts/find-python.sh)

# D2 渲染
$PYTHON .claude/skills/diagram-generator/scripts/render_diagram.py --type d2 --file diagram.d2 --output docs/images/xxx.svg
# ⚠️ 注意：Kroki 的 D2 只支持 SVG 输出，如需 PNG 请使用本地 D2 二进制

# PlantUML 渲染（支持 PNG）
$PYTHON .claude/skills/diagram-generator/scripts/render_diagram.py --type plantuml --file diagram.puml --output docs/images/xxx.png

# macOS/Linux
python3 .claude/skills/diagram-generator/scripts/render_diagram.py --type plantuml --file diagram.puml --output docs/images/xxx.png
```

## 环境检测与安装（Windows 和 Mac 分离）

**⚠️ 核心原则：**
1. **只使用 D2 生成图表**，不使用其他工具（如 Mermaid、Graphviz 等）
2. **只使用 Python 渲染时序图**，不使用其他方法
3. **D2 或 Python 安装失败时，持续重试直到成功**，不使用备用方案
4. **Windows 和 Mac 逻辑完全分离**，避免混淆

---

## 🪟 Windows 环境配置

### 第一步：检测操作系统
```bash
# 在 Git Bash 中执行
uname -s
```
- 返回 `MINGW` 或 `MSYS` → Windows (Git Bash)
- 返回其他 → 使用 PowerShell 检测

### 第二步：检测 D2 是否已安装
```bash
# 检查常见安装位置
ls /usr/local/lib/d2/*/bin/d2.exe 2>/dev/null || where.exe d2 2>/dev/null
```
- 如果返回路径 → 已安装，跳到第四步
- 如果返回空或错误 → 未安装，继续第三步

### 第三步：直接下载并安装 D2（推荐方式）
```bash
# 使用官方安装脚本（自动下载二进制文件）
curl -L https://d2lang.com/install.sh | bash
```
- 安装过程：
  1. 自动检测最新版本
  2. 下载 Windows 二进制文件到 `~/.cache/d2/release/`
  3. 解压到 `/usr/local/lib/d2/d2-vX.X.X/`
  4. 二进制文件位置：`/usr/local/lib/d2/d2-vX.X.X/bin/d2.exe`

- **如果安装失败（网络问题）**：

  **方案 A：配置代理后重试**
  ```bash
  export HTTP_PROXY=http://127.0.0.1:7890
  export HTTPS_PROXY=http://127.0.0.1:7890
  curl -L https://d2lang.com/install.sh | bash
  ```

  **方案 B：手动下载二进制文件**
  ```bash
  # 1. 手动下载最新版本
  curl -L -o d2.tar.gz https://github.com/terrastruct/d2/releases/download/v0.7.1/d2-v0.7.1-windows-amd64.tar.gz

  # 2. 创建安装目录
  mkdir -p /usr/local/lib/d2/d2-v0.7.1

  # 3. 解压
  tar -xzf d2.tar.gz -C /usr/local/lib/d2/d2-v0.7.1

  # 4. 验证
  /usr/local/lib/d2/d2-v0.7.1/bin/d2.exe --version
  ```

  **⚠️ 重要：必须安装 D2 才能生成图表，不会使用其他工具替代**

### 第四步：验证 D2 安装
```bash
# 使用完整路径验证
/usr/local/lib/d2/d2-*/bin/d2.exe --version
```
- 如果返回版本号（如 `v0.7.1`）→ 安装成功 ✅
- 如果返回错误 → 重新执行第三步

**⚠️ 注意：Windows 下不推荐使用 Scoop 安装**
- Scoop 需要管理员权限，安装复杂
- 直接下载二进制文件更简单可靠
- 使用完整路径调用 D2：`/usr/local/lib/d2/d2-*/bin/d2.exe`

### 第五步：检测 Python 是否已安装（仅时序图需要）
```bash
# Windows 使用 python 命令（不是 python3）
python --version
```
- 如果返回版本号（如 `Python 3.11.0`）→ 已安装，跳到第七步
- 如果返回错误 → 未安装，继续第六步

### 第六步：安装 Python
```bash
# 使用 winget 安装 Python（Windows 10/11 自带）
winget install Python.Python.3.12

# 或者下载安装包
# 访问 https://www.python.org/downloads/
# 下载 Windows installer 并安装

# 安装 requests 库（时序图渲染需要）
pip install requests
```
- **如果 Python 安装失败**：
  - 检查 winget 是否可用：`winget --version`
  - 或者手动下载安装包：https://www.python.org/downloads/
  - **持续重试直到成功，不使用其他工具**

### 第七步：验证 Python 安装
```bash
# Windows 使用 python 命令
python --version
python -c "import requests; print('requests OK')"
```
- 如果返回版本号和 `requests OK` → 安装成功 ✅
- 如果返回错误 → 重新执行第五步到第六步

### Windows 安装总结
- **D2 安装路径**：`/usr/local/lib/d2/d2-vX.X.X/bin/d2.exe`
- **D2 调用方式**：使用完整路径 `/usr/local/lib/d2/d2-*/bin/d2.exe`
- **Python 命令**：`python`（不是 `python3`）
- **渲染脚本调用**：`python .claude/skills/diagram-generator/scripts/render_diagram.py`
- **失败处理**：持续重试，不使用备用方案
- **⚠️ 不推荐 Scoop**：需要管理员权限，直接下载二进制文件更简单

---

## 🍎 macOS 环境配置

### 第一步：检测操作系统
```bash
uname -s
```
- 返回 `Darwin` → macOS

### 第二步：检测 D2 是否已安装
```bash
which d2
```
- 如果返回路径（如 `/opt/homebrew/bin/d2`）→ 已安装，跳到第五步
- 如果返回空 → 未安装，继续第三步

### 第三步：检测 Homebrew 是否已安装
```bash
which brew
```
- 如果返回路径 → Homebrew 已安装，跳到第四步
- 如果返回空 → Homebrew 未安装，执行安装：
  ```bash
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  ```
- 安装完成后，验证：`brew --version`
- **如果 Homebrew 安装失败**：
  - 检查网络连接
  - 检查 Xcode Command Line Tools：`xcode-select --install`
  - 重试安装命令，直到成功

### 第四步：安装 D2
```bash
brew install d2
```
- 安装过程可能需要 1-3 分钟
- **如果 D2 安装失败（网络问题）**：

  **第 1 次重试：**
  ```bash
  # 更新 Homebrew 并重试
  brew update
  brew install d2
  ```

  **第 2 次重试（配置代理）：**
  ```bash
  # 如果使用代理，设置代理环境变量
  export ALL_PROXY=http://127.0.0.1:7890
  brew install d2
  ```

  **第 3 次重试（使用官方脚本）：**
  ```bash
  # 直接从 D2 官网下载安装脚本
  curl -fsSL https://d2lang.com/install.sh | sh -s --
  ```

  **第 4 次重试（手动下载）：**
  如果网络问题持续，提供手动下载方案：
  1. 访问 D2 GitHub Releases：https://github.com/terrastruct/d2/releases
  2. 下载 `d2-macos-amd64.tar.gz`（Intel）或 `d2-macos-arm64.tar.gz`（Apple Silicon）
  3. 解压并移动到系统路径：
     ```bash
     tar -xzf d2-macos-*.tar.gz
     sudo mv d2-*/bin/d2 /usr/local/bin/
     sudo chmod +x /usr/local/bin/d2
     ```
  4. 验证：`d2 --version`

  **⚠️ 重要：必须安装 D2 才能生成图表，不会使用其他工具替代**

  **常见网络问题解决方案：**
  - GitHub 访问慢：配置代理或使用镜像加速
  - Homebrew 更新慢：`export HOMEBREW_NO_AUTO_UPDATE=1`
  - DNS 问题：更换 DNS 服务器（如 8.8.8.8）

### 第五步：验证 D2 安装
```bash
d2 --version
```
- 如果返回版本号（如 `v0.6.0`）→ 安装成功 ✅
- 如果返回错误 → 重新执行第二步到第四步

### 第六步：检测 Python 是否已安装（仅时序图需要）
```bash
# macOS 使用 python3 命令
python3 --version
```
- 如果返回版本号（如 `Python 3.11.0`）→ 已安装，跳到第八步
- 如果返回错误 → 未安装，继续第七步

### 第七步：安装 Python
```bash
# 使用 Homebrew 安装 Python 3
brew install python3

# 安装 requests 库（时序图渲染需要）
pip3 install requests
```
- **如果 Python 安装失败**：
  - 更新 Homebrew：`brew update`
  - 重试安装命令：`brew install python3`
  - **持续重试直到成功，不使用其他工具**

### 第八步：验证 Python 安装
```bash
# macOS 使用 python3 命令
python3 --version
python3 -c "import requests; print('requests OK')"
```
- 如果返回版本号和 `requests OK` → 安装成功 ✅
- 如果返回错误 → 重新执行第六步到第七步

### macOS 安装总结
- **D2 安装路径**：`/opt/homebrew/bin/d2`（Apple Silicon）或 `/usr/local/bin/d2`（Intel）
- **Python 命令**：`python3`（不是 `python`）
- **渲染脚本调用**：`python3 .claude/skills/diagram-generator/scripts/render_diagram.py`
- **失败处理**：持续重试，不使用备用方案

---

## 🐧 Linux 环境配置（简化版）

### 检测和安装 D2
```bash
# 检测
which d2

# 安装（使用官方脚本）
curl -fsSL https://d2lang.com/install.sh | sh -s --

# 验证
d2 --version
```

### 检测和安装 Python
```bash
# 检测
python3 --version

# 安装（Ubuntu/Debian）
sudo apt-get update && sudo apt-get install -y python3 python3-pip
pip3 install requests

# 验证
python3 --version
python3 -c "import requests; print('requests OK')"
```

---

## ⚠️ 关键规则

1. **禁止使用备用工具**：
   - ❌ 不使用 Mermaid、Graphviz、PlantUML 本地渲染等其他工具
   - ✅ 只使用 D2 + ELK 引擎生成图表
   - ✅ 时序图只使用 PlantUML + kroki.io（通过 Python 脚本）

2. **安装失败时的处理**：
   - ❌ 不切换到其他工具
   - ✅ 告知用户："D2 安装失败，正在重试..."
   - ✅ 提供详细的错误信息和解决方案
   - ✅ 持续重试直到成功

3. **Python 命令差异**：
   - Windows：`python`（不是 `python3`）
   - macOS/Linux：`python3`（不是 `python`）

4. **渲染脚本调用**：
   ```bash
   # Windows
   python .claude/skills/diagram-generator/scripts/render_diagram.py --type plantuml --file diagram.puml --output docs/images/xxx.png

   # macOS/Linux
   python3 .claude/skills/diagram-generator/scripts/render_diagram.py --type plantuml --file diagram.puml --output docs/images/xxx.png
   ```

5. **环境检测优化**：
   - 首次使用：完整检测和安装（5-10 分钟）
   - 后续使用：快速验证（1-2 秒）
     ```bash
     # Windows
     where.exe d2 && python --version

     # macOS/Linux
     which d2 && python3 --version
     ```

## 图表生成流程

**⚠️ 第 0 步：智能环境检测（避免重复浪费时间）**

**方案 A：快速验证（推荐，1-2 秒）**
```bash
# Windows
where.exe d2
python --version  # Windows 使用 python

# macOS/Linux
which d2
python3 --version  # macOS/Linux 使用 python3
```
- 如果返回版本号 → 环境 OK，跳到第 1 步开始生成图表
- 如果返回错误 → 执行方案 B（完整检测和安装）

**方案 B：完整检测和安装（仅在首次使用或方案 A 失败时执行）**
1. 检测操作系统类型（`uname -s`）
2. 根据操作系统，执行对应的安装流程：
   - **Windows**：参考上面的"🪟 Windows 环境配置"章节
   - **macOS**：参考上面的"🍎 macOS 环境配置"章节
   - **Linux**：参考上面的"🐧 Linux 环境配置"章节
3. 验证工具安装成功后，告知用户："环境已配置完成 ✓"
4. **如果安装失败，持续重试，不使用备用方案**

**⚠️ 重要：优先使用方案 A（快速验证），只有在失败时才使用方案 B（完整检测）**

**第 1-5 步：生成图表**
1. 根据图表类型，**先读取 `examples/README.md`**，找到对应示例文件
2. 读取示例文件，按示例结构替换为实际业务内容
3. 将源文件（`.d2` 或 `.puml`）保存到 `docs/images/src/` 目录
4. 渲染为 PNG，保存到 `docs/images/` 目录：
   ```bash
   # Windows - D2 渲染（使用完整路径）
   /usr/local/lib/d2/d2-*/bin/d2.exe -l elk input.d2 output.png

   # Windows - 时序图渲染
   python .claude/skills/diagram-generator/scripts/render_diagram.py --type plantuml --file diagram.puml --output docs/images/xxx.png

   # macOS/Linux - D2 渲染
   d2 -l elk input.d2 output.png

   # macOS/Linux - 时序图渲染
   python3 .claude/skills/diagram-generator/scripts/render_diagram.py --type plantuml --file diagram.puml --output docs/images/xxx.png
   ```
5. 在 Markdown 中插入 `![](images/文件名.png)`（不写 alt 文本）

**示例库位置：** `.claude/skills/diagram-generator/examples/`

## 图表类型选择

### 🔵 通用图表（Common Graphs）

| 场景 | 引擎 | Kroki 类型 | 输出 | 备注 |
|------|------|-----------|------|------|
| 活动图 / 流程图 | **D2** 或 **PlantUML**（询问用户） | `d2` / `plantuml` | SVG / PNG | 生成前询问用户 |
| 块状图 | BlockDiag | `blockdiag` | PNG | 简单块状流程 |
| 有向无环图（DAG） | Graphviz | `graphviz` | PNG | 复杂依赖关系 |
| 脑图 | PlantUML | `plantuml` | PNG | `@startmindmap` 语法 |
| 泳道图 | **D2** 或 **PlantUML**（询问用户） | `d2` / `plantuml` | SVG / PNG | 生成前询问用户 |

### 🟣 UML / C4（架构与设计）

| 场景 | 引擎 | Kroki 类型 | 输出 | 备注 |
|------|------|-----------|------|------|
| 时序图 | PlantUML（固定） | `plantuml` | PNG | 无需询问 |
| E-R 实体关系图 | Erd | `erd` | PNG | 数据库设计 |
| UML 类图 / 状态图 | PlantUML | `plantuml` | PNG | 业界标准 |
| Use Case 用例图 | PlantUML | `plantuml` | PNG | |
| C4 架构图 | PlantUML | `plantuml` | PNG | `@startuml C4` 语法 |
| 系统架构图 | D2（推荐） | `d2` | SVG | 布局复杂，D2 更适合 |

### 🟢 项目管理（Project Management）

| 场景 | 引擎 | Kroki 类型 | 输出 | 备注 |
|------|------|-----------|------|------|
| 甘特图 | Mermaid | `mermaid` | PNG | 项目进度 |
| WBS 工作分解结构 | PlantUML | `plantuml` | PNG | `@startwbs` 语法 |
| 业务流程图（BPMN） | BPMN | `bpmn` | PNG | 标准业务流程建模 |

### 🟡 数据可视化（Data Visualization）

| 场景 | 引擎 | Kroki 类型 | 输出 | 备注 |
|------|------|-----------|------|------|
| 词云 | Vega | `vega` | PNG | 声明式图表 |
| 柱状图 / 折线图 | Vega-Lite | `vegalite` | PNG | 简化版 Vega |

### 🟠 自由风格（Freestyle）

| 场景 | 引擎 | Kroki 类型 | 输出 | 备注 |
|------|------|-----------|------|------|
| 手绘风格流程图 | Excalidraw | `excalidraw` | PNG | 非正式演示/文档配图 |
| ASCII 艺术图 | SvgBob | `svgbob` | PNG | ASCII 字符画转 SVG |

### 🔴 硬件与网络（Hardware & Network）

| 场景 | 引擎 | Kroki 类型 | 输出 | 备注 |
|------|------|-----------|------|------|
| 网络拓扑图 | NwDiag | `nwdiag` | PNG | 网络架构 |
| 数据包结构图 | PacketDiag | `packetdiag` | PNG | 协议字段说明 |
| 机架图 | RackDiag | `rackdiag` | PNG | 服务器机架 |
| 数字时序图 | WaveDrom | `wavedrom` | PNG | 电子工程时序 |
| 位字段图 | Bytefield | `bytefield` | PNG | 数据格式说明 |

---

**渲染命令（统一通过 Kroki 自建服务）：**
```bash
PYTHON=$(bash .claude/skills/diagram-generator/scripts/find-python.sh)
$PYTHON .claude/skills/diagram-generator/scripts/render_diagram.py --type <kroki类型> --file input.xxx --output docs/images/xxx.png
```

**说明：**
- 所有图表源文件保存到 `docs/images/src/` 目录
- 渲染后的图片保存到 `docs/images/` 目录
- **D2 通过 Kroki 只支持 SVG 输出**，如需 PNG 需使用本地 D2 二进制文件
- **活动图/流程图/泳道图**：生成前必须询问用户选择 D2 或 PlantUML

---

## ✅ 标准活动图模板（D2 + ELK）

> 用于需求说明书「（二）用户操作流程」章节，只描述用户行为和系统可见反馈，**禁止出现技术词汇**。

```d2
direction: down

start: 进入[功能名]页面 {
  shape: oval
  style.fill: "#e8f5e9"
}

step1: 查看[数据列表]\n(默认展示全部数据) {
  shape: rectangle
  style.fill: "#e3f2fd"
}

choose: 选择操作 {
  shape: diamond
  style.fill: "#fff3e0"
}

# 分支一：新增
add_click: 点击【新增】按钮 {
  shape: rectangle
  style.fill: "#e3f2fd"
}

add_fill: 填写[表单字段] {
  shape: rectangle
  style.fill: "#e3f2fd"
}

add_check: 数据验证 {
  shape: diamond
  style.fill: "#fff3e0"
}

add_success: 保存成功\n刷新列表 {
  shape: rectangle
  style.fill: "#d5e8d4"
}

add_fail: 显示错误提示\n停留在表单 {
  shape: rectangle
  style.fill: "#fce4ec"
}

# 分支二：编辑
edit_click: 点击【编辑】按钮 {
  shape: rectangle
  style.fill: "#e3f2fd"
}

edit_fill: 修改[表单字段] {
  shape: rectangle
  style.fill: "#e3f2fd"
}

edit_success: 保存成功\n刷新列表 {
  shape: rectangle
  style.fill: "#d5e8d4"
}

# 分支三：删除
delete_click: 点击【删除】按钮 {
  shape: rectangle
  style.fill: "#e3f2fd"
}

delete_confirm: 二次确认弹窗 {
  shape: diamond
  style.fill: "#fff3e0"
}

delete_success: 删除成功\n刷新列表 {
  shape: rectangle
  style.fill: "#d5e8d4"
}

end: 结束 {
  shape: oval
  style.fill: "#e8f5e9"
}

# 连接
start -> step1
step1 -> choose

choose -> add_click: 新增
choose -> edit_click: 编辑
choose -> delete_click: 删除

# 新增流程
add_click -> add_fill
add_fill -> add_check
add_check -> add_success: 验证通过
add_check -> add_fail: 验证失败
add_fail -> add_fill: 重新填写
add_success -> end

# 编辑流程
edit_click -> edit_fill
edit_fill -> edit_success
edit_success -> end

# 删除流程
delete_click -> delete_confirm
delete_confirm -> delete_success: 确认
delete_confirm -> end: 取消
delete_success -> end
```

**活动图颜色规范：**
- 开始/结束节点：`style.fill: "#e8f5e9"`（绿色椭圆）
- 普通步骤：`style.fill: "#e3f2fd"`（蓝色矩形）
- 判断节点：`style.fill: "#fff3e0"`（橙色菱形）
- 成功结果：`style.fill: "#d5e8d4"`（绿色矩形）
- 失败/错误结果：`style.fill: "#fce4ec"`（红色矩形）

**活动图禁止词汇（❌ 不能出现）：**
- 调用接口、API请求、接口调用结果
- 发送请求、数据库查询、前端/后端处理
- 返回数据、响应结果

**活动图正确写法（✅ 应该这样写）：**
- ❌ "调用消警接口" → ✅ "提交消警"
- ❌ "接口调用结果？" → ✅ "操作是否成功？"
- ❌ "后端返回数据" → ✅ "系统显示成功提示"

---

## ✅ 标准时序图模板（PlantUML）

> 用于需求说明书「（三）功能设计 > 系统交互时序」章节，描述前后端技术交互。

```plantuml
@startuml
skinparam backgroundColor #FFFFFF
skinparam sequenceMessageAlign center

actor 用户
participant "[功能名]页面"
participant "后端服务"
database "数据库"

== 查看列表流程 ==

用户 -> "[功能名]页面": 进入[功能名]页面
activate "[功能名]页面"
"[功能名]页面" -> "后端服务": 请求[数据]列表\n(携带默认查询参数)
activate "后端服务"
"后端服务" -> "数据库": 查询[数据]
activate "数据库"
"数据库" --> "后端服务": 返回[数据]列表
deactivate "数据库"
"后端服务" --> "[功能名]页面": 返回列表数据
deactivate "后端服务"
"[功能名]页面" --> 用户: 展示[数据]列表
deactivate "[功能名]页面"

== 新增流程 ==

用户 -> "[功能名]页面": 点击【新增】，填写表单
用户 -> "[功能名]页面": 点击【保存】
activate "[功能名]页面"
"[功能名]页面" -> "后端服务": 提交新增请求\n(携带表单数据)
activate "后端服务"
"后端服务" -> "数据库": 插入新记录
activate "数据库"
"数据库" --> "后端服务": 返回插入结果
deactivate "数据库"
"后端服务" --> "[功能名]页面": 返回成功响应
deactivate "后端服务"
"[功能名]页面" --> 用户: 显示成功提示\n刷新列表
deactivate "[功能名]页面"

== 编辑流程 ==

用户 -> "[功能名]页面": 点击【编辑】按钮
activate "[功能名]页面"
"[功能名]页面" -> "后端服务": 请求[数据]详情
activate "后端服务"
"后端服务" -> "数据库": 查询[数据]详情
activate "数据库"
"数据库" --> "后端服务": 返回详情数据
deactivate "数据库"
"后端服务" --> "[功能名]页面": 返回详情数据
deactivate "后端服务"
"[功能名]页面" --> 用户: 打开编辑弹窗\n回显数据
deactivate "[功能名]页面"

用户 -> "[功能名]页面": 修改数据，点击【保存】
activate "[功能名]页面"
"[功能名]页面" -> "后端服务": 提交更新请求
activate "后端服务"
"后端服务" -> "数据库": 更新记录
activate "数据库"
"数据库" --> "后端服务": 返回更新结果
deactivate "数据库"
"后端服务" --> "[功能名]页面": 返回成功响应
deactivate "后端服务"
"[功能名]页面" --> 用户: 显示成功提示\n刷新列表
deactivate "[功能名]页面"

== 删除流程 ==

用户 -> "[功能名]页面": 点击【删除】，确认弹窗
activate "[功能名]页面"
"[功能名]页面" -> "后端服务": 提交删除请求
activate "后端服务"
"后端服务" -> "数据库": 软删除记录
activate "数据库"
"数据库" --> "后端服务": 返回删除结果
deactivate "数据库"
"后端服务" --> "[功能名]页面": 返回成功响应
deactivate "后端服务"
"[功能名]页面" --> 用户: 显示成功提示\n刷新列表
deactivate "[功能名]页面"

@enduml
```

**时序图规范：**
- 参与者固定为4个：`actor 用户`、`participant "[功能名]页面"`、`participant "后端服务"`、`database "数据库"`
- ⚠️ **禁止使用英文别名**：不使用 `as Frontend`、`as Backend`、`as DB`，直接使用中文名称
- 在消息中引用参与者时，使用双引号包裹中文名称（如 `"[功能名]页面"`、`"后端服务"`、`"数据库"`）
- 每个独立业务流程用 `== 流程名称 ==` 分组
- 激活/释放用 `activate` / `deactivate` 成对出现
- 用户→前端用 `->`，前端→后端用 `->`，返回用 `-->`
- `skinparam backgroundColor #FFFFFF` 和 `skinparam sequenceMessageAlign center` 必须保留

---

