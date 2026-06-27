#!/usr/bin/env python3
import json, sys, pathlib, os, urllib.request

BARK_TOKEN = os.environ.get('BARK_TOKEN', '')
ICON_URL = 'https://raw.githubusercontent.com/superkim0610/claude-hooks/main/claude-icon.png'

if not BARK_TOKEN:
    sys.exit(0)

data = json.loads(sys.stdin.read())
sid = data.get('session_id', '')
san = ''.join(c if c.isalnum() else '-' for c in os.getcwd())
jsonl = pathlib.Path.home() / '.claude' / 'projects' / san / f'{sid}.jsonl'

title = ''
if jsonl.exists():
    for line in open(jsonl):
        try:
            e = json.loads(line)
            if e.get('type') == 'custom-title':
                title = e.get('customTitle', '')
            elif e.get('type') == 'ai-title' and not title:
                title = e.get('aiTitle', '')
        except:
            pass

if not title:
    title = '응답 완료'

body = json.dumps({
    'device_key': BARK_TOKEN,
    'title': 'Claude Code',
    'body': title,
    'sound': 'minuet',
    'icon': ICON_URL,
}).encode()

req = urllib.request.Request(
    'https://api.day.app/push',
    data=body,
    headers={'Content-Type': 'application/json'}
)
try:
    urllib.request.urlopen(req, timeout=8)
except:
    pass
