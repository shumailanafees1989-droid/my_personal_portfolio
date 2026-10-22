@echo off
title Push Portfolio to GitHub
color 0A
cd /d "%~dp0"
echo ========================================================
echo    Pushing your portfolio to GitHub...
echo ========================================================
echo.
git push --progress -u origin main
echo.
echo ========================================================
echo    Done! Press any key to close this window.
echo ========================================================
pause
