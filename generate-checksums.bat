@echo off
setlocal enabledelayedexpansion

:: ======================== USER CONFIGURATION ===========================
:: (Set paths to custom binaries or 'disable' to hide from menu; leave blank to auto-detect in PATH)

set "MD2_CMD="
set "MD4_CMD="
set "MD5_CMD="
set "SHA1_CMD="
set "SHA256_CMD="
set "SHA384_CMD="
set "SHA512_CMD="
set "SHA3_224_CMD="
set "SHA3_256_CMD="
set "SHA3_384_CMD="
set "SHA3_512_CMD="
set "BLAKE2B_CMD="
set "BLAKE2S_CMD="
set "WHIRLPOOL_CMD="
set "RIPEMD160_CMD="
set "CRC32_CMD="
set "TIGER_CMD="

:: Force certutil for MD2/MD4 even if OpenSSL is present (1 = yes, 0 = auto)
set "FORCE_CERTUTIL_MD2=0"
set "FORCE_CERTUTIL_MD4=0"

:: Output location: "same" (next to file), "hash", "checksum", or full path (e.g. C:\hashes)
set "OUTPUT_LOCATION=same"

:: Hash line format: "hash *filename" (default), "filename:hash", "hash filename"
set "HASH_LINE_FORMAT=hash *filename"

:: Show compute time and file size in summary (1=yes, 0=no)
set "SHOW_TIMING=1"
set "SHOW_FILESIZE=1"

:: ===================== END USER CONFIGURATION ==========================

:: ===================== AUTO-DETECT BINARIES ============================
for %%A in (MD2 MD4 MD5 SHA1 SHA256 SHA384 SHA512) do (
    if /I "!%%A_CMD!"=="disable" (
        set "HAS_%%A=0"
    ) else if not "!%%A_CMD!"=="" (
        if exist "!%%A_CMD!" (set "HAS_%%A=1") else (set "HAS_%%A=0")
    ) else (
        where certutil >nul 2>&1 && set "HAS_%%A=1" && set "%%A_CMD=certutil"
    )
)
:: Extended hashes using OpenSSL
for %%A in (SHA3_224 SHA3_256 SHA3_384 SHA3_512 BLAKE2B BLAKE2S WHIRLPOOL RIPEMD160 TIGER) do (
    if /I "!%%A_CMD!"=="disable" (
        set "HAS_%%A=0"
    ) else if not "!%%A_CMD!"=="" (
        if exist "!%%A_CMD!" (set "HAS_%%A=1") else (set "HAS_%%A=0")
    ) else (
        where openssl >nul 2>&1 && set "HAS_%%A=1" && set "%%A_CMD=openssl"
    )
)
:: CRC32 via 7-Zip
if /I "%CRC32_CMD%"=="disable" (
    set "HAS_CRC32=0"
) else if not "%CRC32_CMD%"=="" (
    if exist "%CRC32_CMD%" (set "HAS_CRC32=1") else (set "HAS_CRC32=0")
) else (
    where 7z >nul 2>&1 && set "HAS_CRC32=1" && set "CRC32_CMD=7z"
)

set "HAS_MD2=1"
set "HAS_MD4=1"
if "%FORCE_CERTUTIL_MD2%"=="1" set "MD2_CMD=certutil"
if "%FORCE_CERTUTIL_MD4%"=="1" set "MD4_CMD=certutil"
:: ===================== END AUTO-DETECT ================================

