@echo off
if "%~1"=="" (
    powershell -noprofile -executionpolicy bypass -file "%~dp0generate-checksums.ps1"
    exit /b
)
powershell -noprofile -executionpolicy bypass -file "%~dp0generate-checksums.ps1" -File "%~1"