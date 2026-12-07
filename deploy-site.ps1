<#
.SYNOPSIS
    Deploy HaruDebloat website to GitHub Pages
.AUTHOR
    HaruxDEV
.DESCRIPTION
    Initializes git, creates gh-pages branch, and pushes the website.
    Run after pushing the main script to your repo.
#>

param(
    [string]$GitHubUsername = "HaruxDEV",
    [string]$RepoName = "HaruDebloat-Win11",
    [string]$SitePath = ".\index.html"
)

Write-Host "========================================================" -ForegroundColor Cyan
Write-Host "  HaruDebloat - Deploy Website to GitHub Pages" -ForegroundColor Yellow
Write-Host "========================================================" -ForegroundColor Cyan
Write-Host ""

$siteFile = Resolve-Path $SitePath -ErrorAction SilentlyContinue
if (-not $siteFile) {
    Write-Host "[!] No se encuentra index.html" -ForegroundColor Red
    exit 1
}

Write-Host "[*] Sitio encontrado: $siteFile" -ForegroundColor Green

# Check if we're in a git repo
if (-not (Test-Path ".git")) {
    Write-Host "[!] No hay repositorio git aquí. Ejecuta deploy-to-github.ps1 primero." -ForegroundColor Red
    exit 1
}

# Create gh-pages branch
Write-Host "[*] Creando rama gh-pages..." -ForegroundColor Green
git checkout --orphan gh-pages 2>$null
if ($LASTEXITCODE -ne 0) {
    git branch -D gh-pages 2>$null
    git checkout --orphan gh-pages
}

# Remove all files from working tree
git rm -rf . 2>$null

# Copy only the website files
Copy-Item -Path $siteFile -Destination ".\index.html" -Force

# Create minimal .nojekyll
"" | Out-File -FilePath ".\.nojekyll" -Encoding UTF8

# Create CNAME if needed (optional)
# "harudebloat.dev" | Out-File -FilePath ".\CNAME" -Encoding UTF8

# Commit and push
Write-Host "[*] Commit y push a gh-pages..." -ForegroundColor Green
git add .
git commit -m "Deploy website to GitHub Pages

- index.html: HaruDebloat landing page
- AMOLED dark theme
- One-liner copy button
- Feature cards with stats
- Code showcase
- Requirements & warnings" -q

git push origin gh-pages -f

# Go back to main
git checkout main 2>$null || git checkout master 2>$null

Write-Host ""
Write-Host "========================================================" -ForegroundColor Cyan
Write-Host "  ¡SITIO DESPLEGADO!" -ForegroundColor Yellow
Write-Host "========================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "  URL del sitio:" -ForegroundColor Cyan
Write-Host "  https://$GitHubUsername.github.io/$RepoName/" -ForegroundColor White
Write-Host ""
Write-Host "  (Puede tardar 1-2 min en activarse GitHub Pages)" -ForegroundColor DarkGray
Write-Host ""
Write-Host "  Configuración en GitHub:" -ForegroundColor Cyan
Write-Host "  Settings > Pages > Source: Deploy from branch > gh-pages > /(root)" -ForegroundColor DarkGray