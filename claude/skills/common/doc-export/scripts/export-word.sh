#!/bin/bash
# 通用文档 → Word 导出脚本
# 用法：bash .claude/skills/common/doc-export/scripts/export-word.sh <输入.md> [输出.docx]

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
COMMON_DIR="$(dirname "$SCRIPT_DIR")"
REFERENCE_DOC="$COMMON_DIR/assets/reference.docx"
LOG_FILE="/tmp/doc-export-$(date +%Y%m%d-%H%M%S).log"

# 启用日志记录
exec 1> >(tee -a "$LOG_FILE")
exec 2>&1

INPUT="$1"
FALLBACK_OUTPUT="$2"

if [ -z "$INPUT" ]; then
  echo "❌ 用法: bash $0 <输入.md> [备用输出.docx]"
  exit 1
fi

if [ ! -f "$INPUT" ]; then
  echo "❌ 找不到输入文件: $INPUT"
  exit 1
fi

# 统一输出到 docs 目录
OUTPUT_DIR="docs"

# 如果 docs 目录不存在，创建它
if [ ! -d "$OUTPUT_DIR" ]; then
  mkdir -p "$OUTPUT_DIR"
  echo "📁 创建输出目录：$OUTPUT_DIR"
fi

# 严格从文档信息表中读取字段，自动组装输出文件名
# 格式：YYYYMMDD-{项目名称}-需求说明书-V{版本号}.docx
EDIT_DATE=$(grep -oE '\| *编制日期 *\| *[^|]+\|' "$INPUT" | head -1 | sed 's/|//g;s/编制日期//;s/^ *//;s/ *$//')
PROJ_NAME=$(grep -oE '\| *项目名称 *\| *[^|]+\|' "$INPUT" | head -1 | sed 's/|//g;s/项目名称//;s/^ *//;s/ *$//')
DOC_VER=$(grep -oE '\| *文档版本 *\| *[Vv][0-9]+\.[0-9.]+' "$INPUT" | grep -oE '[Vv][0-9]+\.[0-9.]+' | head -1)
DOC_TYPE=$(grep -oE '^title: *"[^"]+"' "$INPUT" | sed 's/title: *"//;s/"//')

# 将日期格式从 YYYY-MM-DD 转换为 YYYYMMDD
DATE_FORMATTED=$(echo "$EDIT_DATE" | sed 's/-//g')

if [ -n "$DATE_FORMATTED" ] && [ -n "$PROJ_NAME" ] && [ -n "$DOC_VER" ] && [ -n "$DOC_TYPE" ]; then
  OUTPUT="${OUTPUT_DIR}/${DATE_FORMATTED}-${PROJ_NAME}-${DOC_TYPE}-${DOC_VER}.docx"
  echo "📋 输出文件名（从文档信息自动生成）："
  echo "   编制日期：$EDIT_DATE → $DATE_FORMATTED"
  echo "   项目名称：$PROJ_NAME"
  echo "   文档类型：$DOC_TYPE"
  echo "   文档版本：$DOC_VER"
  echo "   输出目录：$OUTPUT_DIR/"
elif [ -n "$FALLBACK_OUTPUT" ]; then
  OUTPUT="$FALLBACK_OUTPUT"
  echo "⚠️ 文档信息字段不完整，使用备用文件名：$OUTPUT"
else
  # 使用输入文件名，但输出到 docs 目录
  FILENAME=$(basename "${INPUT%.md}.docx")
  OUTPUT="${OUTPUT_DIR}/${FILENAME}"
  echo "⚠️ 文档信息字段不完整，使用默认文件名：$OUTPUT"
fi

echo "📝 日志文件：$LOG_FILE"
echo ""

# 检查依赖
echo "🔍 检查依赖..."

# 检查并安装包管理器
if [[ "$OSTYPE" == "darwin"* ]]; then
  if ! command -v brew &> /dev/null; then
    echo "❌ 未检测到 Homebrew"
    echo "📦 正在安装 Homebrew（可能需要 3-5 分钟）..."
    if /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"; then
      echo "✅ Homebrew 安装完成"
    else
      echo "❌ Homebrew 安装失败，请手动安装："
      echo "   /bin/bash -c \"\$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\""
      exit 1
    fi
  fi
elif [[ "$OSTYPE" == "msys" || "$OSTYPE" == "win32" ]]; then
  # 优先使用 winget（Windows 10+ 自带）
  if command -v winget &> /dev/null; then
    PKG_MANAGER="winget"
  elif command -v choco &> /dev/null; then
    PKG_MANAGER="choco"
  else
    echo "❌ 未检测到 winget 或 Chocolatey"
    echo "📦 请手动安装 Chocolatey："
    echo "   以管理员身份运行 PowerShell，执行："
    echo "   Set-ExecutionPolicy Bypass -Scope Process -Force; [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072; iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))"
    exit 1
  fi
fi

# 检测操作系统并设置 Python 命令
if [[ "$OSTYPE" == "darwin"* ]]; then
  PYTHON_CMD="python3"
  OS_TYPE="macOS"
elif [[ "$OSTYPE" == "msys" || "$OSTYPE" == "win32" ]]; then
  PYTHON_CMD="python"
  OS_TYPE="Windows"
else
  PYTHON_CMD="python3"
  OS_TYPE="Linux"
