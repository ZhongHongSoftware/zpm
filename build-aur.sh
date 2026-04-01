#!/bin/bash
#
# ZPM AUR 包构建脚本
# 用于构建和发布 AUR 包
#

set -e

PKGNAME="zpm"
PKGVER="1.0.0"
PKGREL="1"

echo "=========================================="
echo "ZPM AUR 包构建脚本"
echo "=========================================="

# 检查依赖
check_deps() {
    echo "检查依赖..."
    local deps=("tar" "gzip" "makepkg")
    for dep in "${deps[@]}"; do
        if ! command -v "$dep" &> /dev/null; then
            echo "错误: 未找到 $dep"
            exit 1
        fi
    done
    echo "依赖检查通过"
}

# 清理旧文件
clean_old() {
    echo "清理旧文件..."
    rm -rf "${PKGNAME}-${PKGVER}/"
    rm -f "${PKGNAME}-${PKGVER}.tar.gz"
    rm -f "${PKGNAME}-${PKGVER}-${PKGREL}-any.pkg.tar.zst"
    echo "清理完成"
}

# 创建源码压缩包
create_archive() {
    echo "创建源码压缩包..."
    mkdir -p "${PKGNAME}-${PKGVER}"

    # 复制文件（使用 rsync 风格的复制，忽略错误）
    for item in bin lib config docs examples install.sh LICENSE Makefile PKGBUILD README.md .SRCINFO; do
        if [[ -e "$item" ]]; then
            cp -r "$item" "${PKGNAME}-${PKGVER}/" 2>/dev/null || true
        fi
    done

    # 创建压缩包
    tar -czf "${PKGNAME}-${PKGVER}.tar.gz" "${PKGNAME}-${PKGVER}"

    echo "源码压缩包已创建: ${PKGNAME}-${PKGVER}.tar.gz"
    ls -lh "${PKGNAME}-${PKGVER}.tar.gz"
}

# 计算校验和
calculate_checksum() {
    echo "计算校验和..."
    local checksum
    checksum=$(sha256sum "${PKGNAME}-${PKGVER}.tar.gz" | awk '{print $1}')
    echo "SHA256: ${checksum}"

    # 更新 PKGBUILD
    sed -i "s/sha256sums=('SKIP')/sha256sums=('${checksum}')/" PKGBUILD
    echo "PKGBUILD 已更新"
}

# 构建包
build_package() {
    echo "构建 Arch 包..."
    makepkg -sf

    echo ""
    echo "构建完成!"
    ls -lh "${PKGNAME}-${PKGVER}-${PKGREL}-any.pkg.tar.zst" 2>/dev/null || ls -lh *.pkg.tar.zst
}

# 安装包
install_package() {
    echo ""
    read -rp "是否安装构建好的包? [y/N] " confirm
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        sudo pacman -U "${PKGNAME}-${PKGVER}-${PKGREL}-any.pkg.tar.zst"
    fi
}

# 主函数
main() {
    check_deps
    clean_old
    create_archive
    calculate_checksum
    build_package
    install_package

    echo ""
    echo "=========================================="
    echo "构建完成!"
    echo "=========================================="
}

# 运行
main "$@"
