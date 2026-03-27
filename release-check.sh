#!/bin/bash
# 发版检查脚本
# 用法: release-check.sh "发布mp:dev-feature-20260323"
# 或: release-check.sh "发布mp mweb:dev-feature-20260323" (批量)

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

do_release_check() {
    local PROJECT_KEYWORD="$1"
    local SELECTED_BRANCH="$2"
    local PROJECT_PATH=$(get_project_path "$PROJECT_KEYWORD")
    local PROJECT_NAME=$(get_project_name "$PROJECT_KEYWORD")

    if [ -z "$PROJECT_PATH" ] || [ ! -d "$PROJECT_PATH" ]; then
        echo -e "${RED}错误: 找不到项目 '$PROJECT_KEYWORD'${NC}"
        return 1
    fi

    cd "$PROJECT_PATH"

    REMOTE_URL=$(git remote get-url origin 2>/dev/null || echo "")
    if [ -z "$REMOTE_URL" ]; then
        echo -e "${RED}错误: 无法获取远程仓库地址${NC}"
        return 1
    fi

    # fetch 最新代码
    git fetch origin --quiet 2>/dev/null

    # ========== 检查是否已合并 ==========
    # 获取 master 最新 commit
    MASTER_COMMIT=$(git rev-parse origin/master 2>/dev/null)
    if [ -z "$MASTER_COMMIT" ]; then
        echo -e "${RED}错误: 无法获取 master 分支${NC}"
        return 1
    fi

    # 检查目标分支是否包含 master 最新 commit
    BRANCH_CONTAINS=$(git branch -r --contains "$MASTER_COMMIT" 2>/dev/null | grep "origin/${SELECTED_BRANCH}" || true)
    
    if [ -n "$BRANCH_CONTAINS" ]; then
        echo ""
        echo -e "${GREEN}========================================${NC}"
        echo -e "${GREEN}已合并${NC}"
        echo -e "${GREEN}========================================${NC}"
        echo -e "${GREEN}项目: ${PROJECT_NAME}${NC}"
        echo -e "${GREEN}分支: ${SELECTED_BRANCH}${NC}"
        echo -e "${GREEN}当前分支已包含 master 最新提交${NC}"
        echo -e "${YELLOW}master 最新: ${MASTER_COMMIT:0:8}${NC}"
        return 0
    fi

    # ========== 未合并，创建 MR ==========
    # 从远程 URL 提取项目路径
    local PROJECT_REPO=""
    if [[ "$REMOTE_URL" =~ git@codehub\.digitalvolvo\.com:(.+)\.git ]]; then
        PROJECT_REPO="${BASH_REMATCH[1]}"
    elif [[ "$REMOTE_URL" =~ https://[^@]+@codehub\.digitalvolvo\.com/(.+)\.git ]]; then
        PROJECT_REPO="${BASH_REMATCH[1]}"
    elif [[ "$REMOTE_URL" =~ https://codehub\.digitalvolvo\.com/(.+)\.git ]]; then
        PROJECT_REPO="${BASH_REMATCH[1]}"
    elif [[ "$REMOTE_URL" =~ https://codehub\.digitalvolvo\.com/(.+) ]]; then
        PROJECT_REPO="${BASH_REMATCH[1]}"
    else
        echo -e "${RED}无法解析仓库地址${NC}"
        return 1
    fi

    # 获取项目 ID
    local PROJECT_ID_ENCODED=$(echo "$PROJECT_REPO" | sed 's/\//%2F/g')
    local PROJECT_INFO=$(curl -s --header "PRIVATE-TOKEN: $CODEHUB_TOKEN" \
        "${CODEHUB_URL}/api/v4/projects/${PROJECT_ID_ENCODED}")
    local PROJECT_ID=$(echo "$PROJECT_INFO" | grep -o '"id":[0-9]*' | head -1 | cut -d':' -f2)

    if [ -z "$PROJECT_ID" ]; then
        echo -e "${RED}无法获取项目 ID${NC}"
        return 1
    fi

    # 创建 MR: master → 发布分支
    local MR_TITLE="Merge master to ${SELECTED_BRANCH} - $(date '+%Y-%m-%d')"
    local MR_RESPONSE=$(curl -s --request POST \
        --header "PRIVATE-TOKEN: $CODEHUB_TOKEN" \
        --data "source_branch=master" \
        --data "target_branch=${SELECTED_BRANCH}" \
        --data "title=${MR_TITLE}" \
        "${CODEHUB_URL}/api/v4/projects/${PROJECT_ID}/merge_requests")

    local MR_URL=$(echo "$MR_RESPONSE" | grep -o '"web_url":"[^"]*"' | cut -d'"' -f4)
    local MR_IID=$(echo "$MR_RESPONSE" | grep -o '"iid":[0-9]*' | head -1 | cut -d':' -f2)

    if [ -n "$MR_URL" ]; then
        echo ""
        echo -e "${GREEN}========================================${NC}"
        echo -e "${GREEN}done${NC}"
        echo -e "${GREEN}========================================${NC}"
        echo -e "${GREEN}项目: ${PROJECT_NAME}${NC}"
        echo -e "${GREEN}MR: !${MR_IID}${NC}"
        echo -e "${GREEN}链接: ${MR_URL}${NC}"
        echo -e "${YELLOW}方向: master → ${SELECTED_BRANCH}${NC}"
        
        echo "${PROJECT_NAME}|${MR_URL}" >> /tmp/release-check-results.txt
    else
        # 检查是否 MR 已存在
        local MR_EXIST=$(echo "$MR_RESPONSE" | grep -o '"target_branch":"'"${SELECTED_BRANCH}"'"' || true)
        if [ -n "$MR_EXIST" ]; then
            # 查找已存在的 MR
            local EXIST_MR=$(curl -s --header "PRIVATE-TOKEN: $CODEHUB_TOKEN" \
                "${CODEHUB_URL}/api/v4/projects/${PROJECT_ID}/merge_requests?state=opened&source_branch=master&target_branch=${SELECTED_BRANCH}")
            local EXIST_URL=$(echo "$EXIST_MR" | grep -o '"web_url":"[^"]*"' | head -1 | cut -d'"' -f4)
            local EXIST_IID=$(echo "$EXIST_MR" | grep -o '"iid":[0-9]*' | head -1 | cut -d':' -f2)
            
            if [ -n "$EXIST_URL" ]; then
                echo ""
                echo -e "${GREEN}========================================${NC}"
                echo -e "${GREEN}MR 已存在${NC}"
                echo -e "${GREEN}========================================${NC}"
                echo -e "${GREEN}项目: ${PROJECT_NAME}${NC}"
                echo -e "${GREEN}MR: !${EXIST_IID}${NC}"
                echo -e "${GREEN}链接: ${EXIST_URL}${NC}"
                echo -e "${YELLOW}方向: master → ${SELECTED_BRANCH}${NC}"
                return 0
            fi
        fi
        
        echo -e "${RED}创建失败，请手动创建${NC}"
        return 1
    fi
}

# 检查参数
if [ -z "$1" ]; then
    echo -e "${RED}用法: 发布mp:dev-feature-xxx${NC}"
    echo -e "${YELLOW}批量: 发布mp mweb:dev-feature-xxx${NC}"
    exit 1
fi

INPUT="$1"

# 解析输入
# 格式: "发布mp:dev-feature-xxx" 或 "发布mp mweb:dev-feature-xxx"
# 去掉 "发布" 前缀
CONTENT="${INPUT#发布}"

# 分割服务和分支
if [[ "$CONTENT" == *":"* ]]; then
    SERVICES_PART="${CONTENT%:*}"
    BRANCH="${CONTENT#*:}"
else
    SERVICES_PART="$CONTENT"
    BRANCH=""
fi

rm -f /tmp/release-check-results.txt

# 支持空格分隔的多个服务
SERVICES=($SERVICES_PART)

if [ ${#SERVICES[@]} -eq 0 ]; then
    echo -e "${RED}未指定服务${NC}"
    exit 1
fi

for SERVICE in "${SERVICES[@]}"; do
    if [ -z "$BRANCH" ]; then
        echo -e "${RED}未指定分支${NC}"
        exit 1
    fi
    do_release_check "$SERVICE" "$BRANCH"
done

if [ -f /tmp/release-check-results.txt ]; then
    echo ""
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}汇总${NC}"
    echo -e "${GREEN}========================================${NC}"
    while IFS='|' read -r name url; do
        echo -e "${GREEN}${name}: ${url}${NC}"
    done < /tmp/release-check-results.txt
fi