:: ===================== FILE SELECTION ================================
if "%~1"=="" (
    echo No file specified. Drag a file onto this script or select one.
    for /f "delims=" %%f in ('powershell -noprofile -command ^
        "& {Add-Type -AssemblyName System.Windows.Forms; $ofd = New-Object Windows.Forms.OpenFileDialog; $ofd.Filter = 'All files (*.*)|*.*'; if ($ofd.ShowDialog() -eq 'OK') { $ofd.FileName }}"') do set "file=%%f"
    if "!file!"=="" (
        echo No file selected.
        pause
        exit /b
    )
) else (
    set "file=%~1"
)

if not exist "!file!" (
    echo File not found: !file!
    pause
    exit /b
)

:: ===================== PATHS & NAMES ================================
set "name="
set "ext="
set "dir="
for %%F in ("!file!") do (
    set "name=%%~nF"
    set "ext=%%~xF"
    set "dir=%%~dpF"
)

:: Output directory logic
if /I "%OUTPUT_LOCATION%"=="same" (
    set "outdir=!dir!"
) else if /I "%OUTPUT_LOCATION%"=="hash" (
    set "outdir=!dir!hash\"
    if not exist "!outdir!" mkdir "!outdir!"
) else if /I "%OUTPUT_LOCATION%"=="checksum" (
    set "outdir=!dir!checksum\"
    if not exist "!outdir!" mkdir "!outdir!"
) else (
    set "outdir=%OUTPUT_LOCATION%"
    if not exist "!outdir!" mkdir "!outdir!"
)

set "summary_file=!outdir!!name!.checksums"
set "sfv_file=!outdir!!name!.sfv"

:: ===================== ALGORITHM MENU ================================
echo Generating checksum files for "!name!!ext!"...
echo.
echo Select checksums to generate:
if "!HAS_MD5!"=="1" echo [5] MD5        - Fast, widely used, but cryptographically broken
if "!HAS_SHA1!"=="1" echo [1] SHA1       - More secure than MD5, but outdated for crypto
if "!HAS_SHA256!"=="1" echo [2] SHA256     - Modern, secure, widely trusted standard
if "!HAS_SHA384!"=="1" echo [3] SHA384     - Enhanced security, longer hash
if "!HAS_SHA512!"=="1" echo [S] SHA512     - High security, longest hash
if "!HAS_CRC32!"=="1" echo [C] CRC-32     - Error detection, fast, requires 7-Zip
if "!HAS_MD2!"=="1" echo [M] MD2        - Legacy, very slow, insecure
if "!HAS_MD4!"=="1" echo [D] MD4        - Legacy, slow, insecure
if "!HAS_BLAKE2B!"=="1" echo [B] BLAKE2b    - Modern, fast, secure (requires OpenSSL)
if "!HAS_BLAKE2S!"=="1" echo [Z] BLAKE2s    - Modern, fast, secure (requires OpenSSL)
if "!HAS_WHIRLPOOL!"=="1" echo [W] Whirlpool  - Modern, secure, less common (requires OpenSSL)
if "!HAS_RIPEMD160!"=="1" echo [R] RIPEMD160  - Modern, secure, less common (requires OpenSSL)
if "!HAS_SHA3_256!"=="1" echo [K] SHA3-256    - Modern, secure, requires OpenSSL
if "!HAS_SHA3_512!"=="1" echo [L] SHA3-512    - Modern, secure, requires OpenSSL
if "!HAS_TIGER!"=="1" echo [T] Tiger      - Modern, secure, less common (requires OpenSSL)
echo [ ] Common     - MD5, SHA1, SHA256, SHA384, SHA512
echo [X] All        - All above found
echo.

set /p "choice=Enter choice (comma-separated, or Enter for Common): "
set "choice=%choice: =%"

:: ===================== ALGORITHM SELECTION ============================
set "algos="
if "%choice%"=="" (
    if "!HAS_MD5!"=="1" set "algos=!algos! MD5"
    if "!HAS_SHA1!"=="1" set "algos=!algos! SHA1"
    if "!HAS_SHA256!"=="1" set "algos=!algos! SHA256"
    if "!HAS_SHA384!"=="1" set "algos=!algos! SHA384"
    if "!HAS_SHA512!"=="1" set "algos=!algos! SHA512"
) else if /I "%choice%"=="X" (
    for %%A in (MD2 MD4 MD5 SHA1 SHA256 SHA384 SHA512 SHA3_224 SHA3_256 SHA3_384 SHA3_512 BLAKE2B BLAKE2S WHIRLPOOL RIPEMD160 CRC32 TIGER) do (
        if "!HAS_%%A!"=="1" set "algos=!algos! %%A"
    )
) else (
    for %%i in (%choice:,= %) do (
        set "item=%%i"
        if /I "!item!"=="5" if "!HAS_MD5!"=="1" set "algos=!algos! MD5"
        if /I "!item!"=="MD5" if "!HAS_MD5!"=="1" set "algos=!algos! MD5"
        if /I "!item!"=="1" if "!HAS_SHA1!"=="1" set "algos=!algos! SHA1"
        if /I "!item!"=="SHA1" if "!HAS_SHA1!"=="1" set "algos=!algos! SHA1"
        if /I "!item!"=="2" if "!HAS_SHA256!"=="1" set "algos=!algos! SHA256"
        if /I "!item!"=="SHA256" if "!HAS_SHA256!"=="1" set "algos=!algos! SHA256"
        if /I "!item!"=="3" if "!HAS_SHA384!"=="1" set "algos=!algos! SHA384"
        if /I "!item!"=="SHA384" if "!HAS_SHA384!"=="1" set "algos=!algos! SHA384"
        if /I "!item!"=="S" if "!HAS_SHA512!"=="1" set "algos=!algos! SHA512"
        if /I "!item!"=="SHA512" if "!HAS_SHA512!"=="1" set "algos=!algos! SHA512"
        if /I "!item!"=="C" if "!HAS_CRC32!"=="1" set "algos=!algos! CRC32"
        if /I "!item!"=="CRC32" if "!HAS_CRC32!"=="1" set "algos=!algos! CRC32"
        if /I "!item!"=="M" if "!HAS_MD2!"=="1" set "algos=!algos! MD2"
        if /I "!item!"=="MD2" if "!HAS_MD2!"=="1" set "algos=!algos! MD2"
        if /I "!item!"=="D" if "!HAS_MD4!"=="1" set "algos=!algos! MD4"
        if /I "!item!"=="MD4" if "!HAS_MD4!"=="1" set "algos=!algos! MD4"
        if /I "!item!"=="B" if "!HAS_BLAKE2B!"=="1" set "algos=!algos! BLAKE2B"
        if /I "!item!"=="Z" if "!HAS_BLAKE2S!"=="1" set "algos=!algos! BLAKE2S"
        if /I "!item!"=="W" if "!HAS_WHIRLPOOL!"=="1" set "algos=!algos! WHIRLPOOL"
        if /I "!item!"=="R" if "!HAS_RIPEMD160!"=="1" set "algos=!algos! RIPEMD160"
        if /I "!item!"=="K" if "!HAS_SHA3_256!"=="1" set "algos=!algos! SHA3_256"
        if /I "!item!"=="L" if "!HAS_SHA3_512!"=="1" set "algos=!algos! SHA3_512"
        if /I "!item!"=="T" if "!HAS_TIGER!"=="1" set "algos=!algos! TIGER"
    )
)

if "!algos!"=="" (
    echo No valid checksums selected. Exiting.
    pause
    exit /b
)

echo Selected checksums:!algos!
echo Confirm generating these checksums? (Y/N, default Y)
set /p "confirm="
if "!confirm!"=="" set "confirm=Y"
if /I not "!confirm!"=="Y" exit /b

if exist "!summary_file!" del "!summary_file!"
if "!algos!"=="CRC32" if exist "!sfv_file!" del "!sfv_file!"

echo Starting checksum calculations...
set "starttime=%time%"
for %%a in (!algos!) do (
    set "hash="
    set "tool="
    set "algo_lower=%%a"
    call :tolower algo_lower
    set "outfile=!outdir!!name!.!algo_lower!"

    if /I "%%a"=="CRC32" (
        set "tool=!CRC32_CMD!"
        echo Calculating CRC-32...
        for /f "tokens=2 delims=:" %%h in ('!CRC32_CMD! h -scrcCRC32 "!file!" ^| findstr /c:"CRC32 for data"') do set "hash=%%h"
        set "hash=!hash: =!"
        echo !hash! *"!name!!ext!" > "!outdir!!name!.crc32"
        echo "!name!!ext!" !hash! > "!sfv_file!"
        echo CRC-32: !hash! (via !tool!) >> "!summary_file!"
        echo Generated: !outdir!!name!.crc32 : !hash!
    ) else if /I "%%a"=="MD2" (
        set "tool=!MD2_CMD!"
        if /I "!tool!"=="certutil" (
            for /f "skip=1 delims=" %%h in ('certutil -hashfile "!file!" MD2 ^| find /v "CertUtil"') do set "hash=%%h"
        ) else (
            for /f "delims=" %%h in ('!tool! dgst -md2 "!file!"') do set "hash=%%h"
            set "hash=!hash:* =!"
        )
        echo !hash! *"!name!!ext!" > "!outfile!"
        echo MD2: !hash! (via !tool!) >> "!summary_file!"
        echo Generated: !outfile! : !hash!
    ) else if /I "%%a"=="MD4" (
        set "tool=!MD4_CMD!"
        if /I "!tool!"=="certutil" (
            for /f "skip=1 delims=" %%h in ('certutil -hashfile "!file!" MD4 ^| find /v "CertUtil"') do set "hash=%%h"
        ) else (
            for /f "delims=" %%h in ('!tool! dgst -md4 "!file!"') do set "hash=%%h"
            set "hash=!hash:* =!"
        )
        echo !hash! *"!name!!ext!" > "!outfile!"
        echo MD4: !hash! (via !tool!) >> "!summary_file!"
        echo Generated: !outfile! : !hash!
    ) else if /I "%%a"=="BLAKE2B" (
        set "tool=!BLAKE2B_CMD!"
        for /f "delims=" %%h in ('!tool! dgst -blake2b512 "!file!"') do set "hash=%%h"
        set "hash=!hash:* =!"
        echo !hash! *"!name!!ext!" > "!outfile!"
        echo BLAKE2B: !hash! (via !tool!) >> "!summary_file!"
        echo Generated: !outfile! : !hash!
    ) else if /I "%%a"=="BLAKE2S" (
        set "tool=!BLAKE2S_CMD!"
        for /f "delims=" %%h in ('!tool! dgst -blake2s256 "!file!"') do set "hash=%%h"
        set "hash=!hash:* =!"
        echo !hash! *"!name!!ext!" > "!outfile!"
        echo BLAKE2S: !hash! (via !tool!) >> "!summary_file!"
        echo Generated: !outfile! : !hash!
    ) else if /I "%%a"=="WHIRLPOOL" (
        set "tool=!WHIRLPOOL_CMD!"
        for /f "delims=" %%h in ('!tool! dgst -whirlpool "!file!"') do set "hash=%%h"
        set "hash=!hash:* =!"
        echo !hash! *"!name!!ext!" > "!outfile!"
        echo WHIRLPOOL: !hash! (via !tool!) >> "!summary_file!"
        echo Generated: !outfile! : !hash!
    ) else if /I "%%a"=="RIPEMD160" (
        set "tool=!RIPEMD160_CMD!"
        for /f "delims=" %%h in ('!tool! dgst -ripemd160 "!file!"') do set "hash=%%h"
        set "hash=!hash:* =!"
        echo !hash! *"!name!!ext!" > "!outfile!"
        echo RIPEMD160: !hash! (via !tool!) >> "!summary_file!"
        echo Generated: !outfile! : !hash!
    ) else if /I "%%a"=="SHA3_256" (
        set "tool=!SHA3_256_CMD!"
        for /f "delims=" %%h in ('!tool! dgst -sha3-256 "!file!"') do set "hash=%%h"
        set "hash=!hash:* =!"
        echo !hash! *"!name!!ext!" > "!outfile!"
        echo SHA3-256: !hash! (via !tool!) >> "!summary_file!"
        echo Generated: !outfile! : !hash!
    ) else if /I "%%a"=="SHA3_512" (
        set "tool=!SHA3_512_CMD!"
        for /f "delims=" %%h in ('!tool! dgst -sha3-512 "!file!"') do set "hash=%%h"
        set "hash=!hash:* =!"
        echo !hash! *"!name!!ext!" > "!outfile!"
        echo SHA3-512: !hash! (via !tool!) >> "!summary_file!"
        echo Generated: !outfile! : !hash!
    ) else if /I "%%a"=="TIGER" (
        set "tool=!TIGER_CMD!"
        for /f "delims=" %%h in ('!tool! dgst -tiger "!file!"') do set "hash=%%h"
        set "hash=!hash:* =!"
        echo !hash! *"!name!!ext!" > "!outfile!"
        echo TIGER: !hash! (via !tool!) >> "!summary_file!"
        echo Generated: !outfile! : !hash!
    ) else (
        set "tool=!%%a_CMD!"
        for /f "skip=1 delims=" %%h in ('!tool! -hashfile "!file!" %%a ^| find /v "CertUtil"') do set "hash=%%h"
        set "hash=!hash: =!"
        echo !hash! *"!name!!ext!" > "!outfile!"
        echo %%a: !hash! (via !tool!) >> "!summary_file!"
        echo Generated: !outfile! : !hash!
    )
)

set "endtime=%time%"

if "%SHOW_FILESIZE%"=="1" (
    for %%F in ("!file!") do set "filesize=%%~zF"
    echo File size: !filesize! bytes >> "!summary_file!"
)
if "%SHOW_TIMING%"=="1" (
    echo Start time: !starttime! >> "!summary_file!"
    echo End time: !endtime! >> "!summary_file!"
)

echo All selected checksums summarized in "!summary_file!"
echo Done.
pause
exit /b

:tolower
set "%1=!%1:MD5=md5!"
set "%1=!%1:SHA1=sha1!"
set "%1=!%1:SHA256=sha256!"
set "%1=!%1:SHA384=sha384!"
set "%1=!%1:SHA512=sha512!"
set "%1=!%1:MD2=md2!"
set "%1=!%1:MD4=md4!"
set "%1=!%1:CRC32=crc32!"
set "%1=!%1:BLAKE2B=blake2b!"
set "%1=!%1:BLAKE2S=blake2s!"
set "%1=!%1:WHIRLPOOL=whirlpool!"
set "%1=!%1:RIPEMD160=ripemd160!"
set "%1=!%1:SHA3_224=sha3_224!"
set "%1=!%1:SHA3_256=sha3_256!"
set "%1=!%1:SHA3_384=sha3_384!"
set "%1=!%1:SHA3_512=sha3_512!"
set "%1=!%1:TIGER=tiger!"
goto :eof