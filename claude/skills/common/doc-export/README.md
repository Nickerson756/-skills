# 通用文档导出工具

通用的 Markdown → Word 文档导出工具，基于 Python + Pandoc，支持自动样式配置和封面生成。

## 功能特性

- ✅ 自动从 Markdown YAML frontmatter 读取文档标题
- ✅ 统一的样式配置（字体、字号、间距、颜色）
- ✅ 代码块自动转换为单元格表格
- ✅ 图片自动居中
- ✅ 表头样式自动应用
- ✅ 自动生成目录
- ✅ 自动添加页码
- ✅ 支持样式模板（reference.docx）
- ✅ 自动检测并安装依赖（macOS/Windows/Linux）

## 使用方法

### 基本用法

```bash
bash .claude/skills/common/doc-export/scripts/export-word.sh <输入.md> [输出.docx]
```

### 示例

```bash
# 导出需求说明书（自动生成文件名）
bash .claude/skills/common/doc-export/scripts/export-word.sh docs/需求说明书.md

# 导出测试用例
bash .claude/skills/common/doc-export/scripts/export-word.sh docs/测试用例.md

# 导出操作手册
bash .claude/skills/common/doc-export/scripts/export-word.sh docs/操作手册.md

# 指定输出文件名
bash .claude/skills/common/doc-export/scripts/export-word.sh 输入.md 输出.docx
```

## 文件名自动生成

脚本会从 Markdown 文档信息表中读取以下字段：

```markdown
| 编制日期 | 2024-03-30 |
| 项目名称 | 危险厂区巡检系统 |
| 文档版本 | V1.0 |

---
title: "需求说明书"
---
```

自动生成文件名：`20240330-危险厂区巡检系统-需求说明书-V1.0.docx`

格式：`YYYYMMDD-{项目名称}-{文档类型}-{版本号}.docx`

## Markdown 文件要求

文档必须包含 YAML frontmatter，至少包含 `title` 字段：

```yaml
---
title: "需求说明书"
subtitle: "[项目名称]\n\n[客户名称]"
author: "编制单位：[编制单位名称]"
date: "[年月]"
lang: zh-CN
toc: true
toc-depth: 3
numbersections: false
geometry: "left=3.17cm,right=3.17cm,top=2.54cm,bottom=2.54cm"
---
```

## 样式配置

样式配置文件位于 `config/style_config.py`，包含：

- 封面页样式（Title、Subtitle、Author、Date）
- 正文样式（Normal、Heading 1-6）
- 列表样式（List Paragraph、List Bullet、List Number）
- 特殊样式（Quote、Caption、Source Code）
- 目录样式（TOC Heading、TOC 1-3）
- 表格样式（边框、内边距、表头、内容）

修改样式后运行以下命令更新模板：

```bash
python3 .claude/skills/common/doc-export/scripts/create-cover-template.py \
  .claude/skills/common/doc-export/assets/reference.docx
```

## 系统依赖

导出脚本会自动检测并安装以下依赖：

- Python 3.7+
- Pandoc
- python-docx

**⚠️ 核心原则：**
1. **只使用 Pandoc + Python 导出 Word**，不使用其他工具
2. **安装失败时，持续重试直到成功**，不使用备用方案
3. **Windows 和 Mac 逻辑完全分离**，避免混淆

---

### 🪟 Windows 环境

**Python 命令：** `python`（不是 `python3`）

**自动安装流程：**
1. 检测 winget 或 Chocolatey 包管理器
2. 如果两者都未安装，提示手动安装 Chocolatey
3. 使用包管理器安装 Python 和 Pandoc
4. 使用 `pip` 安装 python-docx（不是 `pip3`）
5. 安装失败时自动重试，直到成功

**手动安装方法（如果自动安装失败）：**

```powershell
# 使用 Chocolatey
choco install python3 pandoc
pip install python-docx

# 使用 winget
winget install Python.Python.3
winget install Pandoc.Pandoc
pip install python-docx

# 或者手动下载安装
# Python: https://www.python.org/downloads/
# Pandoc: https://github.com/jgm/pandoc/releases
# 安装时勾选 "Add Python to PATH"
pip install python-docx
```

---

### 🍎 macOS 环境

**Python 命令：** `python3`（不是 `python`）

**自动安装流程：**
1. 检测 Homebrew 是否已安装
2. 如果 Homebrew 未安装，先自动安装 Homebrew
3. 使用 Homebrew 安装 Python 3 和 Pandoc
4. 使用 `pip3` 安装 python-docx（不是 `pip`）
5. 安装失败时自动重试，直到成功

**手动安装方法（如果自动安装失败）：**

```bash
# 使用 Homebrew
brew install python3 pandoc
pip3 install python-docx
```

---

### 🐧 Linux 环境

**Python 命令：** `python3`（不是 `python`）

**自动安装流程：**
1. 使用系统包管理器（apt/yum/pacman）安装 Python 3 和 Pandoc
2. 使用 `pip3` 安装 python-docx
3. 安装失败时自动重试，直到成功

**手动安装方法（如果自动安装失败）：**

```bash
# Ubuntu/Debian
sudo apt-get update
sudo apt-get install -y python3 python3-pip pandoc
pip3 install python-docx

# CentOS/RHEL
sudo yum install -y python3 python3-pip pandoc
pip3 install python-docx

# Arch Linux
sudo pacman -S python python-pip pandoc
pip3 install python-docx
```

---

### ⚠️ 关键规则

1. **禁止使用备用工具**：
   - ❌ 不使用 LibreOffice、docx-cli 等其他导出工具
   - ✅ 只使用 Pandoc + Python 导出 Word

2. **安装失败时的处理**：
   - ❌ 不切换到其他工具
   - ✅ 告知用户："依赖安装失败，正在重试..."
   - ✅ 提供详细的错误信息和解决方案
   - ✅ 持续重试直到成功

3. **Python 命令差异**：
   - Windows：`python` 和 `pip`
   - macOS/Linux：`python3` 和 `pip3`

4. **脚本调用示例**：
   ```bash
   # Windows
   python .claude/skills/common/doc-export/scripts/create-cover-template.py reference.docx

   # macOS/Linux
   python3 .claude/skills/common/doc-export/scripts/create-cover-template.py reference.docx
   ```

## 目录结构

```
doc-export/
├── README.md              # 本文件
├── config/
│   └── style_config.py    # 样式配置文件
├── scripts/
│   ├── export-word.sh     # 主导出脚本（支持自动安装依赖）
│   ├── create-cover-template.py
│   ├── adjust-cover-page.py
│   ├── center-images.py
│   ├── apply-table-header-style.py
│   ├── convert-code-to-table.py
│   ├── toc-title-filter.lua
│   └── image-resize.lua
└── assets/
    └── reference.docx     # Word 样式模板
```

## 支持的文档类型

- 需求说明书（req-doc）
- 测试用例（pm-test-cases）
- 操作手册（pm-operation-manual）
- 其他任何包含 YAML frontmatter 的 Markdown 文档
