# =====================================================
# WASL LOGISTICS - VERCEL DEPLOYMENT SCRIPT
# =====================================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  WASL LOGISTICS - VERCEL DEPLOYMENT   " -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Set working directory
$PROJECT_DIR = "C:\Users\Mostafa Bayoumy\ceva-replica"
Set-Location $PROJECT_DIR

Write-Host "Project Directory: $PROJECT_DIR" -ForegroundColor Green
Write-Host ""

# Step 1: Check Node.js
Write-Host "Checking Node.js..." -ForegroundColor Yellow
$nodeCheck = Get-Command node -ErrorAction SilentlyContinue
if ($nodeCheck) {
    $nodeVersion = node --version
    Write-Host "Node.js: $nodeVersion" -ForegroundColor Green
} else {
    Write-Host "Node.js not found! Install from nodejs.org" -ForegroundColor Red
    pause
    exit
}
Write-Host ""

# Step 2: Enable scripts
Write-Host "Enabling script execution..." -ForegroundColor Yellow
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force

# Step 3: Install Vercel CLI
Write-Host "Installing Vercel CLI..." -ForegroundColor Yellow
npm install -g vercel
Write-Host "Vercel CLI installed!" -ForegroundColor Green
Write-Host ""

# Step 4: Login
Write-Host "Logging in to Vercel..." -ForegroundColor Yellow
Write-Host "Browser will open for login..." -ForegroundColor Cyan
vercel login
Write-Host "Logged in!" -ForegroundColor Green
Write-Host ""

# Step 5: Create vercel.json
$vercelConfig = @'
{
  "version": 2,
  "builds": [
    {
      "src": "*.html",
      "use": "@vercel/static"
    }
  ]
}
'@
$vercelConfig | Out-File -FilePath "vercel.json" -Encoding UTF8
Write-Host "Created vercel.json" -ForegroundColor Green
Write-Host ""

# Step 6: Deploy
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  DEPLOYING TO VERCEL                  " -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

vercel --prod

Write-Host ""
Write-Host "Deployment complete! Check Vercel dashboard." -ForegroundColor Green
Write-Host "URL: https://vercel.com/dashboard" -ForegroundColor Cyan
Write-Host ""
pause
