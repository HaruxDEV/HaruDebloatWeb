<#
.SYNOPSIS
    HaruDebloat Win11 - Minimalist Windows 11 Debloater & Optimizer
.AUTHOR
    HaruxDEV
.VERSION
    2.0.0
.LINK
    https://github.com/HaruxDEV/HaruDebloat-Win11
.DESCRIPTION
    One-liner friendly: irm https://raw.githubusercontent.com/HaruxDEV/HaruDebloat-Win11/main/HaruDebloat.ps1 | iex
    Removes AI (Copilot/Recall), 50+ bloatware apps, telemetry, configures DoH DNS, disables 35 services, 18 scheduled tasks, performance tweaks.
#>

# Auto-elevate if not admin
if (!([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Start-Process powershell.exe "-NoProfile -ExecutionPolicy Bypass -Command `"irm https://raw.githubusercontent.com/HaruxDEV/HaruDebloat-Win11/main/HaruDebloat.ps1 | iex`"" -Verb RunAs
    exit
}

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

function Write-Log { param([string]$msg, [ConsoleColor]$color = 'Green') Write-Host "  $msg" -ForegroundColor $color }
function Write-Step { param([string]$msg) Write-Host "`n[$(Get-Date -Format 'HH:mm:ss')] $msg" -ForegroundColor Cyan }

# --- Restore Point ---
Write-Step "Creando punto de restauración..."
try { Enable-ComputerRestore -Drive "C:" -ea 0; Checkpoint-Computer -Description "HaruDebloat Restore Point" -RestorePointType MODIFY_SETTINGS -ea Stop; Write-Log "Punto de restauración creado" } catch { Write-Log "No se pudo crear (¿deshabilitado?)" Yellow }

# --- Remove UWP Bloatware ---
Write-Step "Eliminando bloatware UWP (50+ apps)..."
@(
    'Microsoft.Copilot','Microsoft.Windows.Ai.Copilot.Provider','Microsoft.Windows.Recall','Microsoft.Windows.AIHost',
    'Microsoft.549981C3F5F10','Microsoft.GetHelp','Microsoft.Getstarted','Microsoft.People','Microsoft.SkypeApp',
    'Microsoft.YourPhone','Microsoft.ZuneMusic','Microsoft.ZuneVideo','Microsoft.BingWeather','Microsoft.BingNews',
    'Microsoft.BingFinance','Microsoft.BingSports','Microsoft.MicrosoftSolitaireCollection','Microsoft.Todos',
    'Microsoft.WindowsFeedbackHub','Microsoft.XboxApp','Microsoft.XboxGamingOverlay','Microsoft.XboxIdentityProvider',
    'Microsoft.XboxSpeechToTextOverlay','Microsoft.GamingApp','Microsoft.MixedReality.Portal','Microsoft.Paint3D',
    'Microsoft.3DBuilder','MicrosoftTeams','MSTeams','Microsoft.MicrosoftStickyNotes','Microsoft.OneConnect',
    'Microsoft.PowerAutomateDesktop','Microsoft.ScreenSketch','Microsoft.WebMediaExtensions','Microsoft.WebpImageExtension',
    'Microsoft.HEIFImageExtension','Microsoft.RawImageExtension','Microsoft.VP9VideoExtensions','Microsoft.HEVCVideoExtension',
    'Microsoft.AV1VideoExtension','Microsoft.WindowsSoundRecorder','Microsoft.WindowsCamera','Microsoft.Maps',
    'Microsoft.Messaging','Microsoft.MicrosoftOfficeHub','Microsoft.Office.OneNote','Microsoft.OutlookForWindows',
    'Microsoft.DevHome','Microsoft.WindowsDevHome'
) | ForEach-Object {
    Get-AppxPackage -AllUsers -Name $_ | Remove-AppxPackage -ea 0
    Get-AppxProvisionedPackage -Online | Where-Object DisplayName -eq $_ | Remove-AppxProvisionedPackage -Online -ea 0
    Write-Log "Eliminado: $_" DarkGray
}

# --- Registry: AI, Telemetry, Privacy ---
Write-Step "Aplicando claves de registro (IA, Telemetría, Privacidad)..."
$reg = @(
    # Copilot
    @{Path='HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot'; Name='TurnOffWindowsCopilot'; Value=1; Type='DWord'}
    @{Path='HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot'; Name='TurnOffWindowsCopilot'; Value=1; Type='DWord'}
    # Recall / AI
    @{Path='HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI'; Name='DisableAIDataAnalysis'; Value=1; Type='DWord'}
    @{Path='HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI'; Name='DisableRecall'; Value=1; Type='DWord'}
    # Telemetry
    @{Path='HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection'; Name='AllowTelemetry'; Value=0; Type='DWord'}
    @{Path='HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection'; Name='DoNotShowFeedbackNotifications'; Value=1; Type='DWord'}
    # ContentDeliveryManager (ads/suggestions)
    @{Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name='SystemPaneSuggestionsEnabled'; Value=0; Type='DWord'}
    @{Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name='SoftLandingEnabled'; Value=0; Type='DWord'}
    @{Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name='SubscribedContentEnabled'; Value=0; Type='DWord'}
    @{Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name='PreInstalledAppsEnabled'; Value=0; Type='DWord'}
    # Widgets
    @{Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='TaskbarDa'; Value=0; Type='DWord'}
    # SmartScreen
    @{Path='HKLM:\SOFTWARE\Policies\Microsoft\Windows\System'; Name='EnableSmartScreen'; Value=0; Type='DWord'}
    # Search web
    @{Path='HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search'; Name='DisableWebSearch'; Value=1; Type='DWord'}
    @{Path='HKCU:\Software\Policies\Microsoft\Windows\Windows Search'; Name='DisableWebSearch'; Value=1; Type='DWord'}
    # Game Bar / DVR / Mode
    @{Path='HKCU:\Software\Microsoft\GameBar'; Name='AllowAutoGameMode'; Value=0; Type='DWord'}
    @{Path='HKCU:\Software\Microsoft\GameBar'; Name='ShowStartupPanel'; Value=0; Type='DWord'}
    @{Path='HKCU:\System\GameConfigStore'; Name='GameDVR_Enabled'; Value=0; Type='DWord'}
    @{Path='HKCU:\Software\Microsoft\GameBar'; Name='GameModeEnabled'; Value=0; Type='DWord'}
    # Error Reporting
    @{Path='HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting'; Name='Disabled'; Value=1; Type='DWord'}
    @{Path='HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting'; Name='DontShowUI'; Value=1; Type='DWord'}
    @{Path='HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting'; Name='DoReport'; Value=0; Type='DWord'}
    # No auto-reboot on update
    @{Path='HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU'; Name='NoAutoRebootWithLoggedOnUsers'; Value=1; Type='DWord'}
    # Prefetch/Superfetch off (SSD)
    @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters'; Name='EnablePrefetcher'; Value=0; Type='DWord'}
    @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters'; Name='EnableSuperfetch'; Value=0; Type='DWord'}
    # Remote Desktop / Assistance
    @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server'; Name='fDenyTSConnections'; Value=1; Type='DWord'}
    @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\Remote Assistance'; Name='fAllowToGetHelp'; Value=0; Type='DWord'}
    # Fast Startup off
    @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power'; Name='HiberbootEnabled'; Value=0; Type='DWord'}
    # Foreground priority boost
    @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl'; Name='Win32PrioritySeparation'; Value=26; Type='DWord'}
    # Nearby Share off
    @{Path='HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CDP\Settings'; Name='EnableNearbySharing'; Value=0; Type='DWord'}
    # Sync provider notifications off
    @{Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='ShowSyncProviderNotifications'; Value=0; Type='DWord'}
    # DoH Cloudflare
    @{Path='HKLM:\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters'; Name='EnableAutoDoh'; Value=1; Type='DWord'}
    @{Path='HKLM:\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters'; Name='DohTemplate'; Value='https://cloudflare-dns.com/dns-query'; Type='String'}
    @{Path='HKLM:\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters'; Name='DohProvider'; Value='cloudflare'; Type='String'}
)
$reg | ForEach-Object {
    if (!(Test-Path $_.Path)) { New-Item -Path $_.Path -Force | Out-Null }
    Set-ItemProperty -Path $_.Path -Name $_.Name -Value $_.Value -Type $_.Type -ErrorAction SilentlyContinue
}
Write-Log "Registro aplicado (30+ claves)"

# --- DNS on active adapters ---
Write-Step "Configurando DNS Cloudflare (1.1.1.1) en adaptadores activos..."
Get-NetAdapter | Where-Object Status -eq 'Up' | ForEach-Object {
    Set-DnsClientServerAddress -InterfaceAlias $_.Name -ServerAddresses '1.1.1.1','1.0.0.1','2606:4700:4700::1111','2606:4700:4700::1001' -ea 0
    Write-Log "DNS aplicado a: $($_.Name)" DarkGray
}

# --- Disable Services ---
Write-Step "Desactivando 35 servicios de telemetría/innecesarios..."
@(
    'DiagTrack','dmwappushservice','TrkWks','WMPNetworkSvc','Fax','XblAuthManager','XblGameSave',
    'XboxNetApiSvc','PcaSvc','DiagnosticsHub.StandardCollector.Service','WdiSystemHost','WdiServiceHost',
    'SysMain','WSearch','PrintWorkflowService','MapsBroker','lfsvc','DeviceAssociationService',
    'PimIndexMaintenanceService','WerSvc','DmEnrollmentSvc','DeviceManagementEnrollmentSvc',
    'ClipSVC','LicenseManager','AppXDeploymentService','StateRepository','TimeBrokerSvc',
    'SystemEventsBroker','UserDataSvc','UnistoreSvc','WpnUserService','WpnService',
    'CDPUserSvc','CDPSvc','OneSyncSvc','MessagingService','ContactData','PimIndexMaintenanceSvc'
) | ForEach-Object {
    Set-Service -Name $_ -StartupType Disabled -ea 0
    Stop-Service -Name $_ -Force -ea 0
    Write-Log "Desactivado: $_" DarkGray
}

# --- Disable Scheduled Tasks ---
Write-Step "Desactivando 18 tareas programadas de telemetría..."
@(
    '\Microsoft\Windows\Application Experience\Microsoft Compatibility Appraiser',
    '\Microsoft\Windows\Application Experience\ProgramDataUpdater',
    '\Microsoft\Windows\Customer Experience Improvement Program\BthSQM',
    '\Microsoft\Windows\Customer Experience Improvement Program\Consolidator',
    '\Microsoft\Windows\Customer Experience Improvement Program\KernelCeipTask',
    '\Microsoft\Windows\Customer Experience Improvement Program\UsbCeip',
    '\Microsoft\Windows\DiskDiagnostic\Microsoft-Windows-DiskDiagnosticDataCollector',
    '\Microsoft\Windows\Maintenance\WinSAT',
    '\Microsoft\Windows\PI\Sqm-Tasks',
    '\Microsoft\Windows\Power Efficiency Diagnostics\AnalyzeSystem',
    '\Microsoft\Windows\RAC\RacTask',
    '\Microsoft\Windows\Windows Error Reporting\QueueReporting',
    '\Microsoft\Windows\WindowsUpdate\Scheduled Start',
    '\Microsoft\Windows\WindowsUpdate\Sihboot',
    '\Microsoft\Windows\WDI\ResolutionHost',
    '\Microsoft\Windows\WDI\WdiHost'
) | ForEach-Object {
    $taskPath = Split-Path $_
    $taskName = Split-Path $_ -Leaf
    Disable-ScheduledTask -TaskPath $taskPath -TaskName $taskName -ea 0
    Write-Log "Desactivada: $taskName" DarkGray
}

# --- Performance tweaks ---
Write-Step "Aplicando optimizaciones de rendimiento..."
powercfg /hibernate off 2>$null
Write-Log "Hibernación desactivada" DarkGray

# --- Cleanup ---
Write-Step "Limpiando archivos temporales y caché..."
@(
    "$env:SystemRoot\Temp\*","$env:LocalAppData\Temp\*","$env:SystemRoot\Prefetch\*",
    "$env:SystemRoot\Logs\*","$env:SystemRoot\ServiceProfiles\LocalService\AppData\Local\Temp\*",
    "$env:SystemRoot\ServiceProfiles\NetworkService\AppData\Local\Temp\*"
) | ForEach-Object { Remove-Item $_ -Recurse -Force -ea 0 }
Clear-RecycleBin -Force -ea 0
wsreset.exe 2>$null
Write-Log "Limpieza completada (Temp, Prefetch, Logs, Papelera, Store Cache)" DarkGray

# --- Done ---
Write-Host "`n========================================================" -ForegroundColor Cyan
Write-Host "  HaruDebloat Win11 v2.0.0 - Completado por HaruxDEV" -ForegroundColor Yellow
Write-Host "========================================================" -ForegroundColor Cyan
Write-Host "  Cambios aplicados:" -ForegroundColor Cyan
Write-Host "   - IA (Copilot, Recall, AI Host) desactivada" -ForegroundColor DarkGray
Write-Host "   - 50+ Bloatware UWP eliminado" -ForegroundColor DarkGray
Write-Host "   - Telemetría nivel 0 + 30 claves de privacidad" -ForegroundColor DarkGray
Write-Host "   - DNS DoH Cloudflare (1.1.1.1) en todos los adaptadores" -ForegroundColor DarkGray
Write-Host "   - 35 servicios desactivados + detenidos" -ForegroundColor DarkGray
Write-Host "   - 18 tareas programadas desactivadas" -ForegroundColor DarkGray
Write-Host "   - Rendimiento: Hibernación OFF, Prefetch=0, FastStartup OFF, GameBar OFF" -ForegroundColor DarkGray
Write-Host "   - Limpieza: Temp, Prefetch, Logs, Papelera, Store Cache" -ForegroundColor DarkGray
Write-Host "========================================================" -ForegroundColor Cyan
Write-Host "`n[!] REINICIA EL EQUIPO PARA APLICAR TODO." -ForegroundColor Yellow
Read-Host "Presiona Enter para salir"
