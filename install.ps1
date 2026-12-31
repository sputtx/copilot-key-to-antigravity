<#
.SYNOPSIS
    Compiles and installs CopilotToAntigravity locally for the current Windows user (no admin rights required).
#>

$ErrorActionPreference = 'Stop'

$sourceFile = Join-Path $PSScriptRoot 'CopilotToAntigravity.cs'
if (-not (Test-Path $sourceFile)) {
    throw "Could not find CopilotToAntigravity.cs next to install.ps1."
}

$cscCandidates = @(
    "$env:SystemRoot\Microsoft.NET\Framework64\v4.0.30319\csc.exe",
    "$env:SystemRoot\Microsoft.NET\Framework\v4.0.30319\csc.exe"
)
$csc = $cscCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $csc) {
    throw "Could not find .NET Framework csc.exe on this machine."
}

$appCandidates = @(
    (Join-Path $env:LOCALAPPDATA 'Programs\antigravity\Antigravity.exe'),
    (Join-Path $env:ProgramFiles 'Antigravity\Antigravity.exe'),
    (Join-Path $env:LOCALAPPDATA 'Programs\Google\Antigravity\Antigravity.exe')
)
if (-not ($appCandidates | Where-Object { Test-Path $_ })) {
    Write-Warning "Google Antigravity was not found in the default install locations. Install it first, then press the Copilot key."
}

$installDir = Join-Path $env:LOCALAPPDATA 'Programs\CopilotToAntigravity'
$targetExe  = Join-Path $installDir 'CopilotToAntigravity.exe'
$targetSrc  = Join-Path $installDir 'CopilotToAntigravity.cs'

New-Item -Path $installDir -ItemType Directory -Force | Out-Null

Get-Process -Name 'CopilotToAntigravity' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 300

Write-Host "Compiling CopilotToAntigravity.exe locally..." -ForegroundColor Cyan
& $csc /nologo /target:winexe /optimize+ /reference:System.Windows.Forms.dll /reference:System.Xml.dll /out:$targetExe $sourceFile
if ($LASTEXITCODE -ne 0) {
    throw "Compilation failed with exit code $LASTEXITCODE."
}

Copy-Item -Path $sourceFile -Destination $targetSrc -Force

$runKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
Set-ItemProperty -Path $runKey -Name 'CopilotToAntigravity' -Value "`"$targetExe`""

Start-Process -FilePath 'explorer.exe' -ArgumentList "`"$targetExe`""
Start-Sleep -Seconds 1

$proc = Get-Process -Name 'CopilotToAntigravity' -ErrorAction SilentlyContinue
if ($proc) {
    Write-Host "`nInstalled and running! (PID: $($proc.Id))" -ForegroundColor Green
    Write-Host "Location : $targetExe"
    Write-Host "Mode     : Minimize / Restore (keeps workspace safely open)"
    Write-Host "Autostart: Enabled for current user"
    Write-Host "`nPress your Copilot key to toggle Google Antigravity!" -ForegroundColor Green
} else {
    Write-Warning "Installed to $targetExe, but the background process was not detected. Try launching it manually."
}
