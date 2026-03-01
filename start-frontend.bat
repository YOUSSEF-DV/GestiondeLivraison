@echo off
cd /d "%~dp0frontend"
start "Frontend Dev Server" cmd /k "npm run dev"
