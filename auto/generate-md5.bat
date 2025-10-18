@echo off
setlocal
set "ALGO=MD5"
set "SCRIPT_PATH=%~dp0..\generate-checksums.bat"
call "%SCRIPT_PATH%" "%~1" --auto %ALGO%
exit /b