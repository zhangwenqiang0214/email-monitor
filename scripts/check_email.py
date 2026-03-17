#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Email Monitor - 多邮箱监控核心脚本
支持的邮箱：QQ, Gmail, Outlook, 163, 126, Yahoo, 自定义IMAP
"""

import imaplib
import email
import re
import os
import json
import sys
import argparse
from datetime import datetime, timedelta
from email.header import decode_header
from typing import Optional, List, Dict, Tuple

# 邮箱提供商默认配置
IMAP_SERVERS = {
    'qq': ('imap.qq.com', 993),
    'gmail': ('imap.gmail.com', 993),
    'outlook': ('outlook.office365.com', 993),
    '163': ('imap.163.com', 993),
    '126': ('imap.126.com', 993),
    'yahoo': ('imap.mail.yahoo.com', 993),
}

# 重要邮件关键词
DEFAULT_KEYWORDS = [
    '验证码', '验证', 'code', 'verify', 'verification',
    '银行', '支付', '交易', '转账', '账单', 'banking',
    '重要', '紧急', 'urgent', 'important', 'critical',
    '安全', '账户', '登录', '密码', 'security', 'login', 'password',
    '工作', '面试', 'offer', '合同', 'job', 'interview',
    'github', 'gitlab', 'bitbucket',
    '发票', '报销', 'invoice', 'receipt',
    '订单', '快递', '物流', 'order', 'shipping',
]

class EmailMonitor:
    def __init__(self):
        self.email_address = os.getenv('EMAIL_ADDRESS')
        self.email_password = os.getenv('EMAIL_PASSWORD')
        self.provider = os.getenv('EMAIL_PROVIDER', 'qq')
        
        # 获取 IMAP 服务器配置
        if self.provider == 'custom':
            self.imap_server = os.getenv('EMAIL_IMAP_SERVER')
            self.imap_port = int(os.getenv('EMAIL_IMAP_PORT', 993))
        else:
            server_config = IMAP_SERVERS.get(self.provider, IMAP_SERVERS['qq'])
            self.imap_server, self.imap_port = server_config
        
        self.state_file = os.path.expanduser('~/.openclaw/workspace/email_config/monitor_state.json')
        self.keywords = DEFAULT_KEYWORDS.copy()
        
    def load_state(self) -> Dict:
        """加载监控状态"""
        try:
            with open(self.state_file, 'r', encoding='utf-8') as f:
                return json.load(f)
        except (FileNotFoundError, json.JSONDecodeError):
            return {
                'last_email_id': None,
                'last_check_time': None,
                'known_ids': []
            }
    
    def save_state(self, state: Dict):
        """保存监控状态"""
        os.makedirs(os.path.dirname(self.state_file), exist_ok=True)
        with open(self.state_file, 'w', encoding='utf-8') as f:
            json.dump(state, f, ensure_ascii=False, indent=2)
    
    def decode_subject(self, subject: str) -> str:
        """解码邮件主题"""
        try:
            decoded_parts = decode_header(subject)
            result = []
            for part, encoding in decoded_parts:
                if isinstance(part, bytes):
                    result.append(part.decode(encoding or 'utf-8', errors='ignore'))
                else:
                    result.append(part)
            return ''.join(result)
        except Exception:
            return subject
    
    def connect(self) -> Optional[imaplib.IMAP4_SSL]:
        """连接邮箱服务器"""
        try:
            imap = imaplib.IMAP4_SSL(self.imap_server, self.imap_port)
            imap.login(self.email_address, self.email_password)
            return imap
        except Exception as e:
            print(f"连接失败: {e}", file=sys.stderr)
            return None
    
    def is_important(self, subject: str, sender: str) -> bool:
        """检查邮件是否重要"""
        content = f"{subject} {sender}".lower()
        return any(keyword.lower() in content for keyword in self.keywords)
    
    def fetch_email_headers(self, imap: imaplib.IMAP4_SSL, email_id: bytes) -> Tuple[str, str]:
        """获取邮件头部信息"""
        try:
            status, header = imap.fetch(email_id, '(BODY[HEADER.FIELDS (FROM SUBJECT)])')
            if status == 'OK' and header and header[0]:
                header_text = header[0][1].decode('utf-8', errors='ignore')
                
                from_match = re.search(r'From: (.+)', header_text)
                subject_match = re.search(r'Subject: (.+)', header_text)
                
                sender = from_match.group(1) if from_match else '未知发件人'
                subject = subject_match.group(1) if subject_match else '无主题'
                
                subject = self.decode_subject(subject)
                return subject, sender
        except Exception:
            pass
        return '无主题', '未知发件人'
    
    def check_emails(self, silent: bool = True) -> List[Dict]:
        """检查新邮件"""
        imap = self.connect()
        if not imap:
            return []
        
        try:
            imap.select('INBOX')
            status, messages = imap.search(None, 'ALL')
            
            if status != 'OK' or not messages[0]:
                return []
            
            email_ids = messages[0].split()
            state = self.load_state()
            
            # 查找新邮件
            new_emails = []
            known_ids = set(state.get('known_ids', []))
            
            for email_id in email_ids[-20:]:  # 检查最近20封
                email_id_str = email_id.decode()
                if email_id_str not in known_ids:
                    subject, sender = self.fetch_email_headers(imap, email_id)
                    is_important = self.is_important(subject, sender)
                    
                    new_emails.append({
                        'id': email_id_str,
                        'subject': subject,
                        'sender': sender,
                        'important': is_important
                    })
            
            # 更新状态
            state['last_email_id'] = email_ids[-1].decode() if email_ids else None
            state['last_check_time'] = datetime.now().isoformat()
            state['known_ids'] = [e.decode() for e in email_ids[-100:]]  # 保留最近100封
            self.save_state(state)
            
            imap.logout()
            return new_emails
            
        except Exception as e:
            print(f"检查邮件失败: {e}", file=sys.stderr)
            return []
    
    def format_notification(self, new_emails: List[Dict]) -> str:
        """格式化通知消息"""
        important_emails = [e for e in new_emails if e['important']]
        
        if not important_emails:
            return ''
        
        lines = []
        lines.append('📧 新邮件通知')
        lines.append('=' * 40)
        lines.append(f'发现 {len(new_emails)} 封新邮件，其中 {len(important_emails)} 封重要')
        lines.append('')
        lines.append('重要邮件:')
        
        for i, mail in enumerate(important_emails[:5], 1):
            subject = mail['subject'][:50] + '...' if len(mail['subject']) > 50 else mail['subject']
            sender = mail['sender'][:30] + '...' if len(mail['sender']) > 30 else mail['sender']
            lines.append(f'{i}. {subject}')
            lines.append(f'   发件人: {sender}')
        
        if len(important_emails) > 5:
            lines.append(f'... 还有 {len(important_emails) - 5} 封重要邮件')
        
        lines.append('')
        lines.append(f'⏰ 时间: {datetime.now().strftime("%H:%M")}')
        lines.append('💡 请及时处理重要邮件')
        
        return '\n'.join(lines)
    
    def test_connection(self) -> Tuple[bool, str]:
        """测试邮箱连接"""
        try:
            imap = self.connect()
            if not imap:
                return False, "无法连接到邮箱服务器"
            
            imap.select('INBOX')
            status, messages = imap.search(None, 'ALL')
            count = len(messages[0].split()) if messages[0] else 0
            imap.logout()
            
            return True, f"连接成功，收件箱共有 {count} 封邮件"
        except imaplib.IMAP4.error as e:
            return False, f"认证失败: {str(e)}"
        except Exception as e:
            return False, f"连接错误: {str(e)}"


def main():
    parser = argparse.ArgumentParser(description='Email Monitor - 多邮箱监控')
    parser.add_argument('--check', action='store_true', help='检查新邮件')
    parser.add_argument('--silent', action='store_true', help='静默模式，只输出重要邮件')
    parser.add_argument('--test', action='store_true', help='测试邮箱连接')
    parser.add_argument('--status', action='store_true', help='查看监控状态')
    parser.add_argument('--keywords', nargs='+', help='自定义关键词')
    
    args = parser.parse_args()
    monitor = EmailMonitor()
    
    if args.keywords:
        monitor.keywords = args.keywords
    
    if args.test:
        success, message = monitor.test_connection()
        print(f"{'✓' if success else '✗'} {message}")
        return
    
    if args.status:
        state = monitor.load_state()
        print(f"邮箱: {monitor.email_address}")
        print(f"提供商: {monitor.provider}")
        print(f"IMAP: {monitor.imap_server}:{monitor.imap_port}")
        print(f"上次检查: {state.get('last_check_time', '从未')}")
        print(f"已知邮件数: {len(state.get('known_ids', []))}")
        return
    
    if args.check:
        new_emails = monitor.check_emails()
        
        if args.silent:
            notification = monitor.format_notification(new_emails)
            if notification:
                print(notification)
        else:
            print(f"发现 {len(new_emails)} 封新邮件")
            for mail in new_emails:
                importance = "★ 重要" if mail['important'] else "  普通"
                print(f"{importance} {mail['subject'][:50]}")
        return
    
    # 默认：检查并输出重要邮件
    new_emails = monitor.check_emails(silent=True)
    notification = monitor.format_notification(new_emails)
    if notification:
        print(notification)


if __name__ == '__main__':
    main()
