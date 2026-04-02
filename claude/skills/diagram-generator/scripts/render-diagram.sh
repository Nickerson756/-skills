#!/bin/bash
# Windows 友好的图表渲染脚本包装器
# 自动查找 Python 并调用渲染脚本

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# 查找 Python
PYTHON_CMD=$("$SCRIPT_DIR/find-python.sh")

if [ $? -ne 0 ]; then
  echo "❌ 未找到 Python，请先安装 Python 3"
  echo "   下载地址：https://www.python.org/downloads/"
  exit 1
fi

echo "🐍 使用 Python: $PYTHON_CMD"

# 调用渲染脚本
"$PYTHON_CMD" "$SCRIPT_DIR/render_diagram.py" "$@"
