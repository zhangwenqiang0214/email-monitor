---
name: email-monitor
description: 多邮箱定时监控技能。支持QQ、Gmail、Outlook、163、126、Yahoo等主流邮箱。每5分钟自动检查邮箱，发现重要邮件（验证码、银行、支付、面试通知等）时推送通知到任意 OpenClaw 对话通道（QQ、Telegram、Discord 等）。安全设计：敏感信息仅存环境变量，不入配置文件。
metadata: {"openclaw":{"emoji":"📧","requires":{"env":["EMAIL_ADDRESS","EMAIL_PASSWORD","EMAIL_PROVIDER"]}}}
---

# 📧 Email Monitor - 多邮箱监控

让 AI 自动监控邮箱，发现重要邮件时主动推送通知到任意 OpenClaw 对话通道。

---

## ✨ 功能特性

| 功能 | 说明 |
|------|------|
| 多邮箱支持 | QQ、Gmail、Outlook、163、126、Yahoo、自定义 IMAP |
| 定时检查 | 每5分钟自动检查一次新邮件 |
| 智能过滤 | 只推送重要邮件（验证码、银行、支付、面试等） |
| 静默模式 | 无重要邮件时完全不打扰用户 |
| 多通道支持 | 可推送到 QQ、Telegram、Discord 等 OpenClaw 支持的任意通道 |
| 安全设计 | 敏感信息仅存环境变量，不入配置文件 |
| 状态跟踪 | 记录已检查邮件，避免重复通知 |

---

## 📮 支持的邮箱

| 邮箱提供商 | IMAP 服务器 | 说明 |
|-----------|-------------|------|
| QQ邮箱 | imap.qq.com:993 | 需要授权码 |
| Gmail | imap.gmail.com:993 | 需要应用专用密码 |
| Outlook/Hotmail | outlook.office365.com:993 | 可能需要应用密码 |
| 163邮箱 | imap.163.com:993 | 需要授权码 |
| 126邮箱 | imap.126.com:993 | 需要授权码 |
| Yahoo | imap.mail.yahoo.com:993 | 需要应用密码 |
| 自定义 | 用户配置 | 支持任意 IMAP 服务器 |

---

## 🚀 快速开始

### 方式一：交互式配置脚本

运行交互式配置脚本：

```bash
cd ~/.openclaw/workspace/skills/email-monitor
bash scripts/setup.sh
```

脚本会引导你：
1. 选择邮箱提供商
2. 输入邮箱地址
3. 输入授权码/密码（输入时显示 `*` 号保护隐私）
4. 自动配置 IMAP 服务器
5. 测试连接

### 方式二：手动设置环境变量

```bash
# 设置环境变量（写入 ~/.bashrc）
echo 'export EMAIL_ADDRESS="your_email@qq.com"' >> ~/.bashrc
echo 'export EMAIL_PASSWORD="your_auth_code"' >> ~/.bashrc
echo 'export EMAIL_PROVIDER="qq"' >> ~/.bashrc

# 使环境变量生效
source ~/.bashrc
```

### 方式三：通过对话配置

用户可以直接告诉我：

> "帮我配置邮箱监控，我的邮箱是 xxx@qq.com，授权码是 xxx"

我会帮你：
1. 自动检测邮箱类型
2. 设置环境变量（敏感信息不保存文件）
3. 配置通知通道
4. 启动定时任务

⚠️ **注意**：授权码会存入环境变量（`~/.bashrc`），不会保存到任何明文配置文件。

---

### 使环境变量生效

```bash
source ~/.bashrc
```

### 测试连接

```bash
bash scripts/test_connection.sh
```

### 启动定时监控

```bash
# 创建定时任务：每5分钟检查一次
openclaw cron add \
  --name "邮箱监控" \
  --every "5m" \
  --message "bash ~/.openclaw/workspace/skills/email-monitor/scripts/silent_monitor.sh" \
  --session isolated \
  --no-deliver
```

---

## 🔐 安全配置说明

### 环境变量

敏感信息通过环境变量存储，**不会写入任何配置文件**：

| 变量名 | 说明 | 必需 |
|--------|------|------|
| `EMAIL_ADDRESS` | 邮箱地址 | ✅ |
| `EMAIL_PASSWORD` | 授权码/密码 | ✅ |
| `EMAIL_PROVIDER` | 邮箱提供商 (qq/gmail/outlook/163/126/yahoo/custom) | ✅ |
| `EMAIL_IMAP_SERVER` | 自定义 IMAP 服务器 | 仅 custom |
| `EMAIL_IMAP_PORT` | 自定义端口（默认993） | 仅 custom |

### 获取授权码

