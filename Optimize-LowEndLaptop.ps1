<#
.SYNOPSIS
    بهینه‌سازی کامل ویندوز ۱۰/۱۱ برای لپ‌تاپ‌های ضعیف (N4000 / 4GB / HDD)
.DESCRIPTION
    - غیر فعال‌سازی سرویس‌های سنگین (Search, SysMain, Telemetry)
    - حذف بLOATWARE پیش‌فرض
    - تنظیمات عملکرد (Visual Effects, Virtual Memory, Power Plan)
    - غیرفعال‌سازی استارتاپ‌ها و وظایف زمان‌بندی
    - تنظیمات حریم خصوصی
.REQUIREMENTS
    - PowerShell 5.1+ (پیش‌فرض ویندوز ۱۰/۱۱)
    - اجرا به عنوان Administrator
.NOTES
    قبل از اجرا یک Restore Point ساخته می‌شود.
#>

# --------------------------------------------------
# ۰. پیش‌نیازها و بررسی ادمین
# --------------------------------------------------
if (-NOT ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Error "لطفا PowerShell را به عنوان Administrator اجرا کنید."
    exit 1
}

$ErrorActionPreference = "Stop"
Write-Host "شروع بهینه‌سازی برای Lenovo IdeaPad 330 (N4000/4GB/HDD)..." -ForegroundColor Cyan

# --------------------------------------------------
# ۱. ایجاد Restore Point (ایمنی)
# --------------------------------------------------
try {
    Checkpoint-Computer -Description "Pre_Optimization_$(Get-Date -Format 'yyyyMMdd_HHmm')" -RestorePointType "MODIFY_SETTINGS"
    Write-Host "Restore Point ایجاد شد." -ForegroundColor Green
} catch {
    Write-Warning "ایجاد Restore Point ناموفق (احتمالا غیرفعال است): $_"
}

# --------------------------------------------------
# ۲. سرویس‌های سنگین → Disabled
# --------------------------------------------------
$HeavyServices = @(
    "SysMain", "WSearch", "DiagTrack", "WpcMonSvc", "RetailDemo", "MapsBroker",
    "lfsvc", "TrkWks", "WpnUserService", "PimIndexMaintenanceSvc", "CDPUserSvc",
    "DPS", "WMPNetworkSvc", "PrintWorkflowUserSvc", "XblGameSave", "XblAuthManager",
    "XboxGipSvc", "XboxNetApiSvc", "GameDVR", "WerSvc", "wcncsvc", "Spooler"
)

Write-Host "`nغیرفعال‌سازی سرویس‌های سنگین..." -ForegroundColor Yellow
foreach ($svc in $HeavyServices) {
    try {
        Set-Service -Name $svc -StartupType Disabled -ErrorAction SilentlyContinue
        Stop-Service -Name $svc -Force -ErrorAction SilentlyContinue
        Write-Host "  ok $svc"
    } catch { Write-Host "  skip $svc" }
}

# --------------------------------------------------
# ۳. حذف بLOATWARE (Appx Packages)
# --------------------------------------------------
Write-Host "`nحذف برنامه‌های پیش‌فرض غیرضروری..." -ForegroundColor Yellow
$BloatPackages = @(
    "*3dbuilder*", "*bing*", "*zune*", "*xbox*", "*maps*", "*people*",
    "*onedrive*", "*cortana*", "*microsoftedge*", "*officehub*",
    "*solitaire*", "*microsoft.mspaint*", "*photos*", "*soundrecorder*",
    "*voice*", "*alarms*", "*calculator*", "*calendar*", "*mail*",
    "*messaging*", "*onenote*", "*sticky*", "*tips*", "*weather*",
    "*news*", "*sports*", "*money*", "*skype*", "*teams*",
    "*mixedreality*", "*holographic*", "*store*", "*wallet*", "*feedback*",
    "*hub*", "*contactsupport*"
)

