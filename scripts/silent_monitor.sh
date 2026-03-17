#!/bin/bash
# Email Monitor - 静默监控脚本
# 检查新邮件，只推送重要邮件通知
# 支持所有 OpenClaw 对话通道（QQ、Telegram、Discord 等）

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$HOME/.openclaw/workspace/email_config"
CHANNEL_CONFIG="$CONFIG_DIR/notify_channel.json"

# 检查环境变量
if [ -z "$EMAIL_ADDRESS" ] || [ -z "$EMAIL_PASSWORD" ]; then
    # 尝试从 ~/.bashrc 加载
    source ~/.bashrc 2>/dev/null
fi

# 如果还是没有，尝试加载旧配置（兼容性）
if [ -z "$EMAIL_ADDRESS" ]; then
    if [ -f ~/.openclaw/workspace/email_config/qqmail_env.sh ]; then
        source ~/.openclaw/workspace/email_config/qqmail_env.sh
        # 转换旧变量名
        export EMAIL_ADDRESS="${QQ_EMAIL:-$EMAIL_ADDRESS}"
        export EMAIL_PASSWORD="${QQ_EMAIL_PASSWORD:-$EMAIL_PASSWORD}"
        export EMAIL_PROVIDER="${EMAIL_PROVIDER:-qq}"
    fi
fi

# 如果还是没有配置，静默退出
if [ -z "$EMAIL_ADDRESS" ] || [ -z "$EMAIL_PASSWORD" ]; then
    exit 0
fi

# 设置默认提供商
export EMAIL_PROVIDER="${EMAIL_PROVIDER:-qq}"

# 运行 Python 检查脚本
NOTIFICATION=$(python3 "$SCRIPT_DIR/check_email.py" --check --silent 2>/dev/null)

# 如果有通知内容，发送到配置的通道
if [ -n "$NOTIFICATION" ]; then
    # 尝试读取通道配置
    CHANNEL=""
    TARGET=""
    
    if [ -f "$CHANNEL_CONFIG" ]; then
        # 使用 jq 解析 JSON 配置
        CHANNEL=$(jq -r '.channel // empty' "$CHANNEL_CONFIG" 2>/dev/null)
        TARGET=$(jq -r '.target // empty' "$CHANNEL_CONFIG" 2>/dev/null)
    fi
    
    # 如果有配置，使用 openclaw message send
    if [ -n "$CHANNEL" ] && [ -n "$TARGET" ]; then
        openclaw message send \
            --channel "$CHANNEL" \
            --target "$TARGET" \
            --message "$NOTIFICATION" 2>/dev/null
    else
        # 否则直接输出，让 cron 任务捕获并发送
        # 这适用于 cron 任务配置了目标会话的情况
        echo "$NOTIFICATION"
    fi
fi

exit 0
