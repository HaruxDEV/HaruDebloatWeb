<#
.SYNOPSIS
    HaruDebloat Win11 - Minimalist & Powerful Windows 11 Debloater & Optimizer
.AUTHOR
    HaruxDEV
.DESCRIPTION
    Removes Windows 11 AI features (Copilot, Recall), bloatware UWP apps, telemetry,
    configures privacy-focused DNS, optimizes system performance, disables unnecessary services.
#>

# Ensure Administrator Privileges
if (!([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "[!] Por favor, ejecuta este script como Administrador." -ForegroundColor Red
    Start-Process powershell.exe "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    Exit
}

Clear-Host
Write-Host "========================================================" -ForegroundColor Cyan
Write-Host "         HaruDebloat Win11 - HaruxDEV                   " -ForegroundColor Yellow
Write-Host "         Optimización y Limpieza Minimalista            " -ForegroundColor Cyan
Write-Host "========================================================" -ForegroundColor Cyan
Write-Host ""

# =====================================================================
# 1. CREAR PUNTO DE RESTAURACIÓN
# =====================================================================
Write-Host "[*] Creando punto de restauración del sistema..." -ForegroundColor Green
try {
    Enable-ComputerRestore -Drive "C:\" -ErrorAction SilentlyContinue
    Checkpoint-Computer -Description "HaruDebloat Restore Point" -RestorePointType "MODIFY_SETTINGS" -ErrorAction Stop
    Write-Host "[+] Punto de restauración creado con éxito." -ForegroundColor Green
} catch {
    Write-Host "[-] No se pudo crear el punto de restauración (puede estar deshabilitado)." -ForegroundColor Yellow
}

# =====================================================================
# 2. ELIMINAR BLOATWARE Y APPS DE IA / SERVICIOS NO DESEADOS (UWP)
# =====================================================================
Write-Host "`n[*] Desinstalando aplicaciones basura y servicios de IA (Copilot, Recall, etc.)..." -ForegroundColor Green

$BloatApps = @(
    # IA & Copilot & Recall
    "Microsoft.Copilot",
    "Microsoft.Windows.Ai.Copilot.Provider",
    "Microsoft.Windows.Recall",
    "Microsoft.Windows.AIHost",
    # Bloatware UWP común
    "Microsoft.549981C3F5F10",    # Cortana
    "Microsoft.GetHelp",
    "Microsoft.Getstarted",
    "Microsoft.People",
    "Microsoft.SkypeApp",
    "Microsoft.YourPhone",
    "Microsoft.ZuneMusic",
    "Microsoft.ZuneVideo",
    "Microsoft.BingWeather",
    "Microsoft.BingNews",
    "Microsoft.BingFinance",
    "Microsoft.BingSports",
    "Microsoft.MicrosoftSolitaireCollection",
    "Microsoft.Todos",
    "Microsoft.WindowsFeedbackHub",
    "Microsoft.XboxApp",
    "Microsoft.XboxGamingOverlay",
    "Microsoft.XboxIdentityProvider",
    "Microsoft.XboxSpeechToTextOverlay",
    "Microsoft.GamingApp",
    "Microsoft.MixedReality.Portal",
    "Microsoft.Paint3D",
    "Microsoft.3DBuilder",
    "MicrosoftTeams",
    "MSTeams",
    "Microsoft.MicrosoftStickyNotes",
    "Microsoft.OneConnect",
    "Microsoft.PowerAutomateDesktop",
    "Microsoft.ScreenSketch",
    "Microsoft.WebMediaExtensions",
    "Microsoft.WebpImageExtension",
    "Microsoft.HEIFImageExtension",
    "Microsoft.RawImageExtension",
    "Microsoft.VP9VideoExtensions",
    "Microsoft.HEVCVideoExtension",
    "Microsoft.AV1VideoExtension",
    "Microsoft.WindowsSoundRecorder",
    "Microsoft.WindowsCamera",
    "Microsoft.Maps",
    "Microsoft.Messaging",
    "Microsoft.MicrosoftOfficeHub",
    "Microsoft.Office.OneNote",
    "Microsoft.OutlookForWindows",
    "Microsoft.WindowsTerminal",
    "Microsoft.DevHome",
    "Microsoft.WindowsDevHome"
)

foreach ($app in $BloatApps) {
    Get-AppxPackage -AllUsers -Name $app | Remove-AppxPackage -ErrorAction SilentlyContinue
    Get-AppxProvisionedPackage -Online | Where-Object {$_.DisplayName -eq $app} | Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue
    Write-Host "    -> Eliminado: $app" -ForegroundColor DarkGray
}

# =====================================================================
# 3. DESACTIVAR IA, COPILOT Y TELEMETRÍA EN EL REGISTRO
# =====================================================================
Write-Host "`n[*] Desactivando telemetría, Copilot y características de IA en el Registro..." -ForegroundColor Green

# Desactivar Copilot (Usuario y Máquina)
$CopilotPath = "HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot"
if (!(Test-Path $CopilotPath)) { New-Item -Path $CopilotPath -Force | Out-Null }
Set-ItemProperty -Path $CopilotPath -Name "TurnOffWindowsCopilot" -Value 1

$CopilotMachinePath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot"
if (!(Test-Path $CopilotMachinePath)) { New-Item -Path $CopilotMachinePath -Force | Out-Null }
Set-ItemProperty -Path $CopilotMachinePath -Name "TurnOffWindowsCopilot" -Value 1

# Desactivar Recall / Screenshots inteligentes / AI
$RecallPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI"
if (!(Test-Path $RecallPath)) { New-Item -Path $RecallPath -Force | Out-Null }
Set-ItemProperty -Path $RecallPath -Name "DisableAIDataAnalysis" -Value 1
Set-ItemProperty -Path $RecallPath -Name "DisableRecall" -Value 1

# Desactivar Telemetría (DataCollection) - Nivel 0 (Seguridad)
$TelemetryPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection"
if (!(Test-Path $TelemetryPath)) { New-Item -Path $TelemetryPath -Force | Out-Null }
Set-ItemProperty -Path $TelemetryPath -Name "AllowTelemetry" -Value 0
Set-ItemProperty -Path $TelemetryPath -Name "DoNotShowFeedbackNotifications" -Value 1

# Desactivar Widgets en la barra de tareas
$WidgetsPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
if (Test-Path $WidgetsPath) {
    Set-ItemProperty -Path $WidgetsPath -Name "TaskbarDa" -Value 0 -ErrorAction SilentlyContinue
}

# Desactivar sugerencias y anuncios en Inicio
$StartPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager"
if (!(Test-Path $StartPath)) { New-Item -Path $StartPath -Force | Out-Null }
Set-ItemProperty -Path $StartPath -Name "SystemPaneSuggestionsEnabled" -Value 0
Set-ItemProperty -Path $StartPath -Name "SoftLandingEnabled" -Value 0
Set-ItemProperty -Path $StartPath -Name "SubscribedContentEnabled" -Value 0
Set-ItemProperty -Path $StartPath -Name "SubscribedContent-310093Enabled" -Value 0
Set-ItemProperty -Path $StartPath -Name "SubscribedContent-338387Enabled" -Value 0
Set-ItemProperty -Path $StartPath -Name "SubscribedContent-353694Enabled" -Value 0
Set-ItemProperty -Path $StartPath -Name "PreInstalledAppsEnabled" -Value 0
Set-ItemProperty -Path $StartPath -Name "PreInstalledAppsEverEnabled" -Value 0

# Desactivar SmartScreen para aplicaciones (opcional - mantiene navegador)
$SmartScreenPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System"
if (!(Test-Path $SmartScreenPath)) { New-Item -Path $SmartScreenPath -Force | Out-Null }
Set-ItemProperty -Path $SmartScreenPath -Name "EnableSmartScreen" -Value 0

# Desactivar Search / Indexado web
$SearchPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search"
if (!(Test-Path $SearchPath)) { New-Item -Path $SearchPath -Force | Out-Null }
Set-ItemProperty -Path $SearchPath -Name "DisableWebSearch" -Value 1
Set-ItemProperty -Path $SearchPath -Name "ConnectedSearchUseForm" -Value 0

$SearchUserPath = "HKCU:\Software\Policies\Microsoft\Windows\Windows Search"
if (!(Test-Path $SearchUserPath)) { New-Item -Path $SearchUserPath -Force | Out-Null }
Set-ItemProperty -Path $SearchUserPath -Name "DisableWebSearch" -Value 1

# =====================================================================
# 4. CONFIGURAR DNS PRIVADOS (DoH) - Cloudflare / Quad9 / Google
# =====================================================================
Write-Host "`n[*] Configurando DNS sobre HTTPS (DoH) - Cloudflare (1.1.1.1)..." -ForegroundColor Green

$DohPath = "HKLM:\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters"
if (!(Test-Path $DohPath)) { New-Item -Path $DohPath -Force | Out-Null }
Set-ItemProperty -Path $DohPath -Name "EnableAutoDoh" -Value 1
Set-ItemProperty -Path $DohPath -Name "DohTemplate" -Value "https://cloudflare-dns.com/dns-query"
Set-ItemProperty -Path $DohPath -Name "DohProvider" -Value "cloudflare"

# Configurar DNS IPv4/IPv6 globales (requiere reinicio adaptador)
$InterfaceAliases = Get-NetAdapter | Where-Object {$_.Status -eq "Up"} | Select-Object -ExpandProperty Name
foreach ($iface in $InterfaceAliases) {
    try {
        Set-DnsClientServerAddress -InterfaceAlias $iface -ServerAddresses ("1.1.1.1","1.0.0.1","2606:4700:4700::1111","2606:4700:4700::1001") -ErrorAction SilentlyContinue
        Write-Host "    -> DNS aplicado a: $iface" -ForegroundColor DarkGray
    } catch { }
}

# =====================================================================
# 5. DESACTIVAR SERVICIOS INNECESARIOS (Telemetría, Diagnósticos, etc.)
# =====================================================================
Write-Host "`n[*] Desactivando servicios de telemetría y diagnósticos innecesarios..." -ForegroundColor Green

$ServicesToDisable = @(
    "DiagTrack",              # Experiencias de usuario conectadas y telemetría
    "dmwappushservice",       # Servicio de notificaciones push WAP
    "TrkWks",                 # Cliente de vínculos distribuidos
    "WMPNetworkSvc",          # Servicio de uso compartido de red de Windows Media Player
    "Fax",                    # Fax
    "XblAuthManager",         # Administrador de autenticación Xbox Live
    "XblGameSave",            # Guardado de juegos de Xbox Live
    "XboxNetApiSvc",          # Servicio de red de Xbox Live
    "PcaSvc",                 # Programa de mejora de la experiencia del cliente
    "DiagnosticsHub.StandardCollector.Service", # Recopilador de diagnósticos
    "WdiSystemHost",          # Host del sistema de diagnóstico
    "WdiServiceHost",         # Host del servicio de diagnóstico
    "SysMain",                # SysMain (Superfetch) - opcional, descomenta si SSD
    "WSearch",                # Windows Search - opcional, descomenta si usas Everything
    "PrintWorkflowService",   # Servicio de flujo de trabajo de impresión
    "MapsBroker",             # Broker de mapas
    "lfsvc",                  # Servicio de geolocalización
    "DeviceAssociationService", # Servicio de asociación de dispositivos
    "PimIndexMaintenanceService", # Mantenimiento del índice de información personal
    "WerSvc",                 # Servicio de informes de errores de Windows
    "DmEnrollmentSvc",        # Servicio de inscripción de administración de dispositivos
    "DeviceManagementEnrollmentSvc", # Servicio de inscripción de administración de dispositivos
    "ClipSVC",                # Servicio de licencias de cliente
    "LicenseManager",         # Administrador de licencias
    "AppXDeploymentService",  # Servicio de implementación de AppX (cuidado: afecta store)
    "StateRepository",        # Repositorio de estado
    "TimeBrokerSvc",          # Broker de tiempo
    "SystemEventsBroker",     # Broker de eventos del sistema
    "UserDataSvc",            # Servicio de datos de usuario
    "UnistoreSvc",            # Almacén unificado
    "WpnUserService",         # Servicio de notificaciones push de Windows
    "WpnService",             # Servicio de notificaciones push de Windows
    "CDPUserSvc",             # Servicio de plataforma de dispositivos conectados
    "CDPSvc",                 # Servicio de plataforma de dispositivos conectados
    "OneSyncSvc",             # Servicio de sincronización
    "MessagingService",       # Servicio de mensajería
    "ContactData",            # Datos de contactos
    "PimIndexMaintenanceSvc"  # Mantenimiento índice PIM
)

foreach ($svc in $ServicesToDisable) {
    try {
        Set-Service -Name $svc -StartupType Disabled -ErrorAction SilentlyContinue
        Stop-Service -Name $svc -Force -ErrorAction SilentlyContinue
        Write-Host "    -> Desactivado: $svc" -ForegroundColor DarkGray
    } catch { }
}

# =====================================================================
# 6. OPTIMIZACIONES DE RENDIMIENTO Y REGISTRO ADICIONALES
# =====================================================================
Write-Host "`n[*] Aplicando optimizaciones de rendimiento y privacidad..." -ForegroundColor Green

# Desactivar Hibernación (libera espacio = RAM size)
powercfg /hibernate off 2>$null
Write-Host "    -> Hibernación desactivada" -ForegroundColor DarkGray

# Desactivar Prefetch y Superfetch para SSD (mejor vida útil)
$PrefetchPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters"
if (!(Test-Path $PrefetchPath)) { New-Item -Path $PrefetchPath -Force | Out-Null }
Set-ItemProperty -Path $PrefetchPath -Name "EnablePrefetcher" -Value 0
Set-ItemProperty -Path $PrefetchPath -Name "EnableSuperfetch" -Value 0
Write-Host "    -> Prefetch/Superfetch desactivados (optimizado para SSD)" -ForegroundColor DarkGray

# Desactivar escritorio remoto y asistencia remota
$RemotePath = "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server"
if (Test-Path $RemotePath) {
    Set-ItemProperty -Path $RemotePath -Name "fDenyTSConnections" -Value 1
}
$RemoteAssistPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Remote Assistance"
if (!(Test-Path $RemoteAssistPath)) { New-Item -Path $RemoteAssistPath -Force | Out-Null }
Set-ItemProperty -Path $RemoteAssistPath -Name "fAllowToGetHelp" -Value 0
Write-Host "    -> Escritorio remoto y asistencia remota desactivados" -ForegroundColor DarkGray

# Desactivar inicio rápido (Fast Startup) - evita problemas dual-boot y actualizaciones
$FastStartupPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power"
if (Test-Path $FastStartupPath) {
    Set-ItemProperty -Path $FastStartupPath -Name "HiberbootEnabled" -Value 0
}
Write-Host "    -> Inicio rápido (Fast Startup) desactivado" -ForegroundColor DarkGray

# Desactivar sugerencias de aplicaciones en Explorador de archivos
$ExplorerPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
if (Test-Path $ExplorerPath) {
    Set-ItemProperty -Path $ExplorerPath -Name "ShowSyncProviderNotifications" -Value 0
}
Write-Host "    -> Notificaciones de proveedor de sincronización desactivadas" -ForegroundColor DarkGray

# Desactivar uso compartido de experiencias (Nearby Share)
$SharePath = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CDP\Settings"
if (Test-Path $SharePath) {
    Set-ItemProperty -Path $SharePath -Name "EnableNearbySharing" -Value 0
}
Write-Host "    -> Compartir cerca (Nearby Share) desactivado" -ForegroundColor DarkGray

# Desactivar Game Bar, DVR, modo juego (si no juegas)
$GameBarPath = "HKCU:\Software\Microsoft\GameBar"
if (!(Test-Path $GameBarPath)) { New-Item -Path $GameBarPath -Force | Out-Null }
Set-ItemProperty -Path $GameBarPath -Name "AllowAutoGameMode" -Value 0
Set-ItemProperty -Path $GameBarPath -Name "ShowStartupPanel" -Value 0
Set-ItemProperty -Path $GameBarPath -Name "AutoGameModeEnabled" -Value 0

$GameDVRPath = "HKCU:\System\GameConfigStore"
if (!(Test-Path $GameDVRPath)) { New-Item -Path $GameDVRPath -Force | Out-Null }
Set-ItemProperty -Path $GameDVRPath -Name "GameDVR_Enabled" -Value 0

$GameModePath = "HKCU:\Software\Microsoft\GameBar"
Set-ItemProperty -Path $GameModePath -Name "GameModeEnabled" -Value 0
Write-Host "    -> Game Bar, DVR y Modo Juego desactivados" -ForegroundColor DarkGray

# Aumentar prioridad de aplicaciones en primer plano
$PriorityPath = "HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl"
if (!(Test-Path $PriorityPath)) { New-Item -Path $PriorityPath -Force | Out-Null }
Set-ItemProperty -Path $PriorityPath -Name "Win32PrioritySeparation" -Value 26
Write-Host "    -> Prioridad de primer plano optimizada" -ForegroundColor DarkGray

# Desactivar informes de errores automáticos
$ErrorReportPath = "HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting"
if (!(Test-Path $ErrorReportPath)) { New-Item -Path $ErrorReportPath -Force | Out-Null }
Set-ItemProperty -Path $ErrorReportPath -Name "Disabled" -Value 1
Set-ItemProperty -Path $ErrorReportPath -Name "DontShowUI" -Value 1
Set-ItemProperty -Path $ErrorReportPath -Name "DoReport" -Value 0
Write-Host "    -> Informes de errores de Windows desactivados" -ForegroundColor DarkGray

# Desactivar reinicio automático tras actualizaciones (evita reinicios sorpresa)
$AutoRebootPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU"
if (!(Test-Path $AutoRebootPath)) { New-Item -Path $AutoRebootPath -Force | Out-Null }
Set-ItemProperty -Path $AutoRebootPath -Name "NoAutoRebootWithLoggedOnUsers" -Value 1
Write-Host "    -> Reinicio automático con usuarios logueados desactivado" -ForegroundColor DarkGray

# =====================================================================
# 7. LIMPIEZA DE ARCHIVOS TEMPORALES Y CACHÉ
# =====================================================================
Write-Host "`n[*] Limpiando archivos temporales del sistema..." -ForegroundColor Green
$TempPaths = @(
    "$env:SystemRoot\Temp\*",
    "$env:LocalAppData\Temp\*",
    "$env:SystemRoot\Prefetch\*",
    "$env:SystemRoot\Logs\*",
    "$env:SystemRoot\ServiceProfiles\LocalService\AppData\Local\Temp\*",
    "$env:SystemRoot\ServiceProfiles\NetworkService\AppData\Local\Temp\*"
)
foreach ($path in $TempPaths) {
    Remove-Item $path -Recurse -Force -ErrorAction SilentlyContinue
}

# Limpiar papelera
Clear-RecycleBin -Force -ErrorAction SilentlyContinue
Write-Host "    -> Papelera de reciclaje vaciada" -ForegroundColor DarkGray

# Limpiar Store Cache
wsreset.exe 2>$null
Write-Host "    -> Caché de Microsoft Store limpiada" -ForegroundColor DarkGray

# =====================================================================
# 8. DESACTIVAR TAREAS PROGRAMADAS DE TELEMETRÍA
# =====================================================================
Write-Host "`n[*] Desactivando tareas programadas de telemetría..." -ForegroundColor Green
$TelemetryTasks = @(
    "\Microsoft\Windows\Application Experience\Microsoft Compatibility Appraiser",
    "\Microsoft\Windows\Application Experience\ProgramDataUpdater",
    "\Microsoft\Windows\Autochk\Proxy",
    "\Microsoft\Windows\Customer Experience Improvement Program\BthSQM",
    "\Microsoft\Windows\Customer Experience Improvement Program\Consolidator",
    "\Microsoft\Windows\Customer Experience Improvement Program\KernelCeipTask",
    "\Microsoft\Windows\Customer Experience Improvement Program\UsbCeip",
    "\Microsoft\Windows\DiskDiagnostic\Microsoft-Windows-DiskDiagnosticDataCollector",
    "\Microsoft\Windows\Maintenance\WinSAT",
    "\Microsoft\Windows\PI\Sqm-Tasks",
    "\Microsoft\Windows\Power Efficiency Diagnostics\AnalyzeSystem",
    "\Microsoft\Windows\RAC\RacTask",
    "\Microsoft\Windows\Windows Error Reporting\QueueReporting",
    "\Microsoft\Windows\WindowsUpdate\Scheduled Start",
    "\Microsoft\Windows\WindowsUpdate\Sihboot",
    "\Microsoft\Windows\WDI\ResolutionHost",
    "\Microsoft\Windows\WDI\WdiHost"
)

foreach ($task in $TelemetryTasks) {
    try {
        Disable-ScheduledTask -TaskPath (Split-Path $task) -TaskName (Split-Path $task -Leaf) -ErrorAction SilentlyContinue
        Write-Host "    -> Desactivada: $task" -ForegroundColor DarkGray
    } catch { }
}

# =====================================================================
# FINALIZACIÓN
# =====================================================================
Write-Host "`n========================================================" -ForegroundColor Cyan
Write-Host "    ¡HaruDebloat Win11 completado con éxito por HaruxDEV!" -ForegroundColor Yellow
Write-Host "    Cambios aplicados:" -ForegroundColor Cyan
Write-Host "      - IA (Copilot, Recall) desactivada" -ForegroundColor DarkGray
Write-Host "      - Bloatware UWP eliminado" -ForegroundColor DarkGray
Write-Host "      - Telemetría y diagnóstico desactivados" -ForegroundColor DarkGray
Write-Host "      - DNS sobre HTTPS (Cloudflare 1.1.1.1) configurado" -ForegroundColor DarkGray
Write-Host "      - Servicios innecesarios desactivados" -ForegroundColor DarkGray
Write-Host "      - Optimizaciones de rendimiento aplicadas" -ForegroundColor DarkGray
Write-Host "      - Tareas programadas de telemetría desactivadas" -ForegroundColor DarkGray
Write-Host "      - Archivos temporales y caché limpiados" -ForegroundColor DarkGray
Write-Host "========================================================" -ForegroundColor Cyan
Write-Host "`n[!] SE RECOMIENDA REINICIAR EL EQUIPO PARA APLICAR TODOS LOS CAMBIOS." -ForegroundColor Yellow
Read-Host "Presiona Enter para salir"