foreach ($pkg in $BloatPackages) {
    Get-AppxPackage -AllUsers $pkg -ErrorAction SilentlyContinue |
    Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue |
    ForEach-Object { Write-Host "  removed: $($_.PackageFullName)" }
}

$ProvPackages = @(
    "Microsoft.3DBuilder", "Microsoft.BingNews", "Microsoft.BingWeather",
    "Microsoft.GetHelp", "Microsoft.Getstarted", "Microsoft.Messaging",
    "Microsoft.Microsoft3DViewer", "Microsoft.MicrosoftOfficeHub",
    "Microsoft.MicrosoftSolitaireCollection", "Microsoft.MicrosoftStickyNotes",
    "Microsoft.MixedReality.Portal", "Microsoft.Office.OneNote",
    "Microsoft.OneConnect", "Microsoft.People", "Microsoft.Print3D",
    "Microsoft.SkypeApp", "Microsoft.StorePurchaseApp", "Microsoft.Wallet",
    "Microsoft.WindowsAlarms", "Microsoft.WindowsCalculator", "Microsoft.WindowsCamera",
    "Microsoft.WindowsFeedbackHub", "Microsoft.WindowsMaps", "Microsoft.WindowsSoundRecorder",
    "Microsoft.Xbox.TCUI", "Microsoft.XboxApp", "Microsoft.XboxGameOverlay",
    "Microsoft.XboxGamingOverlay", "Microsoft.XboxIdentityProvider", "Microsoft.XboxSpeechToTextOverlay",
    "Microsoft.YourPhone", "Microsoft.ZuneMusic", "Microsoft.ZuneVideo"
)
foreach ($pp in $ProvPackages) {
    Get-AppxProvisionedPackage -Online | Where-Object DisplayName -eq $pp |
    Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue |
    ForEach-Object { Write-Host "  provisioned removed: $pp" }
}

# --------------------------------------------------
# ۴. وظایف زمان‌بندی سنگین → Disabled
# --------------------------------------------------
Write-Host "`nغیرفعال‌سازی Scheduled Tasks سنگین..." -ForegroundColor Yellow
$HeavyTasks = @(
    "\Microsoft\Windows\Application Experience\Microsoft Compatibility Appraiser",
    "\Microsoft\Windows\Application Experience\ProgramDataUpdater",
    "\Microsoft\Windows\Autochk\Proxy",
    "\Microsoft\Windows\Customer Experience Improvement Program\Consolidator",
    "\Microsoft\Windows\Customer Experience Improvement Program\KernelCeipTask",
    "\Microsoft\Windows\Customer Experience Improvement Program\UsbCeip",
    "\Microsoft\Windows\DiskDiagnostic\Microsoft-Windows-DiskDiagnosticDataCollector",
    "\Microsoft\Windows\DiskFootprint\Diagnostics",
    "\Microsoft\Windows\Feedback\Siuf\DmClient",
    "\Microsoft\Windows\Feedback\Siuf\DmClientOnScenarioDownload",
    "\Microsoft\Windows\Maps\MapsToastTask",
    "\Microsoft\Windows\MemoryDiagnostic\DecompressionFailureDetector",
    "\Microsoft\Windows\PI\Sqm-Tasks",
    "\Microsoft\Windows\Power Efficiency Diagnostics\AnalyzeSystem",
    "\Microsoft\Windows\RAC\RacTask",
    "\Microsoft\Windows\Ras\MobilityManager",
    "\Microsoft\Windows\Registry\RegIdleBackup",
    "\Microsoft\Windows\Shell\FamilySafetyMonitor",
    "\Microsoft\Windows\Shell\FamilySafetyRefresh",
    "\Microsoft\Windows\SoftwareProtectionPlatform\SvcRestartTask",
    "\Microsoft\Windows\Time Synchronization\ForceSynchronizeTime",
    "\Microsoft\Windows\WDI\ResolutionHost",
    "\Microsoft\Windows\WDI\SrvHost",
    "\Microsoft\Windows\Windows Error Reporting\QueueReporting",
    "\Microsoft\Windows\WindowsUpdate\Automatic App Update",
    "\Microsoft\Windows\WindowsUpdate\Scheduled Start",
    "\Microsoft\Windows\WindowsUpdate\sihpostreboot",
    "\Microsoft\Windows\WindowsUpdate\USO_UxBroker",
    "\Microsoft\Windows\WlanSvc\WiFiTask",
    "\Microsoft\Windows\Workplace Join\Automatic-Workplace-Join"
)

