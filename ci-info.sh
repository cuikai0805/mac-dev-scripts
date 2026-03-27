#!/bin/bash
# CI/CD 信息提取脚本
# 用法: ci-info.sh <项目关键词> <分支名>
# 输出：概要、Jira单号、服务、分支

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# 项目路径映射
get_project_path() {
    local keyword="$1"
    case "$keyword" in
        "mp") echo "/Users/c./Desktop/volvo/volvo-direct-selling-mp" ;;
        "mini") echo "/Users/c./Desktop/volvo/volvo-world-mini" ;;
        "mweb") echo "/Users/c./Desktop/volvo/my-volvo-app-web" ;;
        "活动") echo "/Users/c./Desktop/volvo/volvo-onlineactivity-h5" ;;
        "二手车") echo "/Users/c./Desktop/volvo/volvo-used-car-h5" ;;
        *) echo "" ;;
    esac
}

if [ -z "$1" ] || [ -z "$2" ]; then
    echo -e "${RED}用法: ci-info.sh <项目关键词> <分支名>${NC}"
    echo -e "${YELLOW}示例: ci-info.sh mp dev-feature-20260323${NC}"
    exit 1
fi

PROJECT_KEYWORD="$1"
BRANCH="$2"
PROJECT_PATH=$(get_project_path "$PROJECT_KEYWORD")

if [ -z "$PROJECT_PATH" ] || [ ! -d "$PROJECT_PATH" ]; then
    echo -e "${RED}未知项目: $PROJECT_KEYWORD${NC}"
    exit 1
fi

cd "$PROJECT_PATH"

# fetch 最新
git fetch origin --quiet 2>/dev/null

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}CI/CD 信息 - $PROJECT_KEYWORD${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

# 获取分支最后一笔提交
LAST_COMMIT=$(git log origin/$BRANCH -1 --format="%H" 2>/dev/null || git log $BRANCH -1 --format="%H" 2>/dev/null)
if [ -z "$LAST_COMMIT" ]; then
    echo -e "${RED}无法获取分支提交: $BRANCH${NC}"
    exit 1
fi

# 获取提交信息
COMMIT_MSG=$(git log $LAST_COMMIT -1 --format="%s")
COMMIT_AUTHOR=$(git log $LAST_COMMIT -1 --format="%an")
COMMIT_DATE=$(git log $LAST_COMMIT -1 --format="%ci")

echo -e "${YELLOW}分支最后一笔提交:${NC}"
echo -e "  ${COMMIT_MSG}"
echo -e "  作者: ${COMMIT_AUTHOR} | 时间: ${COMMIT_DATE}"
echo ""

# 提取概要（提交信息的前3-4个关键字）
# 去掉常见的前缀如 feat:, fix:, docs: 等
CLEAN_MSG=$(echo "$COMMIT_MSG" | sed 's/^[a-zA-Z]*: //' | sed 's/^[a-zA-Z]*(.*)://' | head -c 100)
SUMMARY=$(echo "$CLEAN_MSG" | cut -c1-50)

echo -e "${GREEN}概要:${NC} $SUMMARY"
echo ""

# 从分支提交历史中查找 Jira 单号
# 格式: CVMAS-xxxxx
JIRA_NUM=$(git log origin/$BRANCH --format="%s" 2>/dev/null | grep -oE 'CVMAS-[0-9]+' | head -1 || git log $BRANCH --format="%s" 2>/dev/null | grep -oE 'CVMAS-[0-9]+' | head -1)

if [ -n "$JIRA_NUM" ]; then
    echo -e "${GREEN}Jira单号:${NC} $JIRA_NUM"
else
    echo -e "${YELLOW}Jira单号:${NC} 未找到 (请手动填写)"
fi

echo ""
echo -e "${GREEN}服务:${NC} $PROJECT_KEYWORD"
echo -e "${GREEN}分支:${NC} $BRANCH"

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}填写内容汇总${NC}"
echo -e "${GREEN}========================================${NC}"
echo -e "概要: $SUMMARY"
echo -e "Jira: ${JIRA_NUM:-未找到}"
echo -e "服务: $PROJECT_KEYWORD"
echo -e "分支: $BRANCH"