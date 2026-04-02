#!/bin/bash

# D2 自动安装脚本（支持多镜像源，优先二进制下载）
# 用法: bash auto_install_d2.sh

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
BIN_DIR="$SKILL_DIR/bin"
SMART_DOWNLOAD="$SCRIPT_DIR/../../common/scripts/smart_download.sh"

# 创建 bin 目录
mkdir -p "$BIN_DIR"

# 检测操作系统和架构
OS=$(uname -s | tr '[:upper:]' '[:lower:]')
ARCH=$(uname -m)

# 转换架构名称
case "$ARCH" in
    x86_64)
        ARCH="amd64"
        ;;
    aarch64|arm64)
        ARCH="arm64"
        ;;
esac

# D2 版本
D2_VERSION="v0.7.1"
D2_ARCHIVE="d2-${OS}-${ARCH}.tar.gz"
D2_URL="https://github.com/terrastruct/d2/releases/download/${D2_VERSION}/${D2_ARCHIVE}"

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📦 D2 自动安装脚本"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "系统: $OS"
echo "架构: $ARCH"
echo "版本: $D2_VERSION"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# 检查是否已安装
if [ -f "$BIN_DIR/d2" ]; then
    echo "✅ D2 已安装在: $BIN_DIR/d2"
    "$BIN_DIR/d2" --version
    exit 0
fi

# ─────────────────────────────────────────────
# 策略一：直接下载预编译二进制（多镜像源重试）
# ─────────────────────────────────────────────
install_via_binary() {
    echo "📥 策略一：下载预编译二进制..."

    local TMP_ARCHIVE="/tmp/$D2_ARCHIVE"
    local TMP_DIR="/tmp/d2-extract-$$"

    # 清理旧文件
    rm -f "$TMP_ARCHIVE"
    rm -rf "$TMP_DIR"
    mkdir -p "$TMP_DIR"

    # 多镜像源列表
    local MIRRORS=(
        "https://mirror.ghproxy.com/"
        "https://ghps.cc/"
        "https://github.moeyy.xyz/"
        ""
    )

    local DOWNLOADED=false
    for MIRROR in "${MIRRORS[@]}"; do
        local DOWNLOAD_URL="${MIRROR}${D2_URL}"
        if [ -z "$MIRROR" ]; then
            echo "   🌐 尝试官方源..."
        else
            echo "   🚀 尝试镜像: $(echo $MIRROR | sed 's|https://||;s|/||')"
        fi

        if curl -L --connect-timeout 15 --max-time 60 \
            --progress-bar \
            -o "$TMP_ARCHIVE" \
            "$DOWNLOAD_URL" 2>/dev/null; then
            if [ -s "$TMP_ARCHIVE" ]; then
                # 验证是否为有效 tar.gz
                if file "$TMP_ARCHIVE" 2>/dev/null | grep -q -E "gzip|tar"; then
                    echo "   ✅ 下载成功"
                    DOWNLOADED=true
                    break
                else
                    echo "   ❌ 文件格式无效，尝试下一个镜像..."
                    rm -f "$TMP_ARCHIVE"
                fi
            else
                echo "   ❌ 文件为空"
                rm -f "$TMP_ARCHIVE"
            fi
        else
            echo "   ❌ 连接失败"
        fi
    done

    if [ "$DOWNLOADED" = false ]; then
        echo "   ❌ 所有镜像源均失败"
        rm -rf "$TMP_DIR"
        return 1
    fi

    # 解压
    echo "   📦 解压文件..."
    if tar -xzf "$TMP_ARCHIVE" -C "$TMP_DIR" 2>/dev/null; then
        local D2_BIN
        D2_BIN=$(find "$TMP_DIR" -name "d2" -type f 2>/dev/null | head -1)

        if [ -n "$D2_BIN" ]; then
            cp "$D2_BIN" "$BIN_DIR/d2"
            chmod +x "$BIN_DIR/d2"

            # macOS Gatekeeper 解除隔离
            if [[ "$OS" == "darwin" ]]; then
                xattr -d com.apple.quarantine "$BIN_DIR/d2" 2>/dev/null || true
            fi

            # 验证可执行
            if "$BIN_DIR/d2" --version &>/dev/null; then
                echo "   ✅ 二进制安装成功: $BIN_DIR/d2"
                rm -f "$TMP_ARCHIVE"
                rm -rf "$TMP_DIR"
                return 0
            else
                echo "   ❌ 二进制无法执行"
                rm -f "$BIN_DIR/d2"
            fi
        else
            echo "   ❌ 解压后找不到 d2 二进制"
        fi
    else
        echo "   ❌ 解压失败"
    fi

    rm -f "$TMP_ARCHIVE"
    rm -rf "$TMP_DIR"
    return 1
}

