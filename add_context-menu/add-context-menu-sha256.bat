@echo off
fsutil dirty query %systemdrive% 1>nul 2>nul || (
    echo Requesting admin rights...
    powershell start-process "%~f0" -verb runas
    exit /b
)
set "MENU=Generate SHA256 Checksum"
set "SCRIPT=%~dp0..\auto\generate-sha256.bat"
echo This will add a right-click menu "%MENU%" for all files using:
echo %SCRIPT%
set /p CONFIRM="Proceed? (Y/N): "
if /I not "%CONFIRM%"=="Y" exit /b
reg add "HKEY_CLASSES_ROOT\*\shell\%MENU%" /ve /d "%MENU%" /f
reg add "HKEY_CLASSES_ROOT\*\shell\%MENU%\command" /ve /d "\"%SCRIPT%\" \"%%1\"" /f
echo Done.
pause