<#
.SYNOPSIS
    Stops CopilotToAntigravity, removes autostart, and deletes installed files.
#>

$ErrorActionPreference = 'SilentlyContinue'

Write-Host "Stopping CopilotToAntigravity..." -ForegroundColor Cyan
Get-Process -Name 'CopilotToAntigravity' | Stop-Process -Force
Start-Sleep -Milliseconds 300

$runKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
if (Get-ItemProperty -Path $runKey -Name 'CopilotToAntigravity') {
    Remove-ItemProperty -Path $runKey -Name 'CopilotToAntigravity'
    Write-Host "Removed autostart entry." -ForegroundColor Green
}

$installDir = Join-Path $env:LOCALAPPDATA 'Programs\CopilotToAntigravity'
if (Test-Path $installDir) {
    Remove-Item -Path $installDir -Recurse -Force
    Write-Host "Removed $installDir." -ForegroundColor Green
}

Write-Host "`nCopilotToAntigravity has been completely uninstalled." -ForegroundColor Green
