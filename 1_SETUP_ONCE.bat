@echo off
title MAT LAB ASS 2 - one-time setup
cd /d "%~dp0supabase_registration"
echo Working in: %cd%
echo.
call flutter create . --org com.student --project-name supabase_registration --platforms=web,android
call flutter pub get
echo.
echo ===== Setup finished. Edit supabase_registration\lib\config.dart =====
echo ===== then double-click 2_RUN_APP.bat                             =====
pause
