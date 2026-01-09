#!/usr/bin/env bash

# Claude Code 配置切换器 v1.0
# 智能管理多个 Claude Code 配置文件

set -e

CLAUDE_DIR="$HOME/.claude"
SETTINGS_FILE="$CLAUDE_DIR/settings.json"

# 颜色输出
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# 打印带颜色的消息
print_success() { echo -e "${GREEN}✓${NC} $1"; }
print_info() { echo -e "${BLUE}ℹ${NC} $1"; }
print_warning() { echo -e "${YELLOW}⚠${NC} $1"; }
print_error() { echo -e "${RED}✗${NC} $1"; }

# 获取所有可用的配置文件（排除备份文件）
get_available_configs() {
    local configs=()
    for file in "$CLAUDE_DIR"/settings.json.*; do
        if [[ -f "$file" ]] && [[ ! "$file" =~ \.backup\. ]]; then
            local name="${file##*/settings.json.}"
            configs+=("$name")
        fi
    done
    echo "${configs[@]}"
}

# 识别当前配置
get_current_config() {
    if [[ ! -f "$SETTINGS_FILE" ]]; then
        echo "unknown"
        return
    fi

    # 提取当前的 BASE_URL
    local current_url=$(grep -o '"ANTHROPIC_BASE_URL"[[:space:]]*:[[:space:]]*"[^"]*"' "$SETTINGS_FILE" 2>/dev/null | sed 's/.*"\([^"]*\)".*/\1/')

    # 如果没有 BASE_URL，尝试其他特征
    if [[ -z "$current_url" ]]; then
        # 尝试匹配 ANTHROPIC_MODEL 或其他特征
        local current_model=$(grep -o '"ANTHROPIC_MODEL"[[:space:]]*:[[:space:]]*"[^"]*"' "$SETTINGS_FILE" 2>/dev/null | sed 's/.*"\([^"]*\)".*/\1/')
        if [[ -n "$current_model" ]]; then
            current_url="model:$current_model"
        else
            echo "default"
            return
        fi
    fi

    # 对比所有配置文件，找到匹配的
    for config in $(get_available_configs); do
        local config_file="$CLAUDE_DIR/settings.json.$config"
        if [[ -f "$config_file" ]]; then
            local config_url=$(grep -o '"ANTHROPIC_BASE_URL"[[:space:]]*:[[:space:]]*"[^"]*"' "$config_file" 2>/dev/null | sed 's/.*"\([^"]*\)".*/\1/')
            if [[ -z "$config_url" ]]; then
                local config_model=$(grep -o '"ANTHROPIC_MODEL"[[:space:]]*:[[:space:]]*"[^"]*"' "$config_file" 2>/dev/null | sed 's/.*"\([^"]*\)".*/\1/')
                if [[ -n "$config_model" ]]; then
                    config_url="model:$config_model"
                fi
            fi

            if [[ "$current_url" == "$config_url" ]]; then
                echo "$config"
                return
            fi
        fi
    done

    echo "default"
}

# 获取配置的描述信息
get_config_description() {
    local config="$1"
    local config_file="$CLAUDE_DIR/settings.json.$config"

    if [[ ! -f "$config_file" ]]; then
        echo "未知配置"
        return
    fi

    # 提取 BASE_URL 作为描述
    local url=$(grep -o '"ANTHROPIC_BASE_URL"[[:space:]]*:[[:space:]]*"[^"]*"' "$config_file" 2>/dev/null | sed 's/.*"\([^"]*\)".*/\1/')

    if [[ -n "$url" ]]; then
        # 简化 URL 显示
        local domain=$(echo "$url" | sed -E 's|https?://([^/]+).*|\1|')
        echo "$domain"
    else
        # 尝试显示模型名称
        local model=$(grep -o '"ANTHROPIC_MODEL"[[:space:]]*:[[:space:]]*"[^"]*"' "$config_file" 2>/dev/null | sed 's/.*"\([^"]*\)".*/\1/')
        if [[ -n "$model" ]]; then
            echo "Model: $model"
        else
            echo "自定义配置"
        fi
    fi
}