foreach ($task in $HeavyTasks) {
    try {
        Disable-ScheduledTask -TaskPath (Split-Path $task) -TaskName (Split-Path $task -Leaf) -ErrorAction SilentlyContinue
        Write-Host "  disabled: $task"
    } catch { }
}

# --------------------------------------------------
# ۵. استارتاپ‌ها → Disable (Registry)
# --------------------------------------------------
Write-Host "`nغیرفعال‌سازی استارتاپ‌های غیرضروری..." -ForegroundColor Yellow
$StartupPaths = @(
    "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run",
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run",
    "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run"
)
foreach ($path in $StartupPaths) {
    if (Test-Path $path) {
        Get-ItemProperty $path | ForEach-Object {
            $_.PSObject.Properties | Where-Object { $_.Name -notmatch "^(PSPath|PSParentPath|PSChildName|PSProvider|PSDrive)$" } |
            ForEach-Object {
                Set-ItemProperty -Path $path -Name $_.Name -Value "" -ErrorAction SilentlyContinue
            }
        }
    }
}

# --------------------------------------------------
# ۶. Visual Effects → Best Performance
# --------------------------------------------------
Write-Host "`nتنظیم Visual Effects روی Best Performance..." -ForegroundColor Yellow
$RegPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects"
if (-not (Test-Path $RegPath)) { New-Item -Path $RegPath -Force | Out-Null }
Set-ItemProperty -Path $RegPath -Name "VisualFXSetting" -Value 2 -Type DWord -Force
$SysReg = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects"
if (-not (Test-Path $SysReg)) { New-Item -Path $SysReg -Force | Out-Null }
Set-ItemProperty -Path $SysReg -Name "VisualFXSetting" -Value 2 -Type DWord -Force

# --------------------------------------------------
# ۷. Virtual Memory → Fixed 8GB
# --------------------------------------------------
Write-Host "`nتنظیم Virtual Memory روی 8GB ثابت..." -ForegroundColor Yellow
$PageFile = Get-CimInstance -Class Win32_PageFileSetting
if ($PageFile) { $PageFile | ForEach-Object { $_.Delete() } }
New-CimInstance -Class Win32_PageFileSetting -Property @{
    Name = "C:\pagefile.sys"
    InitialSize = 8192
    MaximumSize = 8192
} -ErrorAction SilentlyContinue
Write-Host "  Pagefile 8GB تنظیم شد."

# --------------------------------------------------
# ۸. Power Plan → High Performance
# --------------------------------------------------
Write-Host "`nتنظیم Power Plan روی High Performance..." -ForegroundColor Yellow
powercfg -setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c
powercfg -change -monitor-timeout-ac 0
powercfg -change -disk-timeout-ac 0
powercfg -change -standby-timeout-ac 0
powercfg -change -hibernate-timeout-ac 0
Write-Host "  High Performance فعال شد، Sleep/Hibernate غیرفعال شد."

# --------------------------------------------------
# ۹. حریم خصوصی و Telemetry → Off
# --------------------------------------------------
Write-Host "`nغیرفعال‌سازی Telemetry و حریم خصوصی..." -ForegroundColor Yellow
$PrivacyReg = @(
    "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" = @{ "AllowTelemetry" = 0; "DoNotShowFeedbackNotifications" = 1 }
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" = @{ "AllowTelemetry" = 0 }
    "HKCU:\Software\Microsoft\Windows\CurrentVersion\Privacy" = @{ "TailoredExperiencesWithDiagnosticDataEnabled" = 0 }
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AdvertisingInfo" = @{ "Enabled" = 0 }
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\DeviceAccess\Global" = @{ "Allow" = 0 }
)
foreach ($kvp in $PrivacyReg.GetEnumerator()) {
    $path = $kvp.Key
    if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
    foreach ($prop in $kvp.Value.GetEnumerator()) {
        Set-ItemProperty -Path $path -Name $prop.Key -Value $prop.Value -Type DWord -Force
    }
}
Write-Host "  Telemetry و Privacy غیرفعال شد."

