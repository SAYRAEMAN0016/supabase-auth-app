@echo off
title MAT LAB ASS 2 - running app
cd /d "%~dp0supabase_registration"
echo Working in: %cd%
echo.
call flutter run -d chrome --web-port 3000
pause
