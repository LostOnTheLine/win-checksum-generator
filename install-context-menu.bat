@echo off
fsutil dirty query %systemdrive% 1>nul 2>nul || (
    echo This installer needs admin rights.
    powershell start-process "%~f0" -verb runas
    exit /b
)
echo =========================
echo Win Checksum Generator Installer
echo =========================

echo This script will install right-click context menus for:
echo   1. Main checksum generator
echo   2. Common algorithms: MD5, SHA1, SHA256, SHA512
echo
echo You can remove these menus later by running this script again and choosing 'uninstall'.
echo.
set /p do_main="Add main menu entry (all options)? (Y/N): "
set /p do_md5="Add MD5 menu? (Y/N): "
set /p do_sha1="Add SHA1 menu? (Y/N): "
set /p do_sha256="Add SHA256 menu? (Y/N): "
set /p do_sha512="Add SHA512 menu? (Y/N): "
echo.
set /p action="Install or Uninstall? (I/U): "
if /I "%action%"=="U" (
    if /I "%do_main%"=="Y" reg delete "HKEY_CLASSES_ROOT\*\shell\Generate Checksum Files" /f
    if /I "%do_md5%"=="Y" reg delete "HKEY_CLASSES_ROOT\*\shell\Generate MD5 Checksum" /f
    if /I "%do_sha1%"=="Y" reg delete "HKEY_CLASSES_ROOT\*\shell\Generate SHA1 Checksum" /f
    if /I "%do_sha256%"=="Y" reg delete "HKEY_CLASSES_ROOT\*\shell\Generate SHA256 Checksum" /f
    if /I "%do_sha512%"=="Y" reg delete "HKEY_CLASSES_ROOT\*\shell\Generate SHA512 Checksum" /f
    echo All selected context menus removed.
    pause
    exit /b
)
REM Installation
if /I "%do_main%"=="Y" call "%~dp0add_context-menu\add-context-menu-main.bat" /silent
if /I "%do_md5%"=="Y" call "%~dp0add_context-menu\add-context-menu-md5.bat" /silent
if /I "%do_sha1%"=="Y" call "%~dp0add_context-menu\add-context-menu-sha1.bat" /silent
if /I "%do_sha256%"=="Y" call "%~dp0add_context-menu\add-context-menu-sha256.bat" /silent
if /I "%do_sha512%"=="Y" call "%~dp0add_context-menu\add-context-menu-sha512.bat" /silent
echo All selected context menus added.
pause
exit /b