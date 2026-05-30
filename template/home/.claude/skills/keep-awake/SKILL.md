---
name: keep-awake
description: Prevents Windows PC from sleeping during long-running tasks by calling SetThreadExecutionState API via Python ctypes (no PowerShell script files needed). Use when the user says "スリープ防止", "keep awake", "寝ないで", "スリープさせない", "スリープを止めて", "眠らせない", or when starting a long Claude Code session.
argument-hint: [start|stop|status]
---

# Keep Awake

Prevents the Windows PC from sleeping during long-running Claude Code sessions.
Uses Python ctypes to call the Windows API directly — no .ps1 script files, no execution policy issues.

## Commands

- `/keep-awake` or `/keep-awake start` — Start sleep prevention
- `/keep-awake stop` — Stop sleep prevention
- `/keep-awake status` — Check if active

## PID file location

`C:/Windows/Temp/claude_keep_awake.pid`

## Implementation

### start

Run this command to launch the background process:

```
uv run python -c "
import ctypes, time, os, sys

ES_CONTINUOUS      = 0x80000000
ES_SYSTEM_REQUIRED = 0x00000001
ES_DISPLAY_REQUIRED = 0x00000002

pid_file = 'C:/Windows/Temp/claude_keep_awake.pid'
with open(pid_file, 'w') as f:
    f.write(str(os.getpid()))

ctypes.windll.kernel32.SetThreadExecutionState(ES_CONTINUOUS | ES_SYSTEM_REQUIRED | ES_DISPLAY_REQUIRED)
try:
    while True:
        ctypes.windll.kernel32.SetThreadExecutionState(ES_CONTINUOUS | ES_SYSTEM_REQUIRED | ES_DISPLAY_REQUIRED)
        time.sleep(30)
except:
    ctypes.windll.kernel32.SetThreadExecutionState(ES_CONTINUOUS)
    try: os.remove(pid_file)
    except: pass
" &
```

Wait 1 second, read PID from the file, then confirm: "スリープ防止を開始しました (PID: XXXX)"

### stop

1. Read PID from `C:/Windows/Temp/claude_keep_awake.pid`
2. Run: `powershell -Command "Stop-Process -Id <pid> -Force"`
3. Delete the PID file
4. Confirm: "スリープ防止を停止しました"

### status

1. Check if `C:/Windows/Temp/claude_keep_awake.pid` exists
2. If yes, run: `powershell -Command "Get-Process -Id <pid> -ErrorAction SilentlyContinue"`
3. Report active/inactive

## Notes

- `ES_SYSTEM_REQUIRED | ES_DISPLAY_REQUIRED` でシステムスリープ＋ディスプレイOFF両方を防止
- ctypes は Python 標準ライブラリなので追加パッケージ不要
- stop または PC 再起動で自動リセットされる
- PowerShell の ExecutionPolicy に依存しない
