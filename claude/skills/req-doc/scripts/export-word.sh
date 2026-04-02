#!/bin/bash
# 需求说明书 → Word 导出脚本（调用 common/doc-export）
# 用法：bash .claude/skills/req-doc/scripts/export-word.sh <输入.md> [输出.docx]

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SKILL_DIR="$(dirname "$SCRIPT_DIR")"
COMMON_EXPORT_SCRIPT="$SKILL_DIR/../common/doc-export/scripts/export-word.sh"

# 调用通用的导出脚本
# 它可以自动检测 Python 命令、安装依赖、处理封面、页码、图片、表格样式等
bash "$COMMON_EXPORT_SCRIPT" "$1" "$2"
