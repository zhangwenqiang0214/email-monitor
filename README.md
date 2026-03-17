# 📧 Email Monitor - 多邮箱监控技能

[![OpenClaw Skill](https://img.shields.io/badge/OpenClaw-Skill-blue)](https://github.com/openclaw)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

让 AI 自动监控邮箱，发现重要邮件时主动推送通知到任意 OpenClaw 对话通道。

---

## ✨ 功能特性

| 功能 | 说明 |
|------|------|
| 🌐 **多邮箱支持** | QQ、Gmail、Outlook、163、126、Yahoo、自定义 IMAP |
| ⏰ **定时检查** | 每5分钟自动检查一次新邮件 |
| 🎯 **智能过滤** | 只推送重要邮件（验证码、银行、支付、面试等） |
| 🔇 **静默模式** | 无重要邮件时完全不打扰用户 |
| 📢 **多通道支持** | 可推送到 QQ、Telegram、Discord 等 OpenClaw 支持的任意通道 |
| 🔐 **安全设计** | 敏感信息仅存环境变量，不入配置文件 |
| 📊 **状态跟踪** | 记录已检查邮件，避免重复通知 |

---

## 📮 支持的邮箱

| 邮箱提供商 | IMAP 服务器 | 认证方式 |
|-----------|-------------|----------|
| QQ邮箱 | imap.qq.com:993 | 授权码 |
| Gmail | imap.gmail.com:993 | 应用专用密码 |
| Outlook/Hotmail | outlook.office365.com:993 | 应用密码 |
| 163邮箱 | imap.163.com:993 | 授权码 |
| 126邮箱 | imap.126.com:993 | 授权码 |
| Yahoo | imap.mail.yahoo.com:993 | 应用密码 |
| 自定义 | 用户配置 | 用户配置 |

---

## 🚀 安装

### 方式一：通过 ClawHub 安装（推荐）

```bash
# 安装 ClawHub CLI
npm install -g clawhub

# 安装技能
clawhub install email-monitor
```

### 方式二：手动安装

```bash
# 克隆仓库
git clone https://github.com/zhangwenqiang0214/email-monitor.git
cd email-monitor

# 复制到 OpenClaw 技能目录
cp -r . ~/.openclaw/workspace/skills/email-monitor/
```

---

## 📖 使用方法

### 方式一：交互式配置脚本

```bash
cd ~/.openclaw/workspace/skills/email-monitor
bash scripts/setup.sh
```

脚本会引导你完成配置，包括：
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

### 方式三：通过 AI 对话配置

如果你使用 OpenClaw，可以直接告诉 AI：

> "帮我配置邮箱监控，我的邮箱是 xxx@qq.com，授权码是 xxx"

AI 会自动帮你完成所有配置。

⚠️ **注意**：授权码会存入环境变量（`~/.bashrc`），不会保存到任何明文配置文件。

---

## ⚙️ 配置文件说明

### 环境变量（必需）

| 变量名 | 说明 | 必需 |
|--------|------|------|
| `EMAIL_ADDRESS` | 邮箱地址 | ✅ |
| `EMAIL_PASSWORD` | 授权码/密码 | ✅ |
| `EMAIL_PROVIDER` | 邮箱提供商 (qq/gmail/outlook/163/126/yahoo/custom) | ✅ |
| `EMAIL_IMAP_SERVER` | 自定义 IMAP 服务器 | 仅 custom |
| `EMAIL_IMAP_PORT` | 自定义端口（默认993） | 仅 custom |

### 通知通道配置（可选）

```bash
mkdir -p ~/.openclaw/workspace/email_config
cat > ~/.openclaw/workspace/email_config/notify_channel.json << 'EOF'
{
  "channel": "qqbot",
  "target": "qqbot:c2c:你的用户ID"
}
EOF
```

---

## 🔐 安全说明

### 授权码获取方法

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

### 安全设计原则

1. **环境变量存储**：敏感信息仅存环境变量，不入配置文件
2. **无日志记录**：邮件内容不会被记录到日志
3. **本地运行**：所有数据在本地处理，不上传云端
4. **状态隔离**：每个邮箱独立的状态文件

---

## 📋 通知示例

当发现重要邮件时，你会收到类似通知：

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

## 🛠️ 高级用法

### 手动检查邮件

```bash
# 静默模式（只推送重要邮件）
bash scripts/silent_monitor.sh

# 查看所有新邮件
python3 scripts/check_email.py --check

# 测试连接
python3 scripts/check_email.py --test

# 查看监控状态
python3 scripts/check_email.py --status
```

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

## 📁 文件结构

```
email-monitor/
├── SKILL.md              # OpenClaw 技能说明
├── README.md             # 本文件
├── LICENSE               # MIT 许可证
├── .gitignore           # Git 忽略文件
└── scripts/
    ├── setup.sh          # 首次安装引导
    ├── check_email.py    # Python 核心脚本
    ├── silent_monitor.sh # 静默监控脚本
    └── test_connection.sh # 测试连接
```

---

## ⚠️ 注意事项

1. **首次运行**：首次执行会创建状态文件，记录当前邮件ID，不会发送通知
2. **静默逻辑**：只有包含关键词的邮件才会推送，普通邮件会被忽略
3. **网络问题**：任何网络错误都会静默处理，不影响定时任务下次执行
4. **授权码安全**：授权码存储在 `~/.bashrc` 环境变量中，请勿泄露此文件

---

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

1. Fork 本仓库
2. 创建功能分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 创建 Pull Request

---

## 📝 更新日志

- **v2.2.0**: 密码输入时显示 `*` 号保护隐私，支持自然语言对话配置
- **v2.1.0**: 支持多通道通知（QQ、Telegram、Discord 等），移除硬编码的 QQ 通道配置
- **v2.0.0**: 支持多邮箱（QQ、Gmail、Outlook、163、126、Yahoo、自定义），安全配置管理
- **v1.0.0**: 初始版本，仅支持 QQ 邮箱

---

## 📄 许可证

本项目采用 MIT 许可证 - 详见 [LICENSE](LICENSE) 文件

---

## 🔗 相关链接

- [OpenClaw](https://github.com/openclaw) - AI 助手框架
- [ClawHub](https://clawhub.com) - OpenClaw 技能市场

---

<p align="center">
  Made with ❤️ for OpenClaw
</p>
