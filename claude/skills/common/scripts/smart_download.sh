#!/bin/bash

# 智能下载脚本 - 自动尝试多个镜像源
# 用法: bash smart_download.sh <github_url> <output_file>

set -e

GITHUB_URL="$1"
OUTPUT_FILE="$2"

if [ -z "$GITHUB_URL" ] || [ -z "$OUTPUT_FILE" ]; then
    echo "用法: $0 <github_url> <output_file>"
    exit 1
fi

# 定义镜像源列表（按优先级排序）
MIRRORS=(
    "https://mirror.ghproxy.com/"
    "https://ghps.cc/"
    "https://github.moeyy.xyz/"
    ""  # 最后尝试原始 URL
)

echo "📥 开始下载: $(basename $OUTPUT_FILE)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# 尝试每个镜像源
for MIRROR in "${MIRRORS[@]}"; do
    DOWNLOAD_URL="${MIRROR}${GITHUB_URL}"

    if [ -z "$MIRROR" ]; then
        echo "🌐 尝试官方源..."
    else
        MIRROR_NAME=$(echo "$MIRROR" | sed 's|https://||;s|/||')
        echo "🚀 尝试镜像: $MIRROR_NAME"
    fi

    # 尝试下载（超时 30 秒）
    if curl -L --connect-timeout 10 --max-time 30 \
        --progress-bar \
        -o "$OUTPUT_FILE" \
        "$DOWNLOAD_URL" 2>/dev/null; then

        # 验证文件是否下载成功（大小 > 0）
        if [ -s "$OUTPUT_FILE" ]; then
            FILE_SIZE=$(ls -lh "$OUTPUT_FILE" | awk '{print $5}')
            echo "✅ 下载成功！文件大小: $FILE_SIZE"
            echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
            exit 0
        else
            echo "❌ 下载失败（文件为空）"
            rm -f "$OUTPUT_FILE"
        fi
    else
        echo "❌ 下载失败（连接超时或网络错误）"
    fi

    echo ""
done

echo "❌ 所有镜像源均下载失败"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "💡 建议："
echo "1. 检查网络连接"
echo "2. 配置代理: export https_proxy=http://127.0.0.1:7890"
echo "3. 手动下载: $GITHUB_URL"
exit 1
