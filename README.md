# Incident Response & Cyber Defense: UAC-0247 Mitigation Tool
## 🇺🇦 Огляд проекту

<img width="639" height="397" alt="{CA1AED6D-49AA-4C91-A618-88DDAC3CA21E}" src="https://github.com/user-attachments/assets/df86dae1-e00d-4c45-a2bd-c6388bb464cf" />


### Цей проект розроблено як швидке, надійне та прагматичне рішення для захисту інформаційної інфраструктури (з особливим фокусом на медичні заклади та об'єкти критичної інфраструктури) від цілеспрямованих кібератак хакерського кластера UAC-0247.

В умовах сучасних загроз зловмисники часто використовують техніку "Living off the Land" (LotL) — тобто використовують легітимні системні інструменти Windows для виконання шкідливого коду, щоб обійти класичні антивіруси. Цей інструмент автоматизує процес блокування одного з найкритичніших векторів таких атак: використання mshta.exe для запуску шкідливих скриптів, що потрапляють у систему через складні фішингові розсилки (часто замасковані під офіційні медичні чи урядові інструкції).

Механізми захисту:

1. Блокування .HTA (Безпечний аналіз): Файли HTML Application (.hta) мають високі привілеї в системі, оскільки виконуються поза "пісочницею" браузера. Наш скрипт змінює системні реєстри, перепризначаючи асоціацію цих файлів на Notepad.exe. Це означає, що при випадковому кліку на шкідливий файл користувачем, замість виконання коду відкриється звичайний текстовий блокнот. Це не лише блокує атаку, але й дозволяє адміністраторам безпечно переглянути шкідливий код для подальшого розслідування (Forensics).

2. IFEO Trap (Нейтралізація mshta.exe): Зловмисники можуть спробувати викликати mshta.exe безпосередньо з командного рядка або через макроси Office, ігноруючи асоціації файлів. Для протидії цьому ми використовуємо вбудований механізм Windows — Image File Execution Options (IFEO). Зазвичай він використовується розробниками для відлагодження, але ми перетворюємо його на "пастку". Будь-який виклик mshta.exe автоматично перехоплюється і перенаправляється на systray.exe — абсолютно нешкідливий фоновий процес, який тихо завершується, зводячи атаку нанівець.

3. Rollback (Гарантія безперервності бізнесу): Медична сфера часто покладається на legacy-системи (старі системи перегляду рентгенівських знімків, драйвери специфічних сканерів тощо), які можуть легітимно використовувати HTA для своїх інтерфейсів. Наш скрипт миттєвого відновлення гарантує, що у разі конфлікту сумісності, адміністратор може повернути систему до стандартних налаштувань Windows за лічені секунди.

## 🇺🇸 Project Overview

### A pragmatic, reliable, and highly efficient incident response tool designed to reinforce Windows workstations against the targeted cyber-espionage and destructive activities of the UAC-0247 threat actor cluster. This tool is specifically tailored for healthcare institutions and critical infrastructure providers operating under high-stress conditions.

Modern threat actors heavily rely on Living off the Land (LotL) techniques, abusing built-in Windows binaries to evade traditional Endpoint Detection and Response (EDR) and Antivirus solutions. This toolkit focuses on effectively neutralizing initial access payloads often delivered via highly tailored spear-phishing campaigns.

Defense Mechanisms:

1. Secure .HTA Handling (Forensic-Friendly): HTML Applications (.hta) are extremely dangerous as they execute VBScript or JScript outside the standard browser sandbox. By re-associating .hta file extensions with Notepad.exe, we prevent accidental "one-click" infections by unsuspecting end-users. Instead of executing the malware, the system opens a benign text editor, safely exposing the malicious script for forensic analysts to examine.

2. Process Sandboxing (The IFEO Trap): Sophisticated malware may bypass file associations by invoking mshta.exe directly via PowerShell, WMI, or Office Macros. To counter this, we weaponize a Windows debugging feature called Image File Execution Options (IFEO) for defense. By setting a debugger trap, any attempt to launch mshta.exe is instantly hijacked and redirected to systray.exe—a silent, harmless system binary. This effectively sinkholes the execution chain without crashing the parent process.

3. Emergency Rollback (Business Continuity): Healthcare environments are notorious for relying on legacy applications, some of which (like older PACS terminals or specialized medical scanner drivers) might legitimately use HTA for their user interfaces. The inclusion of a rollback script ensures zero downtime; if a critical hospital system breaks due to the mitigation, IT staff can revert the registry to its default state instantly.

## 🛠 Usage / Використання

Передумови / Prerequisites:
Переконайтеся, що на системі дозволено запуск локальних PowerShell скриптів. Якщо запуск заблоковано політикою, інструмент автоматично спробує обійти її за допомогою параметра -ExecutionPolicy Bypass.

1. Run Security Fix / Запуск захисту:

 Знайдіть файл Security_Fix.ps1.

 Натисніть на нього правою кнопкою миші та оберіть Run with PowerShell (Виконати за допомогою PowerShell).

 Дочекайтеся появи зеленого повідомлення про успішне застосування політик.

2. Verify / Перевірка:

 Check the console output. If prompted by User Account Control (UAC), click Yes.

 The script contains self-elevation logic and will automatically request the necessary administrative privileges to modify the HKLM registry hive.

## 💻 Code Structure

 1. Security_Fix.ps1 | Protection Script: Applies registry hard-codings, modifies file associations, and injects the IFEO debugger trap to completely disable MSHTA execution vectors.
    
 2. Rollback_Fix.ps1 | Restoration Script: A fail-safe mechanism. Reverts all HKLM registry changes made by the protection script, restoring default Windows behavior for legacy compatibility.

## ❓ FAQ

В: Чи вплине це на браузери? Ні, сучасні браузери (Google Chrome, Microsoft Edge, Firefox) мають власні механізми рендерингу і абсолютно не використовують mshta.exe. Веб-серфінг залишиться безпечним та незмінним.

Q: What if my legacy software (e.g., medical scanners) stops working? Some older enterprise applications rely on HTA for configuration menus. If an essential application breaks, simply run Rollback_Fix.ps1 to restore default Windows behavior instantly.

В: Чи замінює цей скрипт антивірус або EDR?
Ні. Це додатковий рівень захисту (Defense-in-Depth). Він призначений для швидкого "латання" конкретного вектора атаки до моменту, поки виробники антивірусів не оновлять свої сигнатури. Продовжуйте використовувати ваш корпоративний захист.

Q: Do I need to reboot my computer for changes to take effect?
No. The registry modifications concerning IFEO and file associations take effect immediately for any newly launched processes.

## ⚖️ License

Distributed under the MIT License. See LICENSE for more information. You are free to use, modify, and distribute this tool within your organization.

### Author: Rostislav Huba
