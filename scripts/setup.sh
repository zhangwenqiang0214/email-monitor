#!/bin/bash
# Email Monitor 首次安装引导脚本
# 交互式配置邮箱，将敏感信息存入环境变量

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 密码输入函数 - 输入时显示 * 号
read_password() {
    local prompt="$1"
    local varname="$2"
    local password=""
    local char
    
    echo -n "$prompt"
    while IFS= read -r -n1 char; do
        if [[ $char == $'\0' ]]; then
            break
        elif [[ $char == $'\177' ]] || [[ $char == $'\b' ]]; then
            # 退格键
            if [[ -n "$password" ]]; then
                password="${password%?}"
                echo -ne "\b \b"
            fi
        elif [[ $char == "" ]]; then
            # 回车键
            break
        else
            password+="$char"
            echo -n "*"
        fi
    done
    echo
    eval "$varname='$password'"
}

# 邮箱提供商配置
declare -A IMAP_SERVERS
IMAP_SERVERS["qq"]="imap.qq.com:993"
IMAP_SERVERS["gmail"]="imap.gmail.com:993"
IMAP_SERVERS["outlook"]="outlook.office365.com:993"
IMAP_SERVERS["163"]="imap.163.com:993"
IMAP_SERVERS["126"]="imap.126.com:993"
IMAP_SERVERS["yahoo"]="imap.mail.yahoo.com:993"

echo ""
echo -e "${BLUE}╔════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║     📧 Email Monitor 邮箱监控配置向导      ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════╝${NC}"
echo ""

# 检查是否已配置
if [ -n "$EMAIL_ADDRESS" ] && [ -n "$EMAIL_PASSWORD" ]; then
    echo -e "${YELLOW}检测到已存在的邮箱配置：${NC}"
    echo -e "  邮箱地址: ${GREEN}$EMAIL_ADDRESS${NC}"
    echo -e "  邮箱提供商: ${GREEN}${EMAIL_PROVIDER:-未知}${NC}"
    echo ""
    read -p "是否重新配置？(y/N): " reconfigure
    if [[ ! "$reconfigure" =~ ^[Yy]$ ]]; then
        echo -e "${GREEN}保持现有配置，退出设置。${NC}"
        exit 0
    fi
fi

# 选择邮箱提供商
echo -e "${YELLOW}请选择您的邮箱提供商：${NC}"
echo "  1) QQ邮箱 (qq.com)"
echo "  2) Gmail (gmail.com)"
echo "  3) Outlook/Hotmail (outlook.com, hotmail.com)"
echo "  4) 163邮箱 (163.com)"
echo "  5) 126邮箱 (126.com)"
echo "  6) Yahoo (yahoo.com)"
echo "  7) 自定义 IMAP 服务器"
echo ""

while true; do
    read -p "请输入选项 [1-7]: " provider_choice
    case $provider_choice in
        1) PROVIDER="qq"; break;;
        2) PROVIDER="gmail"; break;;
        3) PROVIDER="outlook"; break;;
        4) PROVIDER="163"; break;;
        5) PROVIDER="126"; break;;
        6) PROVIDER="yahoo"; break;;
        7) PROVIDER="custom"; break;;
        *) echo -e "${RED}无效选项，请重新输入${NC}";;
    esac
done

# 输入邮箱地址
echo ""
while true; do
    read -p "请输入您的邮箱地址: " email_address
    if [[ "$email_address" =~ ^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$ ]]; then
        break
    else
        echo -e "${RED}邮箱格式不正确，请重新输入${NC}"
    fi
done

# 输入授权码/密码
echo ""
if [ "$PROVIDER" = "qq" ]; then
    echo -e "${YELLOW}提示：QQ邮箱需要使用「授权码」而非登录密码${NC}"
    echo -e "获取方式：QQ邮箱 → 设置 → 账户 → 开启IMAP服务 → 生成授权码"
elif [ "$PROVIDER" = "163" ] || [ "$PROVIDER" = "126" ]; then
    echo -e "${YELLOW}提示：${PROVIDER}邮箱需要使用「授权码」而非登录密码${NC}"
    echo -e "获取方式：邮箱设置 → POP3/SMTP/IMAP → 开启服务 → 获取授权码"
elif [ "$PROVIDER" = "gmail" ]; then
    echo -e "${YELLOW}提示：Gmail 需要开启「两步验证」并生成「应用专用密码」${NC}"
elif [ "$PROVIDER" = "outlook" ]; then
    echo -e "${YELLOW}提示：Outlook 可能需要使用「应用密码」${NC}"
fi

while true; do
    read_password "请输入授权码/密码: " email_password
    if [ -n "$email_password" ]; then
        break
    else
        echo -e "${RED}密码不能为空，请重新输入${NC}"
    fi
done

# 自定义服务器配置
if [ "$PROVIDER" = "custom" ]; then
    echo ""
    read -p "请输入 IMAP 服务器地址: " custom_server
    read -p "请输入 IMAP 端口 [默认993]: " custom_port
    custom_port=${custom_port:-993}
fi