fi

echo "🖥️  操作系统：$OS_TYPE"
echo "🐍 Python 命令：$PYTHON_CMD"
echo ""

# 检查 Python 版本
if ! command -v $PYTHON_CMD &> /dev/null; then
  echo "❌ 未检测到 Python 3"
  if [[ "$OS_TYPE" == "macOS" ]]; then
    echo "📦 正在通过 Homebrew 安装 Python 3..."
    brew install python3
  elif [[ "$OS_TYPE" == "Windows" ]]; then
    echo "📦 正在安装 Python 3..."
    if command -v winget &> /dev/null; then
      winget install Python.Python.3 --silent
    else
      choco install python -y
    fi
  fi
else
  PYTHON_VERSION=$($PYTHON_CMD --version 2>&1 | sed -n 's/Python \([0-9]*\.[0-9]*\).*/\1/p')
  echo "✅ Python 3 版本：${PYTHON_VERSION:-"detected"}"
fi

# 检查 Pandoc
if ! command -v pandoc &> /dev/null; then
  echo "❌ 未检测到 Pandoc"
  if [[ "$OSTYPE" == "darwin"* ]]; then
    echo "📦 正在通过 Homebrew 安装 Pandoc（可能需要 1-3 分钟）..."
    if brew install pandoc 2>&1 | grep -v "^==>"; then
      echo "✅ Pandoc 安装完成"
    else
      echo "❌ Pandoc 安装失败"
      exit 1
    fi
  elif [[ "$OSTYPE" == "msys" || "$OSTYPE" == "win32" ]]; then
    echo "📦 正在安装 Pandoc（可能需要 2-3 分钟）..."
    if [ "$PKG_MANAGER" = "winget" ]; then
      winget install Pandoc.Pandoc --silent
    else
      choco install pandoc -y
    fi
    echo "✅ Pandoc 安装完成，请重新运行此脚本"
    exit 0
  else
    echo "📦 正在安装 Pandoc..."
    if sudo apt update && sudo apt install -y pandoc; then
      echo "✅ Pandoc 安装完成"
    else
      echo "❌ Pandoc 安装失败"
      exit 1
    fi
  fi
else
  echo "✅ Pandoc 已安装"
fi

# 检查 Python 依赖
if ! $PYTHON_CMD -c "import docx" &> /dev/null; then
  echo "❌ 未检测到 python-docx 库"
  echo "📦 正在安装 python-docx（可能需要 30 秒）..."

  if [[ "$OS_TYPE" == "macOS" || "$OS_TYPE" == "Linux" ]]; then
    # macOS 和 Linux 使用 pip3
    if pip3 install python-docx 2>&1 | tail -5; then
      echo "✅ python-docx 安装完成"
    else
      echo "❌ python-docx 安装失败，可能原因："
      echo "   1. 网络连接问题"
      echo "   2. pip 需要更新：pip3 install --upgrade pip"
      echo ""
      echo "⚠️ 正在重试安装..."
      pip3 install --upgrade pip
      pip3 install python-docx
      if [ $? -ne 0 ]; then
        echo "❌ 重试失败，请手动安装："
        echo "   pip3 install python-docx"
        exit 1
      fi
    fi
  else
    # Windows 使用 pip
    if pip install python-docx 2>&1 | tail -5; then
      echo "✅ python-docx 安装完成"
    else
      echo "❌ python-docx 安装失败，可能原因："
      echo "   1. 网络连接问题"
      echo "   2. pip 需要更新：python -m pip install --upgrade pip"
      echo ""
      echo "⚠️ 正在重试安装..."
      python -m pip install --upgrade pip
      pip install python-docx
      if [ $? -ne 0 ]; then
        echo "❌ 重试失败，请手动安装："
        echo "   pip install python-docx"
        exit 1
      fi
    fi
  fi
else
  echo "✅ python-docx 已安装"
fi

echo "✅ 所有依赖检查通过"
echo ""

echo "🔄 正在更新样式模板..."
$PYTHON_CMD "$SCRIPT_DIR/create-cover-template.py" "$REFERENCE_DOC" > /dev/null

echo "📄 正在导出 Word..."
echo "   输入: $INPUT"
echo "   输出: $OUTPUT"
echo "   模板: $REFERENCE_DOC"

pandoc "$INPUT" \
  --from markdown \
  --to docx \
  --reference-doc="$REFERENCE_DOC" \
  --toc \
  --toc-depth=3 \
  --resource-path="$(dirname "$INPUT")" \
  --lua-filter="$SCRIPT_DIR/toc-title-filter.lua" \
  --lua-filter="$SCRIPT_DIR/image-resize.lua" \
  -o "$OUTPUT"

echo "📝 添加页码..."
$PYTHON_CMD "$SCRIPT_DIR/adjust-cover-page.py" "$OUTPUT"

echo "📝 设置图片居中..."
$PYTHON_CMD "$SCRIPT_DIR/center-images.py" "$OUTPUT"

echo "📝 应用表头样式..."
$PYTHON_CMD "$SCRIPT_DIR/apply-table-header-style.py" "$OUTPUT"

echo "📝 转换代码块为表格..."
$PYTHON_CMD "$SCRIPT_DIR/convert-code-to-table.py" "$OUTPUT"

echo "✅ 导出完成: $OUTPUT"
