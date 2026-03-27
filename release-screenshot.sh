#!/bin/bash
# 发版截图脚本
# 用法: release-screenshot.sh <项目关键词> <分支名>
# 生成两张截图：1. master最后一笔提交 2. 发布分支包含master提交

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

CODEHUB_URL="https://codehub.digitalvolvo.com"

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

get_project_name() {
    local keyword="$1"
    case "$keyword" in
        "mp") echo "volvo-direct-selling-mp" ;;
        "mini") echo "volvo-world-mini" ;;
        "mweb") echo "my-volvo-app-web" ;;
        "活动") echo "volvo-onlineactivity-h5" ;;
        "二手车") echo "volvo-used-car-h5" ;;
        *) echo "$keyword" ;;
    esac
}

get_project_repo() {
    local keyword="$1"
    case "$keyword" in
        "mp") echo "nsc/volvo-ds/dasouche/volvo-ds-f2e/volvo-direct-selling-mp" ;;
        "mini") echo "nsc/volvo-ds/dasouche/volvo-ds-f2e/volvo-world-mini" ;;
        "mweb") echo "nsc/volvo-ds/dasouche/volvo-ds-f2e/my-volvo-app-web" ;;
        "活动") echo "nsc/volvo-ds/dasouche/volvo-ds-f2e/volvo-onlineactivity-h5" ;;
        "二手车") echo "nsc/volvo-ds/dasouche/volvo-ds-f2e/volvo-used-car-h5" ;;
        *) echo "" ;;
    esac
}

if [ -z "$1" ] || [ -z "$2" ]; then
    echo -e "${RED}用法: release-screenshot.sh <项目关键词> <分支名>${NC}"
    exit 1
fi

PROJECT_KEYWORD="$1"
BRANCH="$2"
PROJECT_NAME=$(get_project_name "$PROJECT_KEYWORD")
PROJECT_REPO=$(get_project_repo "$PROJECT_KEYWORD")
PROJECT_PATH=$(get_project_path "$PROJECT_KEYWORD")

if [ -z "$PROJECT_REPO" ]; then
    echo -e "${RED}未知项目: $PROJECT_KEYWORD${NC}"
    exit 1
fi

cd "$PROJECT_PATH"

# fetch 最新
git fetch origin --quiet 2>/dev/null

# 获取 master 最新 commit
MASTER_COMMIT=$(git rev-parse origin/master 2>/dev/null)
MASTER_COMMIT_SHORT="${MASTER_COMMIT:0:8}"

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}发版截图 - $PROJECT_NAME${NC}"
echo -e "${GREEN}========================================${NC}"
echo -e "${YELLOW}分支: $BRANCH${NC}"
echo -e "${YELLOW}master 最新提交: $MASTER_COMMIT_SHORT${NC}"
echo ""

# 创建截图目录
SCREENSHOT_DIR="/Users/c./Desktop/volvo/release-screenshots"
mkdir -p "$SCREENSHOT_DIR"

# 截图文件名
TIMESTAMP=$(date '+%Y%m%d_%H%M%S')
SCREENSHOT1="$SCREENSHOT_DIR/${PROJECT_KEYWORD}_master_${TIMESTAMP}.png"
SCREENSHOT2="$SCREENSHOT_DIR/${PROJECT_KEYWORD}_branch_${TIMESTAMP}.png"

# URL 编码分支名
BRANCH_ENCODED=$(echo "$BRANCH" | sed 's/\//%2F/g')

# 图1: master 最后一笔提交
URL1="${CODEHUB_URL}/${PROJECT_REPO}/-/commit/${MASTER_COMMIT}"
echo -e "${YELLOW}图1: master 最后一笔提交${NC}"
echo -e "${BLUE}URL: ${URL1}${NC}"

# 图2: 发布分支包含 master 提交的验证
# 打开分支页面，显示该分支包含的提交
URL2="${CODEHUB_URL}/${PROJECT_REPO}/-/commits/${BRANCH_ENCODED}"
echo -e "${YELLOW}图2: 发布分支提交历史${NC}"
echo -e "${BLUE}URL: ${URL2}${NC}"

echo ""
echo -e "${GREEN}正在打开浏览器...${NC}"

# 打开两个页面
open "$URL1"
sleep 2
open "$URL2"

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}已打开两个页面，请手动截图${NC}"
echo -e "${GREEN}========================================${NC}"
echo -e "${YELLOW}图1: master 最后一笔提交 (${MASTER_COMMIT_SHORT})${NC}"
echo -e "${YELLOW}图2: 发布分支 ${BRANCH} 提交历史${NC}"
echo ""
echo -e "${YELLOW}提示: 使用 Cmd+Shift+4 截图${NC}"