# ─────────────────────────────────────────────
# 策略二：Homebrew 安装（macOS 备选）
# ─────────────────────────────────────────────
install_via_brew() {
    if [[ "$OS" != "darwin" ]]; then
        return 1
    fi

    echo "📥 策略二：尝试 Homebrew 安装..."

    # 检查 brew 是否存在
    if ! command -v brew &>/dev/null; then
        echo "   ⚠️  Homebrew 未安装，跳过"
        return 1
    fi

    echo "   🍺 执行 brew install d2..."
    if brew install d2 2>&1 | tail -5; then
        local BREW_D2
        BREW_D2=$(command -v d2 2>/dev/null)
        if [ -n "$BREW_D2" ]; then
            # 复制到 bin 目录保持路径统一
            cp "$BREW_D2" "$BIN_DIR/d2"
            chmod +x "$BIN_DIR/d2"
            echo "   ✅ Homebrew 安装成功"
            return 0
        fi
    fi

    echo "   ❌ Homebrew 安装失败"
    return 1
}

# ─────────────────────────────────────────────
# 策略三：go install 编译安装（最后手段）
# ─────────────────────────────────────────────
install_via_go() {
    echo "📥 策略三：尝试 go install 编译安装..."

    if ! command -v go &>/dev/null; then
        echo "   ⚠️  Go 未安装，跳过"
        return 1
    fi

    echo "   🔨 执行 go install oss.terrastruct.com/d2@${D2_VERSION}..."
    if GOBIN="$BIN_DIR" go install "oss.terrastruct.com/d2@${D2_VERSION}" 2>&1 | tail -5; then
        if [ -f "$BIN_DIR/d2" ] && "$BIN_DIR/d2" --version &>/dev/null; then
            echo "   ✅ go install 成功"
            return 0
        fi
    fi

    echo "   ❌ go install 失败"
    return 1
}

# ─────────────────────────────────────────────
# 按优先级依次尝试，任一成功即退出
# ─────────────────────────────────────────────
if install_via_binary; then
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "✅ D2 安装完成！"
    "$BIN_DIR/d2" --version
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    exit 0
fi

echo ""
if install_via_brew; then
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "✅ D2 安装完成！"
    "$BIN_DIR/d2" --version
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    exit 0
fi

echo ""
if install_via_go; then
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "✅ D2 安装完成！"
    "$BIN_DIR/d2" --version
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    exit 0
fi

# 全部失败
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "❌ D2 安装失败，所有策略均已尝试："
echo "   策略一：多镜像源下载二进制 - 失败"
echo "   策略二：Homebrew 安装 - 失败"
echo "   策略三：go install 编译 - 失败"
echo ""
echo "💡 手动安装方式："
echo "   1. 配置代理后重试：export https_proxy=http://127.0.0.1:7890"
echo "   2. 手动下载：$D2_URL"
echo "      解压后将 d2 复制到：$BIN_DIR/d2"
echo "   3. brew install d2（需先安装 Homebrew）"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
exit 1
