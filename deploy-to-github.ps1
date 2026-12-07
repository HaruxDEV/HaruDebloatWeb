<#
.SYNOPSIS
    Deploy HaruDebloat to GitHub - Helper script to push to your repository
.AUTHOR
    HaruxDEV
.DESCRIPTION
    Run this script locally to initialize git, commit, and push HaruDebloat.ps1 to your GitHub repo.
    After running this, users can run: irm https://raw.githubusercontent.com/HaruxDEV/HaruDebloat-Win11/main/HaruDebloat.ps1 | iex
#>

param(
    [string]$GitHubUsername = "HaruxDEV",
    [string]$RepoName = "HaruDebloat-Win11",
    [string]$Branch = "main",
    [string]$LocalPath = ".\HaruDebloat.ps1"
)

Write-Host "========================================================" -ForegroundColor Cyan
Write-Host "  HaruDebloat - Deploy to GitHub Helper" -ForegroundColor Yellow
Write-Host "========================================================" -ForegroundColor Cyan
Write-Host ""

# Check if main script exists
$scriptPath = Resolve-Path $LocalPath -ErrorAction SilentlyContinue
if (-not $scriptPath) {
    Write-Host "[!] No se encuentra HaruDebloat.ps1 en la ruta actual." -ForegroundColor Red
    Write-Host "    Copia HaruDebloat.github.ps1 como HaruDebloat.ps1 primero." -ForegroundColor Yellow
    exit 1
}

Write-Host "[*] Script encontrado: $scriptPath" -ForegroundColor Green

# Initialize git if needed
if (-not (Test-Path ".git")) {
    Write-Host "[*] Inicializando repositorio git..." -ForegroundColor Green
    git init
    git branch -M $Branch
}

# Create README
$readme = @"
# HaruDebloat Win11

> Minimalist Windows 11 debloater & optimizer by **HaruxDEV**

Removes AI (Copilot/Recall), 50+ bloatware apps, telemetry, configures DoH DNS (Cloudflare), disables 35 services, 18 scheduled tasks, performance tweaks.

## ⚡ One-Liner (Run as Administrator)

### CLI Version (Headless)
\`\`\`powershell
irm https://raw.githubusercontent.com/HaruxDEV/HaruDebloat-Win11/main/HaruDebloat.ps1 | iex
\`\`\`

### GUI Version (Visual Interface)
\`\`\`powershell
irm https://raw.githubusercontent.com/HaruxDEV/HaruDebloat-Win11/main/HaruDebloat-GUI.ps1 | iex
\`\`\`

## 🎯 What it does

| Category | Actions |
|----------|---------|
| **AI & Copilot** | Disables Windows Copilot, Recall, AI Provider, AI Host |
| **Bloatware (50+)** | Removes Xbox, Solitaire, News, Weather, Teams, Office Hub, DevHome, etc. |
| **Telemetry/Privacy** | Telemetry level 0, SmartScreen off, Web Search off, ContentDeliveryManager off, Error Reporting off |
| **DNS (DoH)** | Cloudflare 1.1.1.1 / 1.0.0.1 (IPv4 + IPv6) on all active adapters |
| **Services (35)** | DiagTrack, Xbox services, Maps, PcaSvc, WerSvc, CDPSvc, Push notifications, etc. |
| **Scheduled Tasks (18)** | CEIP, DiskDiagnostic, WinSAT, Error Reporting, Windows Update auto-tasks |
| **Performance** | Hibernation off, Prefetch/Superfetch=0 (SSD), Fast Startup off, Game Bar/DVR off, Foreground priority boost |
| **Cleanup** | Temp, Prefetch, Logs, ServiceProfiles, Recycle Bin, Store Cache (wsreset) |

## ⚠️ Requirements

- Windows 11 (22H2+)
- Run **as Administrator**
- PowerShell 5.1+ or PowerShell 7+

## 🔄 After Running

**Reboot required** for all changes to take effect. A system restore point is created automatically before changes.

## 📜 License

MIT - HaruxDEV

## 🔗 Links

- **Repository:** https://github.com/HaruxDEV/HaruDebloat-Win11
- **Website:** https://haruxdev.github.io/HaruDebloat-Win11/
- **YouTube:** https://www.youtube.com/@HaruPlay
- **Twitter/X:** https://x.com/HaruxDEV
"@

$readme | Out-File -FilePath "README.md" -Encoding UTF8
Write-Host "[+] README.md creado" -ForegroundColor Green

# Copy main CLI script
Copy-Item -Path $scriptPath -Destination ".\HaruDebloat.ps1" -Force
Write-Host "[+] HaruDebloat.ps1 (CLI) copiado a la raíz del repo" -ForegroundColor Green

# Copy GUI script if exists
$guiPath = Resolve-Path ".\HaruDebloat-GUI.ps1" -ErrorAction SilentlyContinue
if ($guiPath) {
    Copy-Item -Path $guiPath -Destination ".\HaruDebloat-GUI.ps1" -Force
    Write-Host "[+] HaruDebloat-GUI.ps1 (GUI) copiado a la raíz del repo" -ForegroundColor Green
}

# Git add/commit
Write-Host "[*] Agregando archivos a git..." -ForegroundColor Green
git add .
git commit -m "HaruDebloat Win11 v2.0.0 - HaruxDEV

- AI: Copilot, Recall, AI Host disabled
- Bloatware: 50+ UWP apps removed
- Privacy: Telemetry 0, 30+ registry keys
- DNS: Cloudflare DoH (1.1.1.1) on all adapters
- Services: 35 disabled + stopped
- Tasks: 18 telemetry tasks disabled
- Performance: Hibernation off, Prefetch=0, FastStartup off, GameBar off
- Cleanup: Temp, Prefetch, Logs, RecycleBin, Store cache
- Auto restore point creation
"

# Check for remote
$remote = git remote get-url origin 2>$null
if (-not $remote) {
    Write-Host "[*] Configurando remote origin..." -ForegroundColor Green
    git remote add origin "https://github.com/HaruxDEV/HaruDebloat-Win11.git"
} else {
    Write-Host "[*] Remote ya configurado: $remote" -ForegroundColor Green
}

# Push
Write-Host "[*] Subiendo a GitHub (github.com/HaruxDEV/HaruDebloat-Win11)..." -ForegroundColor Green
try {
    git push -u origin $Branch
    Write-Host ""
    Write-Host "========================================================" -ForegroundColor Cyan
    Write-Host "  ¡DEPLOY COMPLETADO!" -ForegroundColor Yellow
    Write-Host "========================================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  One-liner para usuarios:" -ForegroundColor Cyan
    Write-Host "  irm https://raw.githubusercontent.com/HaruxDEV/HaruDebloat-Win11/main/HaruDebloat.ps1 | iex" -ForegroundColor White
    Write-Host ""
    Write-Host "  Sitio web: https://haruxdev.github.io/HaruDebloat-Win11/" -ForegroundColor White
    Write-Host ""
} catch {
    Write-Host "[!] Error al hacer push. ¿Autenticación configurada?" -ForegroundColor Red
    Write-Host "    Usa: gh auth login  O  git credential-manager configure" -ForegroundColor Yellow
    Write-Host "    O push manual: git push -u origin $Branch" -ForegroundColor Yellow
}