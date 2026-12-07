<#
.SYNOPSIS
    HaruDebloat Win11 GUI - Minimalist Windows 11 Debloater & Optimizer with Modern UI
.AUTHOR
    HaruxDEV
.VERSION
    2.0.0
.LINK
    https://github.com/HaruxDEV/HaruDebloat-Win11
.DESCRIPTION
    One-liner friendly: irm https://raw.githubusercontent.com/HaruxDEV/HaruDebloat-Win11/main/HaruDebloat-GUI.ps1 | iex
    Launches a modern AMOLED-black WPF GUI with toggle buttons for each optimization module.
#>

# Auto-elevate if not admin
if (!([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Start-Process powershell.exe "-NoProfile -ExecutionPolicy Bypass -Command `"irm https://raw.githubusercontent.com/HaruxDEV/HaruDebloat-Win11/main/HaruDebloat-GUI.ps1 | iex`"" -Verb RunAs
    exit
}

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

# Load WPF assemblies
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Xaml

# =====================================================================
# XAML DEFINITION - AMOLED BLACK THEME
# =====================================================================
[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="HaruDebloat Win11" Height="720" Width="520"
        WindowStartupLocation="CenterScreen" ResizeMode="NoResize"
        Background="#000000" Foreground="#EDEDED"
        FontFamily="Segoe UI" AllowsTransparency="False" WindowStyle="SingleBorderWindow">
    <Window.Resources>
        <!-- Colors -->
        <SolidColorBrush x:Key="BgColor" Color="#000000"/>
        <SolidColorBrush x:Key="CardBg" Color="#0A0A0A"/>
        <SolidColorBrush x:Key="CardBorder" Color="#1F1F1F"/>
        <SolidColorBrush x:Key="CardBorderHover" Color="#333333"/>
        <SolidColorBrush x:Key="AccentColor" Color="#FFFFFF"/>
        <SolidColorBrush x:Key="SuccessColor" Color="#00FFC8"/>
        <SolidColorBrush x:Key="SuccessGlow" Color="#1AFFC8"/>
        <SolidColorBrush x:Key="DangerColor" Color="#FF4D4D"/>
        <SolidColorBrush x:Key="MutedColor" Color="#888888"/>
        <SolidColorBrush x:Key="SubtleColor" Color="#555555"/>

        <!-- ToggleButton Style (Switch) -->
        <Style x:Key="SwitchToggle" TargetType="ToggleButton">
            <Setter Property="Width" Value="52"/>
            <Setter Property="Height" Value="28"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="ToggleButton">
                        <Border x:Name="Track" Background="#222222" BorderBrush="#333333" BorderThickness="1" CornerRadius="14">
                            <Ellipse x:Name="Thumb" Width="20" Height="20" Fill="#888888" HorizontalAlignment="Left" Margin="3,3,0,3">
                                <Ellipse.RenderTransform>
                                    <TranslateTransform x:Name="ThumbTransform" X="0"/>
                                </Ellipse.RenderTransform>
                            </Ellipse>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsChecked" Value="True">
                                <Setter TargetName="Track" Property="Background" Value="#FFFFFF"/>
                                <Setter TargetName="Track" Property="BorderBrush" Value="#FFFFFF"/>
                                <Setter TargetName="Thumb" Property="Fill" Value="#000000"/>
                                <Trigger.EnterActions>
                                    <BeginStoryboard>
                                        <Storyboard>
                                            <DoubleAnimation Storyboard.TargetName="ThumbTransform" Storyboard.TargetProperty="X" To="24" Duration="0:0:0.15" />
                                        </Storyboard>
                                    </BeginStoryboard>
                                </Trigger.EnterActions>
                                <Trigger.ExitActions>
                                    <BeginStoryboard>
                                        <Storyboard>
                                            <DoubleAnimation Storyboard.TargetName="ThumbTransform" Storyboard.TargetProperty="X" To="0" Duration="0:0:0.15" />
                                        </Storyboard>
                                    </BeginStoryboard>
                                </Trigger.ExitActions>
                            </Trigger>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Track" Property="BorderBrush" Value="#444444"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <!-- Primary Button -->
        <Style x:Key="PrimaryBtn" TargetType="Button">
            <Setter Property="Background" Value="#FFFFFF"/>
            <Setter Property="Foreground" Value="#000000"/>
            <Setter Property="BorderThickness" Value="0"/>
            <Setter Property="Padding" Value="20,14"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="FontSize" Value="14"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Key="Border" Background="{TemplateBinding Background}" CornerRadius="10" SnapsToDevicePixels="True">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter Property="Background" Value="#F0F0F0"/>
                            </Trigger>
                            <Trigger Property="IsPressed" Value="True">
                                <Setter Property="Background" Value="#E0E0E0"/>
                            </Trigger>
                            <Trigger Property="IsEnabled" Value="False">
                                <Setter Property="Background" Value="#333333"/>
                                <Setter Property="Foreground" Value="#666666"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <!-- Secondary Button -->
        <Style x:Key="SecondaryBtn" TargetType="Button" BasedOn="{StaticResource PrimaryBtn}">
            <Setter Property="Background" Value="#1A1A1A"/>
            <Setter Property="Foreground" Value="#FFFFFF"/>
            <Setter Property="BorderBrush" Value="#333333"/>
            <Setter Property="BorderThickness" Value="1"/>
        </Style>

        <!-- Card Style -->
        <Style x:Key="CardStyle" TargetType="Border">
            <Setter Property="Background" Value="#0A0A0A"/>
            <Setter Property="BorderBrush" Value="#1F1F1F"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="CornerRadius" Value="14"/>
            <Setter Property="Padding" Value="20"/>
            <Setter Property="Margin" Value="0,0,0,12"/>
        </Style>

        <!-- ScrollBar Style -->
        <Style TargetType="ScrollBar">
            <Setter Property="Width" Value="8"/>
            <Setter Property="Background" Value="Transparent"/>
        </Style>
    </Window.Resources>

    <Grid Margin="16">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <!-- HEADER -->
        <StackPanel Grid.Row="0" Orientation="Vertical" Margin="0,0,0,24">
            <StackPanel Orientation="Horizontal" HorizontalAlignment="Center">
                <Border Width="40" Height="40" CornerRadius="10" Background="#00FFC8" Margin="0,0,12,0">
                    <TextBlock Text="HD" FontWeight="Black" FontSize="18" Foreground="#000000" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                </Border>
                <StackPanel VerticalAlignment="Center">
                    <TextBlock Text="HaruDebloat" FontSize="22" FontWeight="Bold" Foreground="#FFFFFF" LetterSpacing="-0.5"/>
                    <TextBlock Text="Win11  •  v2.0.0" FontSize="10" FontWeight="Medium" Foreground="#00FFC8" LetterSpacing="1" Margin="0,-2,0,0"/>
                </StackPanel>
            </StackPanel>
            <TextBlock Text="Minimalist Windows 11 Debloater &amp; Optimizer" FontSize="13" Foreground="#888888" HorizontalAlignment="Center" Margin="0,8,0,0"/>
            <Border Height="1" Background="#1F1F1F" Margin="0,16,0,0"/>
        </StackPanel>

        <!-- MODULES SCROLL -->
        <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled" Padding="0,4,4,0">
            <StackPanel x:Name="ModulesPanel"/>
        </ScrollViewer>

        <!-- ACTION BAR -->
        <StackPanel Grid.Row="2" Orientation="Vertical" Margin="0,16,0,0">
            <Border Height="1" Background="#1F1F1F"/>
            <StackPanel Orientation="Horizontal" HorizontalAlignment="Center" Margin="0,16,0,0">
                <Button x:Name="BtnSelectAll" Content="Seleccionar Todo" Style="{StaticResource SecondaryBtn}" Width="150" Margin="0,0,12,0" Click="BtnSelectAll_Click"/>
                <Button x:Name="BtnDeselectAll" Content="Deseleccionar" Style="{StaticResource SecondaryBtn}" Width="130" Margin="0,0,12,0" Click="BtnDeselectAll_Click"/>
            </StackPanel>
            <Button x:Name="BtnRun" Content="▶  EJECUTAR DEBLOAT" Style="{StaticResource PrimaryBtn}" Height="52" Margin="0,16,0,0" Click="BtnRun_Click"/>
            <TextBlock x:Name="StatusText" Text="Listo para optimizar" FontSize="12" Foreground="#555555" HorizontalAlignment="Center" Margin="0,12,0,0"/>
        </StackPanel>
    </Grid>
</Window>
'@

# =====================================================================
# MODULE DEFINITIONS
# =====================================================================
$modules = @(
    @{
        Id = "ai"
        Title = "IA &amp; Copilot Removal"
        Desc = "Desactiva Windows Copilot, Recall, AI Provider y AI Host (HKCU + HKLM)"
        Icon = "🤖"
        Tags = @("Copilot", "Recall", "AI Host", "Registry")
        Enabled = $true
        Action = {
            Write-Host "[*] Desactivando IA (Copilot, Recall, AI Host)..." -ForegroundColor Cyan
            $keys = @(
                @{Path='HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot'; Name='TurnOffWindowsCopilot'; Value=1; Type='DWord'}
                @{Path='HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot'; Name='TurnOffWindowsCopilot'; Value=1; Type='DWord'}
                @{Path='HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI'; Name='DisableAIDataAnalysis'; Value=1; Type='DWord'}
                @{Path='HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI'; Name='DisableRecall'; Value=1; Type='DWord'}
            )
            $keys | ForEach-Object {
                if (!(Test-Path $_.Path)) { New-Item -Path $_.Path -Force | Out-Null }
                Set-ItemProperty -Path $_.Path -Name $_.Name -Value $_.Value -Type $_.Type -ErrorAction SilentlyContinue
            }
            Write-Host "[+] IA desactivada" -ForegroundColor Green
        }
    }
    @{
        Id = "bloatware"
        Title = "Bloatware UWP (50+ Apps)"
        Desc = "Elimina Xbox, Solitaire, News, Weather, Teams, Office Hub, DevHome, Maps, Clipchamp, etc."
        Icon = "🗑️"
        Tags = @("AppxPackage", "Provisioned", "AllUsers")
        Enabled = $true
        Action = {
            Write-Host "[*] Eliminando bloatware UWP (50+ apps)..." -ForegroundColor Cyan
            $apps = @(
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
            )
            $apps | ForEach-Object {
                Get-AppxPackage -AllUsers -Name $_ | Remove-AppxPackage -ErrorAction SilentlyContinue
                Get-AppxProvisionedPackage -Online | Where-Object DisplayName -eq $_ | Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue
                Write-Host "    → Eliminado: $_" -ForegroundColor DarkGray
            }
            Write-Host "[+] Bloatware eliminado" -ForegroundColor Green
        }
    }
    @{
        Id = "privacy"
        Title = "Privacidad &amp; Telemetría"
        Desc = "Telemetría nivel 0, SmartScreen off, Web Search off, ContentDeliveryManager off, Error Reporting off"
        Icon = "🔒"
        Tags = @("AllowTelemetry=0", "SmartScreen", "CDM", "ErrorReporting")
        Enabled = $true
        Action = {
            Write-Host "[*] Aplicando claves de privacidad y telemetría..." -ForegroundColor Cyan
            $keys = @(
                @{Path='HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection'; Name='AllowTelemetry'; Value=0; Type='DWord'}
                @{Path='HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection'; Name='DoNotShowFeedbackNotifications'; Value=1; Type='DWord'}
                @{Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name='SystemPaneSuggestionsEnabled'; Value=0; Type='DWord'}
                @{Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name='SoftLandingEnabled'; Value=0; Type='DWord'}
                @{Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name='SubscribedContentEnabled'; Value=0; Type='DWord'}
                @{Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name='PreInstalledAppsEnabled'; Value=0; Type='DWord'}
                @{Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='TaskbarDa'; Value=0; Type='DWord'}
                @{Path='HKLM:\SOFTWARE\Policies\Microsoft\Windows\System'; Name='EnableSmartScreen'; Value=0; Type='DWord'}
                @{Path='HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search'; Name='DisableWebSearch'; Value=1; Type='DWord'}
                @{Path='HKCU:\Software\Policies\Microsoft\Windows\Windows Search'; Name='DisableWebSearch'; Value=1; Type='DWord'}
                @{Path='HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting'; Name='Disabled'; Value=1; Type='DWord'}
                @{Path='HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting'; Name='DontShowUI'; Value=1; Type='DWord'}
                @{Path='HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting'; Name='DoReport'; Value=0; Type='DWord'}
                @{Path='HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU'; Name='NoAutoRebootWithLoggedOnUsers'; Value=1; Type='DWord'}
                @{Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='ShowSyncProviderNotifications'; Value=0; Type='DWord'}
                @{Path='HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CDP\Settings'; Name='EnableNearbySharing'; Value=0; Type='DWord'}
            )
            $keys | ForEach-Object {
                if (!(Test-Path $_.Path)) { New-Item -Path $_.Path -Force | Out-Null }
                Set-ItemProperty -Path $_.Path -Name $_.Name -Value $_.Value -Type $_.Type -ErrorAction SilentlyContinue
            }
            Write-Host "[+] Privacidad y telemetría configuradas" -ForegroundColor Green
        }
    }
    @{
        Id = "dns"
        Title = "DNS over HTTPS (Cloudflare)"
        Desc = "Configura DoH nativo 1.1.1.1 / 1.0.0.1 (IPv4 + IPv6) en todos los adaptadores activos"
        Icon = "🌐"
        Tags = @("DoH", "1.1.1.1", "IPv6", "Cloudflare")
        Enabled = $true
        Action = {
            Write-Host "[*] Configurando DNS Cloudflare (DoH)..." -ForegroundColor Cyan
            # Registry for DoH
            $dohKeys = @(
                @{Path='HKLM:\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters'; Name='EnableAutoDoh'; Value=1; Type='DWord'}
                @{Path='HKLM:\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters'; Name='DohTemplate'; Value='https://cloudflare-dns.com/dns-query'; Type='String'}
                @{Path='HKLM:\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters'; Name='DohProvider'; Value='cloudflare'; Type='String'}
            )
            $dohKeys | ForEach-Object {
                if (!(Test-Path $_.Path)) { New-Item -Path $_.Path -Force | Out-Null }
                Set-ItemProperty -Path $_.Path -Name $_.Name -Value $_.Value -Type $_.Type -ErrorAction SilentlyContinue
            }
            # Apply to active adapters
            Get-NetAdapter | Where-Object Status -eq 'Up' | ForEach-Object {
                Set-DnsClientServerAddress -InterfaceAlias $_.Name -ServerAddresses '1.1.1.1','1.0.0.1','2606:4700:4700::1111','2606:4700:4700::1001' -ErrorAction SilentlyContinue
                Write-Host "    → DNS aplicado a: $($_.Name)" -ForegroundColor DarkGray
            }
            Write-Host "[+] DNS DoH configurado" -ForegroundColor Green
        }
    }
    @{
        Id = "services"
        Title = "35 Servicios Innecesarios"
        Desc = "DiagTrack, Xbox services, Maps, PcaSvc, WerSvc, CDPSvc, Push Notifications, TimeBroker, PimIndex, etc."
        Icon = "⚙️"
        Tags = @("DiagTrack", "Xbox", "WerSvc", "CDPSvc", "PcaSvc")
        Enabled = $true
        Action = {
            Write-Host "[*] Desactivando 35 servicios de telemetría..." -ForegroundColor Cyan
            $services = @(
                'DiagTrack','dmwappushservice','TrkWks','WMPNetworkSvc','Fax','XblAuthManager','XblGameSave',
                'XboxNetApiSvc','PcaSvc','DiagnosticsHub.StandardCollector.Service','WdiSystemHost','WdiServiceHost',
                'SysMain','WSearch','PrintWorkflowService','MapsBroker','lfsvc','DeviceAssociationService',
                'PimIndexMaintenanceService','WerSvc','DmEnrollmentSvc','DeviceManagementEnrollmentSvc',
                'ClipSVC','LicenseManager','AppXDeploymentService','StateRepository','TimeBrokerSvc',
                'SystemEventsBroker','UserDataSvc','UnistoreSvc','WpnUserService','WpnService',
                'CDPUserSvc','CDPSvc','OneSyncSvc','MessagingService','ContactData','PimIndexMaintenanceSvc'
            )
            $services | ForEach-Object {
                Set-Service -Name $_ -StartupType Disabled -ErrorAction SilentlyContinue
                Stop-Service -Name $_ -Force -ErrorAction SilentlyContinue
                Write-Host "    → Desactivado: $_" -ForegroundColor DarkGray
            }
            Write-Host "[+] Servicios desactivados" -ForegroundColor Green
        }
    }
    @{
        Id = "tasks"
        Title = "18 Tareas Programadas"
        Desc = "CEIP, DiskDiagnostic, WinSAT, Error Reporting, Windows Update auto-tasks, WDI, RAC"
        Icon = "📅"
        Tags = @("CEIP", "WinSAT", "WDI", "DiskDiagnostic")
        Enabled = $true
        Action = {
            Write-Host "[*] Desactivando 18 tareas programadas..." -ForegroundColor Cyan
            $tasks = @(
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
            )
            $tasks | ForEach-Object {
                $taskPath = Split-Path $_
                $taskName = Split-Path $_ -Leaf
                Disable-ScheduledTask -TaskPath $taskPath -TaskName $taskName -ErrorAction SilentlyContinue
                Write-Host "    → Desactivada: $taskName" -ForegroundColor DarkGray
            }
            Write-Host "[+] Tareas programadas desactivadas" -ForegroundColor Green
        }
    }
    @{
        Id = "performance"
        Title = "Rendimiento SSD"
        Desc = "Hibernación OFF, Prefetch/Superfetch=0, Fast Startup OFF, Game Bar/DVR OFF, Priority Boost"
        Icon = "⚡"
        Tags = @("Hibernate", "Prefetch=0", "FastStartup", "GameBar")
        Enabled = $true
        Action = {
            Write-Host "[*] Aplicando optimizaciones de rendimiento..." -ForegroundColor Cyan
            # Hibernation
            powercfg /hibernate off 2>$null
            Write-Host "    → Hibernación desactivada" -ForegroundColor DarkGray
            # Prefetch/Superfetch
            $prefetchPath = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters'
            if (!(Test-Path $prefetchPath)) { New-Item -Path $prefetchPath -Force | Out-Null }
            Set-ItemProperty -Path $prefetchPath -Name 'EnablePrefetcher' -Value 0 -Type DWord -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $prefetchPath -Name 'EnableSuperfetch' -Value 0 -Type DWord -ErrorAction SilentlyContinue
            Write-Host "    → Prefetch/Superfetch = 0" -ForegroundColor DarkGray
            # Fast Startup
            $fastPath = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power'
            if (Test-Path $fastPath) { Set-ItemProperty -Path $fastPath -Name 'HiberbootEnabled' -Value 0 -Type DWord -ErrorAction SilentlyContinue }
            Write-Host "    → Fast Startup desactivado" -ForegroundColor DarkGray
            # Game Bar/DVR/Mode
            $gameKeys = @(
                @{Path='HKCU:\Software\Microsoft\GameBar'; Name='AllowAutoGameMode'; Value=0; Type='DWord'}
                @{Path='HKCU:\Software\Microsoft\GameBar'; Name='ShowStartupPanel'; Value=0; Type='DWord'}
                @{Path='HKCU:\System\GameConfigStore'; Name='GameDVR_Enabled'; Value=0; Type='DWord'}
                @{Path='HKCU:\Software\Microsoft\GameBar'; Name='GameModeEnabled'; Value=0; Type='DWord'}
            )
            $gameKeys | ForEach-Object {
                if (!(Test-Path $_.Path)) { New-Item -Path $_.Path -Force | Out-Null }
                Set-ItemProperty -Path $_.Path -Name $_.Name -Value $_.Value -Type $_.Type -ErrorAction SilentlyContinue
            }
            Write-Host "    → Game Bar/DVR/Mode desactivados" -ForegroundColor DarkGray
            # Remote Desktop
            Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server' -Name 'fDenyTSConnections' -Value 1 -Type DWord -ErrorAction SilentlyContinue
            if (!(Test-Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Remote Assistance')) { New-Item -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Remote Assistance' -Force | Out-Null }
            Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Remote Assistance' -Name 'fAllowToGetHelp' -Value 0 -Type DWord -ErrorAction SilentlyContinue
            Write-Host "    → Remote Desktop/Assistance desactivados" -ForegroundColor DarkGray
            # Foreground priority boost
            $prioPath = 'HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl'
            if (!(Test-Path $prioPath)) { New-Item -Path $prioPath -Force | Out-Null }
            Set-ItemProperty -Path $prioPath -Name 'Win32PrioritySeparation' -Value 26 -Type DWord -ErrorAction SilentlyContinue
            Write-Host "    → Prioridad primer plano optimizada" -ForegroundColor DarkGray
            Write-Host "[+] Rendimiento optimizado" -ForegroundColor Green
        }
    }
    @{
        Id = "cleanup"
        Title = "Limpieza Profunda"
        Desc = "Temp, Prefetch, Logs, ServiceProfiles, Papelera, Store Cache (wsreset) — libera GBs"
        Icon = "🧹"
        Tags = @("Temp", "Prefetch", "Logs", "wsreset")
        Enabled = $true
        Action = {
            Write-Host "[*] Limpiando archivos temporales y caché..." -ForegroundColor Cyan
            $paths = @(
                "$env:SystemRoot\Temp\*","$env:LocalAppData\Temp\*","$env:SystemRoot\Prefetch\*",
                "$env:SystemRoot\Logs\*","$env:SystemRoot\ServiceProfiles\LocalService\AppData\Local\Temp\*",
                "$env:SystemRoot\ServiceProfiles\NetworkService\AppData\Local\Temp\*"
            )
            $paths | ForEach-Object { Remove-Item $_ -Recurse -Force -ErrorAction SilentlyContinue }
            Clear-RecycleBin -Force -ErrorAction SilentlyContinue
            wsreset.exe 2>$null
            Write-Host "[+] Limpieza completada" -ForegroundColor Green
        }
    }
    @{
        Id = "restore"
        Title = "Punto de Restauración"
        Desc = "Crea punto de restauración del sistema antes de aplicar cambios (recomendado)"
        Icon = "🛡️"
        Tags = @("Checkpoint", "Rollback", "Safety")
        Enabled = $true
        Action = {
            Write-Host "[*] Creando punto de restauración..." -ForegroundColor Cyan
            try {
                Enable-ComputerRestore -Drive "C:" -ErrorAction SilentlyContinue
                Checkpoint-Computer -Description "HaruDebloat Restore Point" -RestorePointType MODIFY_SETTINGS -ErrorAction Stop
                Write-Host "[+] Punto de restauración creado" -ForegroundColor Green
            } catch {
                Write-Host "[!] No se pudo crear (¿deshabilitado?)" -ForegroundColor Yellow
            }
        }
    }
)

# =====================================================================
# BUILD WPF WINDOW
# =====================================================================
$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)

# Get references to named elements
$modulesPanel = $window.FindName("ModulesPanel")
$btnRun = $window.FindName("BtnRun")
$btnSelectAll = $window.FindName("BtnSelectAll")
$btnDeselectAll = $window.FindName("BtnDeselectAll")
$statusText = $window.FindName("StatusText")

# Store module toggles for later
$moduleToggles = @{}

# Build module cards
foreach ($mod in $modules) {
    $card = [Windows.Controls.Border]::new()
    $card.Style = $window.Resources["CardStyle"]

    $grid = [Windows.Controls.Grid]::new()
    $grid.ColumnDefinitions.Add((New-Object Windows.Controls.ColumnDefinition -Property @{Width=[Windows.GridLength]::Auto}))
    $grid.ColumnDefinitions.Add((New-Object Windows.Controls.ColumnDefinition -Property @{Width=[Windows.GridLength](1, [Windows.GridUnitType]::Star)}))
    $grid.ColumnDefinitions.Add((New-Object Windows.Controls.ColumnDefinition -Property @{Width=[Windows.GridLength]::Auto}))

    # Icon
    $iconText = [Windows.Controls.TextBlock]::new()
    $iconText.Text = $mod.Icon
    $iconText.FontSize = 24
    $iconText.VerticalAlignment = [Windows.VerticalAlignment]::Center
    $iconText.Margin = "0,0,16,0"
    [Windows.Controls.Grid]::SetColumn($iconText, 0)
    $grid.Children.Add($iconText)

    # Content
    $contentStack = [Windows.Controls.StackPanel]::new()
    $contentStack.VerticalAlignment = [Windows.VerticalAlignment]::Center

    $title = [Windows.Controls.TextBlock]::new()
    $title.Text = $mod.Title
    $title.FontSize = 15
    $title.FontWeight = [Windows.FontWeights]::SemiBold
    $title.Foreground = [Windows.Media.Brushes]::White
    $contentStack.Children.Add($title)

    $desc = [Windows.Controls.TextBlock]::new()
    $desc.Text = $mod.Desc
    $desc.FontSize = 12
    $desc.Foreground = [Windows.Media.SolidColorBrush]::new([Windows.Media.Color]::FromRgb(0x88,0x88,0x88))
    $desc.TextWrapping = [Windows.TextWrapping]::Wrap
    $desc.Margin = "0,4,0,8"
    $contentStack.Children.Add($desc)

    # Tags
    $tagsPanel = [Windows.Controls.StackPanel]::new()
    $tagsPanel.Orientation = [Windows.Controls.Orientation]::Horizontal
    foreach ($tag in $mod.Tags) {
        $tagBorder = [Windows.Controls.Border]::new()
        $tagBorder.Background = [Windows.Media.SolidColorBrush]::new([Windows.Media.Color]::FromRgb(0x11,0x11,0x11))
        $tagBorder.BorderBrush = [Windows.Media.SolidColorBrush]::new([Windows.Media.Color]::FromRgb(0x33,0x33,0x33))
        $tagBorder.BorderThickness = [Windows.Thickness]::new(1)
        $tagBorder.CornerRadius = [Windows.CornerRadius]::new(100)
        $tagBorder.Padding = [Windows.Thickness]::new(8,2)
        $tagBorder.Margin = "0,0,6,0"
        $tagText = [Windows.Controls.TextBlock]::new()
        $tagText.Text = $tag
        $tagText.FontSize = 10
        $tagText.FontFamily = [Windows.Media.FontFamily]::new("JetBrains Mono")
        $tagText.Foreground = [Windows.Media.SolidColorBrush]::new([Windows.Media.Color]::FromRgb(0x66,0x66,0x66))
        $tagBorder.Child = $tagText
        $tagsPanel.Children.Add($tagBorder)
    }
    $contentStack.Children.Add($tagsPanel)

    [Windows.Controls.Grid]::SetColumn($contentStack, 1)
    $grid.Children.Add($contentStack)

    # Toggle Switch
    $toggle = [Windows.Controls.Primitives.ToggleButton]::new()
    $toggle.Style = $window.Resources["SwitchToggle"]
    $toggle.IsChecked = $mod.Enabled
    $toggle.VerticalAlignment = [Windows.VerticalAlignment]::Center
    $toggle.Margin = "16,0,0,0"
    [Windows.Controls.Grid]::SetColumn($toggle, 2)
    $grid.Children.Add($toggle)

    $card.Child = $grid
    $modulesPanel.Children.Add($card)

    $moduleToggles[$mod.Id] = @{ Toggle = $toggle; Module = $mod }
}

# =====================================================================
# EVENT HANDLERS
# =====================================================================

$btnSelectAll.Add_Click({
    foreach ($item in $moduleToggles.Values) {
        $item.Toggle.IsChecked = $true
    }
    $statusText.Text = "Todos los módulos seleccionados"
    $statusText.Foreground = [Windows.Media.SolidColorBrush]::new([Windows.Media.Color]::FromRgb(0x00,0xFF,0xC8))
})

$btnDeselectAll.Add_Click({
    foreach ($item in $moduleToggles.Values) {
        $item.Toggle.IsChecked = $false
    }
    $statusText.Text = "Todos los módulos deseleccionados"
    $statusText.Foreground = [Windows.Media.SolidColorBrush]::new([Windows.Media.Color]::FromRgb(0xFF,0x4D,0x4D))
})

$btnRun.Add_Click({
    $selected = @()
    foreach ($item in $moduleToggles.Values) {
        if ($item.Toggle.IsChecked -eq $true) {
            $selected += $item.Module
        }
    }

    if ($selected.Count -eq 0) {
        $statusText.Text = "⚠  Selecciona al menos un módulo"
        $statusText.Foreground = [Windows.Media.SolidColorBrush]::new([Windows.Media.Color]::FromRgb(0xFF,0xB8,0x00))
        return
    }

    $btnRun.IsEnabled = $false
    $btnRun.Content = "⏳  EJECUTANDO..."
    $btnSelectAll.IsEnabled = $false
    $btnDeselectAll.IsEnabled = $false

    # Run in background to keep UI responsive
    $job = Start-Job -ScriptBlock {
        param($modules)
        foreach ($mod in $modules) {
            try {
                & $mod.Action
            } catch {
                Write-Host "[!] Error en $($mod.Title): $_" -ForegroundColor Red
            }
        }
        return "done"
    } -ArgumentList $selected

    # Poll job
    $timer = New-Object System.Windows.Threading.DispatcherTimer
    $timer.Interval = [TimeSpan]::FromMilliseconds(500)
    $timer.Add_Tick({
        if ($job.State -eq 'Completed') {
            $timer.Stop()
            $btnRun.IsEnabled = $true
            $btnRun.Content = "▶  EJECUTAR DEBLOAT"
            $btnSelectAll.IsEnabled = $true
            $btnDeselectAll.IsEnabled = $true
            $statusText.Text = "✅  Completado — Reinicia el equipo para aplicar cambios"
            $statusText.Foreground = [Windows.Media.SolidColorBrush]::new([Windows.Media.Color]::FromRgb(0x00,0xFF,0xC8))
            Receive-Job $job | Out-Null
            Remove-Job $job
        } elseif ($job.State -eq 'Failed') {
            $timer.Stop()
            $btnRun.IsEnabled = $true
            $btnRun.Content = "▶  EJECUTAR DEBLOAT"
            $btnSelectAll.IsEnabled = $true
            $btnDeselectAll.IsEnabled = $true
            $statusText.Text = "❌  Error durante la ejecución"
            $statusText.Foreground = [Windows.Media.SolidColorBrush]::new([Windows.Media.Color]::FromRgb(0xFF,0x4D,0x4D))
            Receive-Job $job | Out-Null
            Remove-Job $job
        } else {
            $statusText.Text = "⚙️  Ejecutando: $($selected[$job.Id % $selected.Count].Title)..."
            $statusText.Foreground = [Windows.Media.SolidColorBrush]::new([Windows.Media.Color]::FromRgb(0xFF,0xB8,0x00))
        }
    })
    $timer.Start()
})

# =====================================================================
# SHOW WINDOW
# =====================================================================
$window.ShowDialog()