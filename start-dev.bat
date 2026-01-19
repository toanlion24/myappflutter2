@echo off
REM Batch script để khởi động Backend và Flutter cùng lúc
REM Usage: start-dev.bat

echo.
echo ========================================
echo   Starting Backend and Flutter App
echo ========================================
echo.

REM Kiểm tra Node.js
where node >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Node.js not found. Please install Node.js first.
    pause
    exit /b 1
)

REM Kiểm tra Flutter
where flutter >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Flutter not found. Please install Flutter first.
    pause
    exit /b 1
)

echo [INFO] Installing Flutter dependencies...
call flutter pub get

echo.
echo [INFO] Installing Backend dependencies...
cd backend
if not exist "node_modules" (
    call npm install
)
cd ..

echo.
echo [INFO] Starting Backend Server in new window...
start "Backend Server" cmd /k "cd backend && npm run dev"

echo.
echo [INFO] Waiting for backend to start...
timeout /t 5 /nobreak >nul

echo.
echo [INFO] Starting Flutter App...
echo.
call flutter run -d chrome

echo.
echo [INFO] Press any key to stop backend server...
pause >nul

REM Tìm và kill process node trong backend
for /f "tokens=2" %%a in ('tasklist ^| findstr /i "node.exe"') do (
    taskkill /F /PID %%a >nul 2>&1
)

echo.
echo [INFO] Done!
pause
