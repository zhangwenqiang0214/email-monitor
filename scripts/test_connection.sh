#!/bin/bash
# Email Monitor - 邮箱连接测试脚本

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo ""
echo -e "${YELLOW}📧 Email Monitor - 连接测试${NC}"
echo ""

# 检查环境变量
if [ -z "$EMAIL_ADDRESS" ] || [ -z "$EMAIL_PASSWORD" ]; then
    echo -e "${RED}✗ 环境变量未配置${NC}"
    echo ""
    echo "请先运行配置脚本："
    echo -e "  ${GREEN}bash $SCRIPT_DIR/setup.sh${NC}"
    echo ""
    echo "或手动设置环境变量："
    echo "  export EMAIL_ADDRESS=\"your@email.com\""
    echo "  export EMAIL_PASSWORD=\"your_password\""
    echo "  export EMAIL_PROVIDER=\"qq\"  # qq/gmail/outlook/163/126/yahoo/custom"
    exit 1
fi

# 显示配置信息
echo -e "邮箱地址: ${GREEN}$EMAIL_ADDRESS${NC}"
echo -e "邮箱提供商: ${GREEN}${EMAIL_PROVIDER:-qq}${NC}"

# 根据提供商显示服务器
case "${EMAIL_PROVIDER:-qq}" in
    qq)
        echo -e "IMAP服务器: ${GREEN}imap.qq.com:993${NC}"
        ;;
    gmail)
        echo -e "IMAP服务器: ${GREEN}imap.gmail.com:993${NC}"
        ;;
    outlook)
        echo -e "IMAP服务器: ${GREEN}outlook.office365.com:993${NC}"
        ;;
    163)
        echo -e "IMAP服务器: ${GREEN}imap.163.com:993${NC}"
        ;;
    126)
        echo -e "IMAP服务器: ${GREEN}imap.126.com:993${NC}"
        ;;
    yahoo)
        echo -e "IMAP服务器: ${GREEN}imap.mail.yahoo.com:993${NC}"
        ;;
    custom)
        echo -e "IMAP服务器: ${GREEN}${EMAIL_IMAP_SERVER}:${EMAIL_IMAP_PORT:-993}${NC}"
        ;;
esac

echo ""
echo -e "${YELLOW}正在测试连接...${NC}"
echo ""

# 使用 Python 脚本测试
python3 "$SCRIPT_DIR/check_email.py" --test

# 显示使用说明
echo ""
echo -e "${YELLOW}测试完成！${NC}"
echo ""
echo "接下来："
echo "  - 启动监控: bash $SCRIPT_DIR/silent_monitor.sh"
echo "  - 设置定时: openclaw cron add --name '邮箱监控' --every '5m' ..."
