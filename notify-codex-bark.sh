#!/bin/bash
# Codex notify wrapper: 원본 알림 + Bark 동시 발송
source ~/.zshenv 2>/dev/null || true
ORIGINAL="/Users/taeyun/.codex/computer-use/Codex Computer Use.app/Contents/SharedSupport/SkyComputerUseClient.app/Contents/MacOS/SkyComputerUseClient"

# 페이로드 로그 (첫 실행 시 디버그용, 확인 후 삭제 가능)
echo "[$(date)] ARGS: $*" >> /tmp/codex-notify-log.txt

# 원본 notify 호출
if [ -f "$ORIGINAL" ]; then
  "$ORIGINAL" "$@" &
fi

# $2가 페이로드 (JSON일 가능성)인 경우 session_id 추출 시도
PAYLOAD="${2:-}"
THREAD_NAME=$(python3 -c "
import json, sys, pathlib

payload = '''$PAYLOAD'''
thread = ''

# 페이로드에서 직접 추출 시도
try:
    d = json.loads(payload)
    thread = d.get('thread_name') or d.get('session_name') or d.get('title') or ''
except: pass

# 실패하면 session_index에서 최신 세션
if not thread:
    idx = pathlib.Path.home() / '.codex' / 'session_index.jsonl'
    sessions = []
    if idx.exists():
        for line in open(idx):
            try: sessions.append(json.loads(line))
            except: pass
    if sessions:
        latest = sorted(sessions, key=lambda x: x.get('updated_at', ''))[-1]
        thread = latest.get('thread_name', '')

print(thread)
" 2>/dev/null)

TITLE="${THREAD_NAME:-응답 완료}"
if [ -z "$BARK_TOKEN" ]; then exit 0; fi

python3 - <<PYEOF 2>/dev/null
import json, urllib.request, os
body = json.dumps({
    'device_key': os.environ['BARK_TOKEN'],
    'title': 'Codex',
    'body': '$TITLE',
    'sound': 'minuet',
    'icon': 'https://raw.githubusercontent.com/superkim0610/claude-hooks/main/codex-icon.png',
}).encode()
req = urllib.request.Request('https://api.day.app/push', data=body, headers={'Content-Type': 'application/json'})
try: urllib.request.urlopen(req, timeout=8)
except: pass
PYEOF

exit 0
