# Автоматичне піднесення прав до Адміністратора
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Start-Process powershell.exe "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    exit
}

Clear-Host
Write-Host "Removing restrictions..." -ForegroundColor Cyan

# 1. Відновлення асоціації .HTA
$htaPath = "HKLM:\SOFTWARE\Classes\htafile\shell\open\command"
if (Test-Path $htaPath) {
    Set-ItemProperty -Path $htaPath -Name "(default)" -Value 'C:\Windows\System32\mshta.exe "%1" %*' -ErrorAction SilentlyContinue
}

# 2. Видалення блокування mshta.exe
$ifeo = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\mshta.exe"
if (Test-Path $ifeo) {
    Remove-ItemProperty -Path $ifeo -Name "Debugger" -ErrorAction SilentlyContinue
}

Write-Host "`n-------------------------------------------------------"
Write-Host "RESTRICTIONS REMOVED SUCCESSFULLY!" -ForegroundColor Green
Write-Host "Developed by: Rostislav Huba" -ForegroundColor Yellow
Write-Host "-------------------------------------------------------"
Write-Host "Press Enter to exit..."
Read-Host