# 列出所有配置
list_configs() {
    local configs=($(get_available_configs))
    local current=$(get_current_config)

    echo -e "\n${BLUE}📋 可用的 Claude Code 配置${NC}\n"

    if [[ ${#configs[@]} -eq 0 ]]; then
        print_warning "没有找到配置文件"
        print_info "配置文件应该命名为：settings.json.<name>"
        return 1
    fi

    local i=1
    for config in "${configs[@]}"; do
        local desc=$(get_config_description "$config")
        local marker=""
        if [[ "$config" == "$current" ]]; then
            marker=" ${GREEN}(当前)${NC}"
        fi
        echo -e "  ${BLUE}$i)${NC} ${YELLOW}$config${NC}$marker - $desc"
        ((i++))
    done
    echo ""
}

# 显示当前配置
show_current() {
    local current=$(get_current_config)
    local desc=$(get_config_description "$current")
    echo -e "\n${BLUE}当前配置：${NC}${YELLOW}$current${NC} - $desc\n"
}

# 备份当前配置
backup_current() {
    if [[ ! -f "$SETTINGS_FILE" ]]; then
        print_warning "当前没有配置文件，无需备份"
        return 0
    fi

    local timestamp=$(date +%Y%m%d_%H%M%S)
    local backup_file="$SETTINGS_FILE.backup.$timestamp"

    cp "$SETTINGS_FILE" "$backup_file"
    print_success "已备份当前配置到：settings.json.backup.$timestamp"
}

# 切换配置
switch_config() {
    local target="$1"
    local target_file="$CLAUDE_DIR/settings.json.$target"

    if [[ ! -f "$target_file" ]]; then
        print_error "配置文件不存在：settings.json.$target"
        print_info "可用配置："
        list_configs
        return 1
    fi

    local current=$(get_current_config)
    if [[ "$current" == "$target" ]]; then
        print_warning "已经是 $target 配置，无需切换"
        return 0
    fi

    # 备份当前配置
    if [[ -f "$SETTINGS_FILE" ]]; then
        local timestamp=$(date +%Y%m%d_%H%M%S)
        local backup_file="$SETTINGS_FILE.backup.$timestamp"
        cp "$SETTINGS_FILE" "$backup_file"
        print_info "已备份当前配置"
    fi

    # 切换配置
    cp "$target_file" "$SETTINGS_FILE"

    local desc=$(get_config_description "$target")
    print_success "已切换到配置：${YELLOW}$target${NC} - $desc"
}

# 交互式选择
interactive_select() {
    local configs=($(get_available_configs))
    local current=$(get_current_config)

    if [[ ${#configs[@]} -eq 0 ]]; then
        print_error "没有找到可用的配置文件"
        return 1
    fi

    echo -e "\n${BLUE}📋 Claude Code 配置切换器${NC}"
    show_current

    echo -e "${BLUE}可用配置：${NC}\n"

    local i=1
    for config in "${configs[@]}"; do
        local desc=$(get_config_description "$config")
        local marker=""
        if [[ "$config" == "$current" ]]; then
            marker=" ${GREEN}(当前)${NC}"
        fi
        echo -e "  ${BLUE}$i)${NC} ${YELLOW}$config${NC}$marker - $desc"
        ((i++))
    done

    echo ""
    read -p "请选择 [1-${#configs[@]}] (按 q 退出): " choice

    if [[ "$choice" == "q" ]] || [[ "$choice" == "Q" ]]; then
        print_info "已取消"
        return 0
    fi

    if ! [[ "$choice" =~ ^[0-9]+$ ]] || [[ "$choice" -lt 1 ]] || [[ "$choice" -gt ${#configs[@]} ]]; then
        print_error "无效的选择"
        return 1
    fi

    local selected="${configs[$((choice-1))]}"
    switch_config "$selected"
}

# 显示帮助信息
show_help() {
    cat << EOF

${BLUE}Claude Code 配置切换器${NC}

${YELLOW}用法：${NC}
  claude-switch                    交互式选择配置
  claude-switch <config>           快速切换到指定配置
  claude-switch list               列出所有可用配置
  claude-switch current            显示当前配置
  claude-switch backup             备份当前配置
  claude-switch help               显示此帮助信息

${YELLOW}示例：${NC}
  claude-switch glm                切换到 GLM 配置
  claude-switch minimaxi           切换到 MiniMax 配置
  claude-switch list               查看所有配置

${YELLOW}配置文件：${NC}
  配置文件位于：~/.claude/settings.json.<name>
  当前配置：~/.claude/settings.json

EOF
}

# 主函数
main() {
    case "${1:-}" in
        list|ls|-l)
            list_configs
            ;;
        current|-c)
            show_current
            ;;
        backup|-b)
            backup_current
            ;;
        help|-h|--help)
            show_help
            ;;
        "")
            interactive_select
            ;;
        *)
            switch_config "$1"
            ;;
    esac
}

main "$@"