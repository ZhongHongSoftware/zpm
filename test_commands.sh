#!/bin/bash
#
# ZPM 命令测试脚本
# 测试各种命令行选项
#

echo "=========================================="
echo "ZPM 命令测试"
echo "=========================================="

# 获取脚本所在目录
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ZPM_BIN="${SCRIPT_DIR}/bin/zpm"

# 测试函数
test_command() {
    local cmd="$1"
    local desc="$2"
    echo ""
    echo "测试: $desc"
    echo "命令: zpm $cmd"
    echo "---"
    $ZPM_BIN $cmd 2>&1 | head -20
    echo "---"
}

echo ""
echo "1. 帮助命令测试"
test_command "-h" "短选项 -h (帮助)"
test_command "--help" "长选项 --help (帮助)"

echo ""
echo "2. 版本命令测试"
test_command "-V" "短选项 -V (版本)"
test_command "--version" "长选项 --version (版本)"

echo ""
echo "3. 列表命令测试"
test_command "-Q" "短选项 -Q (列出已安装包)"
test_command "--list" "长选项 --list"
test_command "--query" "长选项 --query"

echo ""
echo "4. 搜索命令测试"
test_command "-Ss firefox" "短选项 -Ss (搜索 firefox)"
test_command "--search firefox" "长选项 --search (搜索 firefox)"

echo ""
echo "5. 信息命令测试"
test_command "-Si pacman" "短选项 -Si (显示 pacman 信息)"
test_command "--info pacman" "长选项 --info (显示 pacman 信息)"

echo ""
echo "=========================================="
echo "测试完成"
echo "=========================================="
