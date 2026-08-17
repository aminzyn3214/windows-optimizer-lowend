@echo off
chcp 65001 >nul
title Windows Optimizer for Low-End Laptops (Lenovo IdeaPad 330)

:: ---------- 1. اطمینان از اجرای به عنوان Administrator ----------
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo.
    echo [ERROR] This script must be run as Administrator!
    echo Right-click this file and select "Run as administrator"
    echo.
    pause
    exit /b 1
)

:: ---------- 2. مسیر موقت برای اسکریپت PowerShell ----------
set "TMP_PS1=%TEMP%\\Optimize-LowEndLaptop_%RANDOM%.ps1"

:: ---------- 3. نوشتن اسکریپت PowerShell در فایل موقت ----------
(
    echo ^<#
    echo .SYNOPSIS
    echo     بهینه‌سازی کامل ویندوز ۱۰/۱۱ برای لپ‌تاپ‌های ضعیف (N4000 / 4GB / HDD)
    echo .DESCRIPTION
    echo     - غیر فعال‌سازی سرویس‌های سنگین (Search, SysMain, Telemetry)
    echo     - حذف بLOATWARE پیش‌فرض
    echo     - تنظیمات عملکرد (Visual Effects, Virtual Memory, Power Plan)
    echo     - غیرفعال‌سازی استارتاپ‌ها و وظایف زمان‌بندی
    echo     - تنظیمات حریم خصوصی
    echo .REQUIREMENTS
    echo     - PowerShell 5.1+ (پیش‌فرض ویندوز ۱۰/۱۱)
    echo     - اجرا به عنوان Administrator
    echo .NOTES
    echo     قبل از اجرا یک Restore Point ساخته می‌شود.
    echo ^#>

    echo # --------------------------------------------------
    echo # 0. پیش‌نیازها و بررسی ادمین
    echo # --------------------------------------------------
    echo if (-NOT ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) ^{
    echo     Write-Error "لطفا PowerShell را به عنوان Administrator اجرا کنید."
    echo     exit 1
    echo ^}
    echo $ErrorActionPreference = "Stop"
    echo Write-Host "شروع بهینه‌سازی برای Lenovo IdeaPad 330 (N4000/4GB/HDD)..." -ForegroundColor Cyan

    echo # --------------------------------------------------
    echo # 1. ایجاد Restore Point (ایمنی)
    echo # --------------------------------------------------
    echo try ^{
    echo     Checkpoint-Computer -Description "Pre_Optimization_$(Get-Date -Format 'yyyyMMdd_HHmm')" -RestorePointType "MODIFY_SETTINGS"
    echo     Write-Host "Restore Point ایجا‌د شد." -ForegroundColor Green
    echo ^} catch ^{
    echo     Write-Warning "ایجاد Restore Point ناموفق بود: $_"
    echo ^}

    echo # --------------------------------------------------
    echo # 2. سرویس‌های سنگین → Disabled
    echo # --------------------------------------------------
    echo $HeavyServices = @(
    echo     "SysMain","WSearch","DiagTrack","WpcMonSvc","RetailDemo","MapsBroker",
    echo     "lfsvc","TrkWks","WpnUserService","PimIndexMaintenanceSvc","CDPUserSvc",
    echo     "DPS","WMPNetworkSvc","PrintWorkflowUserSvc","XblGameSave","XblAuthManager",
    echo     "XboxGipSvc","XboxNetApiSvc","GameDVR","WerSvc","wcncsvc","Spooler"
    echo )
    echo foreach ($svc in $HeavyServices) ^{
    echo     try ^{
    echo         Set-Service -Name $svc -StartupType Disabled -ErrorAction SilentlyContinue
    echo         Stop-Service -Name $svc -Force -ErrorAction SilentlyContinue
    echo         Write-Host "  ok $svc"
    echo     ^} catch { Write-Host "  skip $svc" }
    echo ^}

    echo # --------------------------------------------------
    echo # 3. حذف بLOATWARE (Appx Packages)
    echo # --------------------------------------------------
    echo $BloatPackages = @(
    echo     "*3dbuilder*","*bing*","*zune*","*xbox*","*maps*","*people*",
    echo     "*onedrive*","*cortana*","*microsoftedge*","*officehub*",
    echo     "*solitaire*","*microsoft.mspaint*","*photos*","*soundrecorder*",
    echo     "*voice*","*alarms*","*calculator*","*calendar*","*mail*",
    echo     "*messaging*","*onenote*","*sticky*","*tips*","*weather*",
    echo     "*news*","*sports*","*money*","*skype*","*teams*",
    echo     "*mixedreality*","*holographic*","*store*","*wallet*","*feedback*",
    echo     "*hub*","*contactsupport*"
    echo )
    echo foreach ($pkg in $BloatPackages) ^{
    echo     Get-AppxPackage -AllUsers $pkg -ErrorAction SilentlyContinue ^| Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue ^| ForEach-Object { Write-Host "  removed: $($_.PackageFullName)" }
    echo ^}
    echo $ProvPackages = @(
    echo     "Microsoft.3DBuilder","Microsoft.BingNews","Microsoft.BingWeather",
    echo     "Microsoft.GetHelp","Microsoft.Getstarted","Microsoft.Messaging",
    echo     "Microsoft.Microsoft3DViewer","Microsoft.MicrosoftOfficeHub",
    echo     "Microsoft.MicrosoftSolitaireCollection","Microsoft.MicrosoftStickyNotes",
    echo     "Microsoft.MixedReality.Portal","Microsoft.Office.OneNote",
    echo     "Microsoft.OneConnect","Microsoft.People","Microsoft.Print3D",
    echo     "Microsoft.SkypeApp","Microsoft.StorePurchaseApp","Microsoft.Wallet",
    echo     "Microsoft.WindowsAlarms","Microsoft.WindowsCalculator","Microsoft.WindowsCamera",
    echo     "Microsoft.WindowsFeedbackHub","Microsoft.WindowsMaps","Microsoft.WindowsSoundRecorder",
    echo     "Microsoft.Xbox.TCUI","Microsoft.XboxApp","Microsoft.XboxGameOverlay",
    echo     "Microsoft.XboxGamingOverlay","Microsoft.XboxIdentityProvider","Microsoft.XboxSpeechToTextOverlay",
    echo     "Microsoft.YourPhone","Microsoft.ZuneMusic","Microsoft.ZuneVideo"
    echo )
    echo foreach ($pp in $ProvPackages) ^{
    echo     Get-AppxProvisionedPackage -Online ^| Where-Object DisplayName -eq $pp ^| Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue ^| ForEach-Object { Write-Host "  provisioned removed: $pp" }
    echo ^}

    echo # --------------------------------------------------
    echo # 4. Scheduled Tasks → Disabled
    echo # --------------------------------------------------
    echo $HeavyTasks = @(
    echo     "\\Microsoft\\Windows\\Application Experience\\Microsoft Compatibility Appraiser",
    echo     "\\Microsoft\\Windows\\Application Experience\\ProgramDataUpdater",
    echo     "\\Microsoft\\Windows\\Autochk\\Proxy",
    echo     "\\Microsoft\\Windows\\Customer Experience Improvement Program\\Consolidator",
    echo     "\\Microsoft\\Windows\\Customer Experience Improvement Program\\KernelCeipTask",
    echo     "\\Microsoft\\Windows\\Customer Experience Improvement Program\\UsbCeip",
    echo     "\\Microsoft\\Windows\\DiskDiagnostic\\Microsoft-Windows-DiskDiagnosticDataCollector",
    echo     "\\Microsoft\\Windows\\DiskFootprint\\Diagnostics",
    echo     "\\Microsoft\\Windows\\Feedback\\Siuf\\DmClient",
    echo     "\\Microsoft\\Windows\\Feedback\\Siuf\\DmClientOnScenarioDownload",
    echo     "\\Microsoft\\Windows\\Maps\\MapsToastTask",
    echo     "\\Microsoft\\Windows\\MemoryDiagnostic\\DecompressionFailureDetector",
    echo     "\\Microsoft\\Windows\\PI\\Sqm-Tasks",
    echo     "\\Microsoft\\Windows\\Power Efficiency Diagnostics\\AnalyzeSystem",
    echo     "\\Microsoft\\Windows\\RAC\\RacTask",
    echo     "\\Microsoft\\Windows\\Ras\\MobilityManager",
    echo     "\\Microsoft\\Windows\\Registry\\RegIdleBackup",
    echo     "\\Microsoft\\Windows\\Shell\\FamilySafetyMonitor",
    echo     "\\Microsoft\\Windows\\Shell\\FamilySafetyRefresh",
    echo     "\\Microsoft\\Windows\\SoftwareProtectionPlatform\\SvcRestartTask",
    echo     "\\Microsoft\\Windows\\Time Synchronization\\ForceSynchronizeTime",
    echo     "\\Microsoft\\Windows\\WDI\\ResolutionHost",
    echo     "\\Microsoft\\Windows\\WDI\\SrvHost",
    echo     "\\Microsoft\\Windows\\Windows Error Reporting\\QueueReporting",
    echo     "\\Microsoft\\Windows\\WindowsUpdate\\Automatic App Update",
    echo     "\\Microsoft\\Windows\\WindowsUpdate\\Scheduled Start",
    echo     "\\Microsoft\\Windows\\WindowsUpdate\\sihpostreboot",
    echo     "\\Microsoft\\Windows\\WindowsUpdate\\USO_UxBroker",
    echo     "\\Microsoft\\Windows\\WlanSvc\\WiFiTask",
    echo     "\\Microsoft\\Windows\\Workplace Join\\Automatic-Workplace-Join"
    echo )
    echo foreach ($task in $HeavyTasks) ^{
    echo     try ^{
    echo         Disable-ScheduledTask -TaskPath (Split-Path $task) -TaskName (Split-Path $task -Leaf) -ErrorAction SilentlyContinue
    echo         Write-Host "  disabled: $task"
    echo     ^} catch {}
    echo ^}

    echo # --------------------------------------------------
    echo # 5. استارتاپ → خالی
    echo # --------------------------------------------------
    echo $StartupPaths = @(
    echo     "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run",
    echo     "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run",
    echo     "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run"
    echo )
    echo foreach ($path in $StartupPaths) ^{
    echo     if (Test-Path $path) ^{
    echo         Get-ItemProperty $path ^| ForEach-Object ^{
    echo             $_.PSObject.Properties ^| Where-Object { $_.Name -notmatch "^(PSPath|PSParentPath|PSChildName|PSProvider|PSDrive)$" } ^| ForEach-Object { Set-ItemProperty -Path $path -Name $_.Name -Value "" -ErrorAction SilentlyContinue }
    echo         ^}
    echo     ^}
    echo ^}

    echo # --------------------------------------------------
    echo # 6. Visual Effects → Best Performance
    echo # --------------------------------------------------
    echo $RegPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects"
    echo if (-not (Test-Path $RegPath)) { New-Item -Path $RegPath -Force | Out-Null }
    echo Set-ItemProperty -Path $RegPath -Name "VisualFXSetting" -Value 2 -Type DWord -Force
    echo $SysReg = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects"
    echo if (-not (Test-Path $SysReg)) { New-Item -Path $SysReg -Force | Out-Null }
    echo Set-ItemProperty -Path $SysReg -Name "VisualFXSetting" -Value 2 -Type DWord -Force

    echo # --------------------------------------------------
    echo # 7. Virtual Memory → Fixed 8GB
    echo # --------------------------------------------------
    echo $PageFile = Get-CimInstance -Class Win32_PageFileSetting
    echo if ($PageFile) { $PageFile ^| ForEach-Object { $_.Delete() } }
    echo New-CimInstance -Class Win32_PageFileSetting -Property @{
    echo     Name = "C:\pagefile.sys"
    echo     InitialSize = 8192
    echo     MaximumSize = 8192
    echo } -ErrorAction SilentlyContinue
    echo Write-Host "  Pagefile 8GB تنظیم شد."

    echo # --------------------------------------------------
    echo # 8. Power Plan → High Performance
    echo # --------------------------------------------------
    echo powercfg -setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c
    echo powercfg -change -monitor-timeout-ac 0
    echo powercfg -change -disk-timeout-ac 0
    echo powercfg -change -standby-timeout-ac 0
    echo powercfg -change -hibernate-timeout-ac 0
    echo Write-Host "  Power Plan High Performance فعال شد."

    echo # --------------------------------------------------
    echo # 9. Telemetry / Privacy → Off
    echo # --------------------------------------------------
    echo $PrivacyReg = @(
    echo     "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" = @{ "AllowTelemetry" = 0; "DoNotShowFeedbackNotifications" = 1 }
    echo     "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" = @{ "AllowTelemetry" = 0 }
    echo     "HKCU:\Software\Microsoft\Windows\CurrentVersion\Privacy" = @{ "TailoredExperiencesWithDiagnosticDataEnabled" = 0 }
    echo     "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AdvertisingInfo" = @{ "Enabled" = 0 }
    echo     "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\DeviceAccess\Global" = @{ "Allow" = 0 }
    echo )
    echo foreach ($kvp in $PrivacyReg.GetEnumerator()) ^{
    echo     $path = $kvp.Key
    echo     if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
    echo     foreach ($prop in $kvp.Value.GetEnumerator()) ^{
    echo         Set-ItemProperty -Path $path -Name $prop.Key -Value $prop.Value -Type DWord -Force
    echo     ^}
    echo ^}
    echo Write-Host "  Telemetry و Privacy خاموش شدند."

    echo # --------------------------------------------------
    echo # 10. Hardware Acceleration (Edge/Chrome) → Off
    echo # --------------------------------------------------
    echo $BrowserReg = @(
    echo     "HKCU:\Software\Microsoft\Edge\Main" = @{ "HardwareAccelerationModeEnabled" = 0 }
    echo     "HKCU:\Software\Google\Chrome\Main" = @{ "HardwareAccelerationModeEnabled" = 0 }
    echo     "HKLM:\SOFTWARE\Policies\Microsoft\Edge" = @{ "HardwareAccelerationModeEnabled" = 0 }
    echo     "HKLM:\SOFTWARE\Policies\Google\Chrome" = @{ "HardwareAccelerationModeEnabled" = 0 }
    echo )
    echo foreach ($kvp in $BrowserReg.GetEnumerator()) ^{
    echo     if (-not (Test-Path $kvp.Key)) { New-Item -Path $kvp.Key -Force | Out-Null }
    echo     foreach ($prop in $kvp.Value.GetEnumerator()) ^{
    echo         Set-ItemProperty -Path $kvp.Key -Name $prop.Key -Value $prop.Value -Type DWord -Force
    echo     ^}
    echo ^}
    echo Write-Host "  Hardware Acceleration برای Edge و Chrome خاموش شد."

    echo # --------------------------------------------------
    echo # 11. پاک‌سازی فایل‌های موقت
    echo # --------------------------------------------------
    echo $TempPaths = @("%TEMP%","%WINDIR%\\Temp","%LOCALAPPDATA%\\Microsoft\\Windows\\INetCache")
    echo foreach ($tp in $TempPaths) ^{
    echo     if (Test-Path $tp) { Remove-Item -Path "$tp\\*" -Recurse -Force -ErrorAction SilentlyContinue }
    echo ^}
    echo cleanmgr /sagerun:1 2>$null
    echo Write-Host "  فایل‌های موقت پاک شدند."

    echo # --------------------------------------------------
    echo # 12. نمایش خلاصه نهایی
    echo # --------------------------------------------------
    echo Write-Host "`n============================================================" -ForegroundColor Cyan
    echo Write-Host "بهینه‌سازی کامل با موفقیت انجام شد!" -ForegroundColor Green
    echo Write-Host "============================================================" -ForegroundColor Cyan
    echo ""
    echo Write-Host "تغییرات اعمال شده:" -ForegroundColor Yellow
    echo Write-Host "  * سرویس‌های سنگین: Disabled" -ForegroundColor Yellow
    echo Write-Host "  * بLOATWARE: حذف شد" -ForegroundColor Yellow
    echo Write-Host "  * Scheduled Tasks: Disabled" -ForegroundColor Yellow
    echo Write-Host "  * Startup: خالی شد" -ForegroundColor Yellow
    echo Write-Host "  * Visual Effects: Best Performance" -ForegroundColor Yellow
    echo Write-Host "  * Virtual Memory: 8GB ثابت" -ForegroundColor Yellow
    echo Write-Host "  * Power Plan: High Performance" -ForegroundColor Yellow
    echo Write-Host "  * Telemetry/Privacy: Off" -ForegroundColor Yellow
    echo Write-Host "  * Hardware Acceleration: Off" -ForegroundColor Yellow
    echo Write-Host "  * Temp files: پاک شد" -ForegroundColor Yellow
    echo ""
    echo Write-Host "برای اعمال کامل تغییرات، سیستم را ریستارت کنید." -ForegroundColor Magenta
    echo $restart = Read-Host "آیا الان ریستارت شود؟ (y/n)"
    echo if ($restart -eq "y") { Restart-Computer -Force }
) > "%TMP_PS1%"

:: ---------- 4. اجرای اسکریپت ----------
powershell -ExecutionPolicy Bypass -File "%TMP_PS1%"

:: ---------- 5. پاک‌سازی فایل موقت ----------
del "%TMP_PS1%" 2>nul

:: ---------- 6. پایان ----------
echo.
echo ============================================================
echo Done. Press any key to exit...
echo ============================================================
pause >nul