# 确认配置
echo ""
echo -e "${BLUE}════════════════ 配置确认 ════════════════${NC}"
echo -e "  邮箱地址: ${GREEN}$email_address${NC}"
echo -e "  邮箱提供商: ${GREEN}$PROVIDER${NC}"
if [ "$PROVIDER" = "custom" ]; then
    echo -e "  IMAP服务器: ${GREEN}$custom_server:$custom_port${NC}"
fi
echo -e "${BLUE}══════════════════════════════════════════${NC}"
echo ""

read -p "确认配置无误？(Y/n): " confirm
if [[ "$confirm" =~ ^[Nn]$ ]]; then
    echo -e "${RED}配置已取消${NC}"
    exit 1
fi

# 设置环境变量
echo ""
echo -e "${YELLOW}正在配置环境变量...${NC}"

# 写入 ~/.bashrc
BASHRC="$HOME/.bashrc"
MARKER="# Email Monitor Config - Added by setup.sh"

# 先删除旧的配置（如果存在）
sed -i '/# Email Monitor Config/,/^$/d' "$BASHRC" 2>/dev/null || true

# 添加新配置
{
    echo ""
    echo "$MARKER"
    echo "export EMAIL_ADDRESS=\"$email_address\""
    echo "export EMAIL_PASSWORD=\"$email_password\""
    echo "export EMAIL_PROVIDER=\"$PROVIDER\""
    if [ "$PROVIDER" = "custom" ]; then
        echo "export EMAIL_IMAP_SERVER=\"$custom_server\""
        echo "export EMAIL_IMAP_PORT=\"$custom_port\""
    fi
    echo "# End Email Monitor Config"
    echo ""
} >> "$BASHRC"

# 导出当前会话的环境变量
export EMAIL_ADDRESS="$email_address"
export EMAIL_PASSWORD="$email_password"
export EMAIL_PROVIDER="$PROVIDER"
if [ "$PROVIDER" = "custom" ]; then
    export EMAIL_IMAP_SERVER="$custom_server"
    export EMAIL_IMAP_PORT="$custom_port"
fi

# 获取 IMAP 服务器配置
get_imap_config() {
    local provider=$1
    if [ "$provider" = "custom" ]; then
        echo "${EMAIL_IMAP_SERVER}:${EMAIL_IMAP_PORT:-993}"
    else
        echo "${IMAP_SERVERS[$provider]}"
    fi
}

IMAP_CONFIG=$(get_imap_config "$PROVIDER")
IMAP_SERVER=$(echo "$IMAP_CONFIG" | cut -d: -f1)
IMAP_PORT=$(echo "$IMAP_CONFIG" | cut -d: -f2)

echo -e "${GREEN}✓ 环境变量已写入 ~/.bashrc${NC}"
echo -e "${GREEN}✓ 配置将在下次登录或新终端生效${NC}"

# 测试连接
echo ""
echo -e "${YELLOW}正在测试邮箱连接...${NC}"

TEST_RESULT=$(python3 -c "
import imaplib
import sys

try:
    imap = imaplib.IMAP4_SSL('$IMAP_SERVER', $IMAP_PORT)
    imap.login('$email_address', '$email_password')
    imap.select('INBOX')
    status, messages = imap.search(None, 'ALL')
    count = len(messages[0].split()) if messages[0] else 0
    imap.logout()
    print(f'SUCCESS:{count}')
except imaplib.IMAP4.error as e:
    print(f'AUTH_ERROR:{str(e)}')
except Exception as e:
    print(f'ERROR:{str(e)}')
" 2>&1)

if [[ "$TEST_RESULT" == SUCCESS:* ]]; then
    count=${TEST_RESULT#SUCCESS:}
    echo -e "${GREEN}✓ 连接成功！收件箱共有 $count 封邮件${NC}"
elif [[ "$TEST_RESULT" == AUTH_ERROR:* ]]; then
    error=${TEST_RESULT#AUTH_ERROR:}
    echo -e "${RED}✗ 认证失败：$error${NC}"
    echo -e "${YELLOW}请检查授权码/密码是否正确${NC}"
else
    echo -e "${RED}✗ 连接失败：$TEST_RESULT${NC}"
    echo -e "${YELLOW}请检查网络连接和服务器配置${NC}"
fi

# 设置完成
echo ""
echo -e "${GREEN}╔════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║          🎉 邮箱配置完成！                 ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════╝${NC}"
echo ""
echo -e "接下来的步骤："
echo -e "  1. 运行 ${BLUE}source ~/.bashrc${NC} 使环境变量生效"
echo -e "  2. 运行 ${BLUE}bash scripts/test_connection.sh${NC} 测试连接"
echo -e "  3. 运行 ${BLUE}bash scripts/silent_monitor.sh${NC} 启动监控"
echo ""
echo -e "设置定时任务："
echo -e "  ${BLUE}openclaw cron add --name '邮箱监控' --every '5m' \\${NC}"
echo -e "  ${BLUE}  --message 'bash ~/.openclaw/workspace/skills/email-monitor/scripts/silent_monitor.sh' \\${NC}"
echo -e "  ${BLUE}  --session isolated --no-deliver${NC}"
echo ""
