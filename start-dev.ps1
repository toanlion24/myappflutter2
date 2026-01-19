# PowerShell Script để khởi động Backend và Flutter cùng lúc
# Usage: .\start-dev.ps1

Write-Host "🚀 Starting Backend and Flutter App..." -ForegroundColor Green
Write-Host ""

# Kiểm tra Node.js
try {
    $nodeVersion = node --version
    Write-Host "✅ Node.js: $nodeVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ Node.js not found. Please install Node.js first." -ForegroundColor Red
    exit 1
}

# Kiểm tra Flutter
try {
    $flutterVersion = flutter --version | Select-Object -First 1
    Write-Host "✅ Flutter: $flutterVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ Flutter not found. Please install Flutter first." -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "📦 Installing Flutter dependencies..." -ForegroundColor Yellow
flutter pub get

Write-Host ""
Write-Host "📦 Installing Backend dependencies..." -ForegroundColor Yellow
Set-Location backend
if (-not (Test-Path "node_modules")) {
    npm install
}
Set-Location ..

Write-Host ""
Write-Host "🔥 Starting Backend Server..." -ForegroundColor Cyan
$backendJob = Start-Job -ScriptBlock {
    Set-Location $using:PWD\backend
    npm run dev
}

Write-Host "⏳ Waiting for backend to start..." -ForegroundColor Yellow
Start-Sleep -Seconds 5

# Kiểm tra backend đã sẵn sàng chưa
$maxAttempts = 10
$attempt = 0
$backendReady = $false

while ($attempt -lt $maxAttempts -and -not $backendReady) {
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:3000/api/health" -TimeoutSec 2 -ErrorAction Stop
        if ($response.StatusCode -eq 200) {
            $backendReady = $true
            Write-Host "✅ Backend is ready!" -ForegroundColor Green
        }
    } catch {
        $attempt++
        Write-Host "⏳ Waiting for backend... ($attempt/$maxAttempts)" -ForegroundColor Yellow
        Start-Sleep -Seconds 2
    }
}

if (-not $backendReady) {
    Write-Host "⚠️  Backend may not be ready, but continuing..." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "📱 Starting Flutter App..." -ForegroundColor Cyan
Write-Host ""

# Chạy Flutter trong terminal hiện tại
flutter run -d chrome

# Cleanup khi thoát
Write-Host ""
Write-Host "🛑 Stopping Backend..." -ForegroundColor Yellow
Stop-Job $backendJob
Remove-Job $backendJob

Write-Host "✅ Done!" -ForegroundColor Green
