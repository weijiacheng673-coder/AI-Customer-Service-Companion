@echo off
chcp 65001 >nul
title AI-CustomerService Launcher

echo =====================================
echo 正在启动 AI 客服陪练开发环境
echo =====================================

cd /d "%~dp0"

REM 已下载过模型，跳过 HuggingFace 在线检查，加快启动速度
set HF_HUB_OFFLINE=1
set TRANSFORMERS_OFFLINE=1

echo [1/3] 启动后端服务 (FastAPI, http://localhost:8000)...
start "AI-CustomerService-Backend-8000" "%~dp0backend\start_backend.bat"

echo [2/3] 启动前端服务 (Vite, http://localhost:5173)...
start "AI-CustomerService-Frontend-5173" "%~dp0frontend\start_frontend.bat"

echo [3/3] 等待前端服务就绪...
:waitloop
timeout /t 1 /nobreak >nul
powershell -NoProfile -Command "if (-not (Test-NetConnection -ComputerName localhost -Port 5173 -InformationLevel Quiet -WarningAction SilentlyContinue)) { exit 1 }"
if errorlevel 1 goto waitloop

echo =====================================
echo 启动完成，正在打开浏览器...
echo =====================================
start "" "http://localhost:5173/"

echo 提示：关闭对应的黑色命令行窗口即可停止后端/前端服务。
pause
