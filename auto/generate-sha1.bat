@echo off
setlocal
set "ALGO=SHA1"
set "SCRIPT_PATH=%~dp0..\generate-checksums.bat"
call "%SCRIPT_PATH%" "%~1" --auto %ALGO%
exit /b