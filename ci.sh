#!/bin/bash
# CI/CD 信息提取脚本
# 用法: ci <项目关键词> <分支名>

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'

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
    echo "用法: ci <项目关键词> <分支名>"
    exit 1
fi

PROJECT_KEYWORD="$1"
BRANCH="$2"
PROJECT_PATH=$(get_project_path "$PROJECT_KEYWORD")

if [ -z "$PROJECT_PATH" ]; then
    echo "未知项目: $PROJECT_KEYWORD"
    exit 1
fi

cd "$PROJECT_PATH"
git fetch origin --quiet 2>/dev/null

# 获取分支最后一笔提交
LAST_COMMIT=$(git log origin/$BRANCH -1 --format="%H" 2>/dev/null || git log $BRANCH -1 --format="%H" 2>/dev/null)

if [ -z "$LAST_COMMIT" ]; then
    echo "无法获取分支: $BRANCH"
    exit 1
fi

# 获取提交信息
COMMIT_MSG=$(git log $LAST_COMMIT -1 --format="%s")

# 提取概要（去掉前缀）
SUMMARY=$(echo "$COMMIT_MSG" | sed 's/^[a-zA-Z]*: //' | sed 's/^[a-zA-Z]*(.*)://' | head -c 50)

# 提取 Jira 单号
JIRA_NUM=$(git log origin/$BRANCH --format="%s" 2>/dev/null | grep -oE 'CVMAS-[0-9]+' | head -1 || git log $BRANCH --format="%s" 2>/dev/null | grep -oE 'CVMAS-[0-9]+' | head -1)

echo ""
echo -e "${GREEN}概要:${NC} $SUMMARY"
echo -e "${GREEN}Jira:${NC} ${JIRA_NUM:-未找到}"
echo -e "${GREEN}服务:${NC} $PROJECT_KEYWORD"
echo -e "${GREEN}分支:${NC} $BRANCH"
echo ""