**QQ邮箱**：
1. 登录 QQ 邮箱 → 设置 → 账户
2. 找到 "POP3/IMAP/SMTP 服务"
3. 开启 "IMAP/SMTP 服务"
4. 点击"生成授权码"，按提示发送短信获取

**Gmail**：
1. 开启两步验证
2. 访问 Google 账户 → 安全 → 应用密码
3. 生成新的应用密码

**163/126邮箱**：
1. 邮箱设置 → POP3/SMTP/IMAP
2. 开启服务
3. 获取授权码

---

## 📖 使用指南

### 手动检查邮件

```bash
# 静默模式（只推送重要邮件）
bash scripts/silent_monitor.sh

# 使用 Python 脚本直接检查
python3 scripts/check_email.py --check --silent

# 查看所有新邮件
python3 scripts/check_email.py --check

# 测试连接
python3 scripts/check_email.py --test

# 查看监控状态
python3 scripts/check_email.py --status
```

### 查看监控状态

```bash
# 查看状态文件
cat ~/.openclaw/workspace/email_config/monitor_state.json
```

### 停止监控

```bash
# 查看任务ID
openclaw cron list | grep 邮箱

# 删除任务
openclaw cron delete <任务ID>
```

---

## ⚙️ 高级配置

### 自定义关键词

编辑 `scripts/check_email.py` 中的 `DEFAULT_KEYWORDS` 列表：

```python
DEFAULT_KEYWORDS = [
    '验证码', '验证', 'code', 'verify',
    '银行', '支付', '交易', '转账', '账单',
    '重要', '紧急', 'urgent', 'important',
    # 添加你关心的关键词...
]
```

或通过命令行指定：

```bash
python3 scripts/check_email.py --check --keywords "关键词1" "关键词2"
```

### 修改通知目标

**方式一：配置通道（推荐）**

创建配置文件指定通知通道：

```bash
mkdir -p ~/.openclaw/workspace/email_config
cat > ~/.openclaw/workspace/email_config/notify_channel.json << 'EOF'
{
  "channel": "qqbot",
  "target": "qqbot:c2c:你的用户ID"
}
EOF
```

支持的通道：
- `qqbot` - QQ 私聊/群聊
- `telegram` - Telegram
- `discord` - Discord
- `whatsapp` - WhatsApp
- 等等（参见 `openclaw message send --help`）

**方式二：cron 任务配置**

创建 cron 任务时指定目标会话，脚本输出会自动路由：

```bash
# 创建定时任务，输出路由到 QQ 会话
openclaw cron add \
  --name "邮箱监控" \
  --every "5m" \
  --message "bash ~/.openclaw/workspace/skills/email-monitor/scripts/silent_monitor.sh" \
  --target "qqbot:c2c:你的用户ID"
```

**注意**：如果两种方式都未配置，脚本会直接输出通知内容，由 cron 任务决定如何处理。

---

## 📋 通知示例

当发现重要邮件时：

```
📧 新邮件通知
========================================
发现 3 封新邮件，其中 2 封重要

重要邮件:
1. 您的GitHub账号验证码
   发件人: notifications@github.com
2. 【面试通知】请查收...
   发件人: hr@company.com

⏰ 时间: 14:30
💡 请及时处理重要邮件
```

---

## 📁 文件结构

```
email-monitor/
├── SKILL.md              # 技能说明（本文件）
├── scripts/
│   ├── setup.sh          # 首次安装引导
│   ├── check_email.py    # Python 核心脚本
│   ├── silent_monitor.sh # 静默监控脚本
│   └── test_connection.sh # 测试连接
```

---

## ⚠️ 注意事项

1. **首次运行**：首次执行会创建状态文件，记录当前邮件ID，不会发送通知
2. **静默逻辑**：只有包含关键词的邮件才会推送，普通邮件会被忽略
3. **网络问题**：任何网络错误都会静默处理，不影响定时任务下次执行
4. **授权码安全**：授权码存储在 `~/.bashrc` 环境变量中，请勿泄露此文件

---

## 🤖 AI 使用

当用户说以下内容时，使用此 skill：

- "检查一下邮箱"
- "看看有没有新邮件"
- "邮箱有重要邮件吗"
- "设置邮箱监控"
- "启动邮件通知"
- "配置邮箱监控"
- "邮箱监控怎么用"

---

## 📝 更新日志

- **v2.2.0**: 密码输入时显示 `*` 号保护隐私，支持自然语言对话配置
- **v2.1.0**: 支持多通道通知（QQ、Telegram、Discord 等），移除硬编码的 QQ 通道配置
- **v2.0.0**: 支持多邮箱（QQ、Gmail、Outlook、163、126、Yahoo、自定义），安全配置管理
- **v1.0.0**: 初始版本，仅支持 QQ 邮箱
