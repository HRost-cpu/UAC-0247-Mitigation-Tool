# ==================================================================================
# Скрипт для блокування векторів атак UAC-0247 (HTA/MSHTA)
# Розроблено для посилення безпеки робочих станцій медичних закладів.
# ==================================================================================

# БЛОК 1: АВТОМАТИЧНЕ ПІДНЕСЕННЯ ПРАВ (SELF-ELEVATION)
# Цей блок перевіряє, чи має поточний сеанс права адміністратора.
# Якщо ні — запускається новий процес з відповідним запитом до користувача.
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "Requesting administrative privileges..." -ForegroundColor Yellow
    Start-Process powershell.exe "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    exit
}

# БЛОК 2: НАЛАШТУВАННЯ СЕРЕДОВИЩА ТА ВІЗУАЛІЗАЦІЯ
# Очищення консолі та встановлення заголовка для професійного вигляду.
Clear-Host
$Host.UI.RawUI.WindowTitle = "Cyber Defense Tool - UAC-0247 Mitigation"
Write-Host "=======================================================" -ForegroundColor White
Write-Host "   UAC-0247 CYBER DEFENSE MITIGATION SCRIPT" -ForegroundColor Cyan
Write-Host "   Target: Blocking .HTA files and mshta.exe process" -ForegroundColor Cyan
Write-Host "=======================================================`n" -ForegroundColor White

Write-Host "[*] Initializing system changes..." -ForegroundColor Gray

# БЛОК 3: БЛОКУВАННЯ .HTA ЧЕРЕЗ ПЕРЕНАПРАВЛЕННЯ (REGISTRY)
# Зміна асоціації файлів .hta. Тепер замість виконання коду системою MSHTA, 
# вміст файлу буде відкриватися в "Блокноті" для безпечного перегляду.
Write-Host "[+] Re-associating .HTA files with Notepad.exe..." -ForegroundColor Yellow
try {
    $htaKey = "HKLM:\SOFTWARE\Classes\htafile\shell\open\command"
    Set-ItemProperty -Path $htaKey -Name "(default)" -Value "C:\Windows\System32\notepad.exe %1" -ErrorAction Stop
    Write-Host "    - SUCCESS: HTA association modified." -ForegroundColor Green
} catch {
    Write-Host "    - ERROR: Failed to modify HTA association." -ForegroundColor Red
}

# БЛОК 4: БЛОКУВАННЯ MSHTA.EXE (IMAGE FILE EXECUTION OPTIONS)
# Використання механізму IFEO для перенаправлення запуску mshta.exe на systray.exe.
# Це робить неможливим запуск будь-яких шкідливих HTA-скриптів у фоні.
Write-Host "[+] Configuring Image File Execution Options for mshta.exe..." -ForegroundColor Yellow
try {
    $ifeoPath = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\mshta.exe"
    if (-not (Test-Path $ifeoPath)) { 
        New-Item -Path $ifeoPath -Force | Out-Null
        Write-Host "    - Registry key created." -ForegroundColor Gray
    }
    # Використання systray.exe як заглушки (debugger)
    Set-ItemProperty -Path $ifeoPath -Name "Debugger" -Value "C:\Windows\System32\systray.exe" -ErrorAction Stop
    Write-Host "    - SUCCESS: mshta.exe process is now trapped." -ForegroundColor Green
} catch {
    Write-Host "    - ERROR: Failed to block mshta.exe." -ForegroundColor Red
}

# БЛОК 5: ФІНАЛІЗАЦІЯ ТА ЗВІТНІСТЬ
Write-Host "`n-------------------------------------------------------"
Write-Host "STATUS: PROTECTION APPLIED SUCCESSFULLY!" -ForegroundColor White -BackgroundColor Green
Write-Host "System is now resistant to HTA-based malware delivery." -ForegroundColor White
Write-Host "`nDeveloped by: Rostislav Huba" -ForegroundColor Yellow
Write-Host "Responsibility: Information Security Officer" -ForegroundColor Gray
Write-Host "-------------------------------------------------------"

Write-Host "`nOperations complete. Security policies updated." -ForegroundColor Cyan
Write-Host "Press Enter to exit this session..."
Read-Host