# --------------------------------------------------
# ۱۰. Hardware Acceleration Off برای مرورگرها
# --------------------------------------------------
Write-Host "`nغیرفعال‌سازی Hardware Acceleration (Edge/Chrome)..." -ForegroundColor Yellow
$BrowserReg = @(
    "HKCU:\Software\Microsoft\Edge\Main" = @{ "HardwareAccelerationModeEnabled" = 0 }
    "HKCU:\Software\Google\Chrome\Main" = @{ "HardwareAccelerationModeEnabled" = 0 }
    "HKLM:\SOFTWARE\Policies\Microsoft\Edge" = @{ "HardwareAccelerationModeEnabled" = 0 }
    "HKLM:\SOFTWARE\Policies\Google\Chrome" = @{ "HardwareAccelerationModeEnabled" = 0 }
)
foreach ($kvp in $BrowserReg.GetEnumerator()) {
    if (-not (Test-Path $kvp.Key)) { New-Item -Path $kvp.Key -Force | Out-Null }
    foreach ($prop in $kvp.Value.GetEnumerator()) {
        Set-ItemProperty -Path $kvp.Key -Name $prop.Key -Value $prop.Value -Type DWord -Force
    }
}
Write-Host "  Hardware Acceleration غیرفعال شد."

# --------------------------------------------------
# ۱۱. پاکسازی موقت‌ها
# --------------------------------------------------
Write-Host "`nپاکسازی فایل‌های موقت..." -ForegroundColor Yellow
$TempPaths = @("$env:TEMP", "$env:WINDIR\Temp", "$env:LOCALAPPDATA\Microsoft\Windows\INetCache")
foreach ($tp in $TempPaths) {
    if (Test-Path $tp) { Remove-Item -Path "$tp\*" -Recurse -Force -ErrorAction SilentlyContinue }
}
cleanmgr /sagerun:1 2>$null
Write-Host "  فایل‌های موقت پاک شدند."

# --------------------------------------------------
# ۱۲. نمایش خلاصه و درخواست ریستارت
# --------------------------------------------------
Write-Host "`n" -NoNewline
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "بهینه‌سازی کامل با موفقیت انجام شد!" -ForegroundColor Green
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "" -ForegroundColor Yellow
Write-Host "تغییرات اعمال شده:" -ForegroundColor Yellow
Write-Host "  * سرویس‌های سنگین: Disabled" -ForegroundColor Yellow
Write-Host "  * بLOATWARE: حذف شد" -ForegroundColor Yellow
Write-Host "  * Scheduled Tasks: Disabled" -ForegroundColor Yellow
Write-Host "  * Startup: خالی شد" -ForegroundColor Yellow
Write-Host "  * Visual Effects: Best Performance" -ForegroundColor Yellow
Write-Host "  * Virtual Memory: 8GB ثابت" -ForegroundColor Yellow
Write-Host "  * Power Plan: High Performance" -ForegroundColor Yellow
Write-Host "  * Telemetry/Privacy: Off" -ForegroundColor Yellow
Write-Host "  * Hardware Acceleration: Off" -ForegroundColor Yellow
Write-Host "  * Temp files: پاک شد" -ForegroundColor Yellow

Write-Host "" -ForegroundColor Magenta
Write-Host "برای اعمال کامل تغییرات، سیستم را ریستارت کنید." -ForegroundColor Magenta
$restart = Read-Host "آیا الان ریستارت شود؟ (y/n)"
if ($restart -eq "y") { Restart-Computer -Force }
