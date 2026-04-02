#!/bin/bash

# 统一导出脚本包装器
# 调用 common/doc-export 核心逻辑

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
COMMON_EXPORT_SCRIPT="$SCRIPT_DIR/../../common/doc-export/scripts/export-word.sh"

if [ ! -f "$COMMON_EXPORT_SCRIPT" ]; then
    echo "❌ 错误: 未找到通用导出脚本 $COMMON_EXPORT_SCRIPT"
    exit 1
fi

# 转发所有参数
bash "$COMMON_EXPORT_SCRIPT" "$@"
