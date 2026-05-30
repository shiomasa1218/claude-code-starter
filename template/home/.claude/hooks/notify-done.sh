#!/bin/bash
# Claude Code タスク完了通知（Windows トースト通知）
powershell.exe -WindowStyle Hidden -NonInteractive -Command "
Add-Type -AssemblyName System.Windows.Forms
\$n = New-Object System.Windows.Forms.NotifyIcon
\$n.Icon = [System.Drawing.SystemIcons]::Application
\$n.BalloonTipTitle = 'Claude Code'
\$n.BalloonTipText = 'タスク完了'
\$n.Visible = \$true
\$n.ShowBalloonTip(5000)
Start-Sleep -Milliseconds 5500
\$n.Dispose()
" 2>/dev/null &
