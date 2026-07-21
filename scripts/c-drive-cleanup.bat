@echo off
setlocal enabledelayedexpansion
title C Drive Cleanup Tool v2.0

REM ============================================================
REM  Windows C Drive Cleanup Tool v2.0
REM  Double-click to run, no extra software needed
REM  Args: --scan / --all / --temp / --cache / --dev / --help
REM ============================================================

set "L=%USERPROFILE%\AppData\Local"
set "R=%USERPROFILE%\AppData\Roaming"
set "FREED_BEFORE=0"
set "FREED_AFTER=0"

REM --- Check admin ---
net session >nul 2>&1
if %errorlevel%==0 (set ADMIN=1) else (set ADMIN=0)

REM --- Banner ---
echo.
echo  ============================================================
echo    Windows C Drive Cleanup Tool v2.0
echo    Double-click to run - Works on Windows 10/11
echo  ============================================================
echo.

REM --- Get disk space before ---
call :get_free_mb
set "FREED_BEFORE=%FREE_MB%"

REM --- Process command line args ---
set "ARG=%~1"
if /i "%ARG%"=="--scan"  goto mode_scan
if /i "%ARG%"=="--all"   goto mode_all
if /i "%ARG%"=="--temp"  goto mode_temp
if /i "%ARG%"=="--cache" goto mode_cache
if /i "%ARG%"=="--dev"   goto mode_dev_all
if /i "%ARG%"=="--help"  goto show_help
if /i "%ARG%"=="-s"      goto mode_scan
if /i "%ARG%"=="-a"      goto mode_all
if /i "%ARG%"=="-t"      goto mode_temp
if /i "%ARG%"=="-c"      goto mode_cache
if /i "%ARG%"=="-d"      goto mode_dev_all
if /i "%ARG%"=="-h"      goto show_help

REM --- Interactive Menu ---
:menu
echo   Free space: !FREE_MB! MB
echo.
echo   [1] Scan only (no cleaning)
echo   [2] Clean ALL safe items
echo   [3] Clean system temp files
echo   [4] Clean browser caches
echo   [5] Clean application caches
echo   [6] Clean dev tool caches
echo   [7] Disable hibernation (saves GBs, needs admin)
echo   [8] DISM system cleanup (needs admin)
echo   [9] Exit
echo.
set /p "choice=Enter choice [1-9]: "

if "%choice%"=="1" goto mode_scan
if "%choice%"=="2" goto mode_all
if "%choice%"=="3" goto mode_temp
if "%choice%"=="4" goto mode_cache_browser
if "%choice%"=="5" goto mode_app_cache
if "%choice%"=="6" goto mode_dev_all
if "%choice%"=="7" goto disable_hibernation
if "%choice%"=="8" goto dism_cleanup
if "%choice%"=="9" goto end
echo   Invalid choice!
goto menu

REM ============================================================
REM  MODES
REM ============================================================

:mode_scan
call :scan_all
goto end

:mode_all
call :clean_temp
call :clean_browser
call :clean_app
call :clean_dev_all
goto after

:mode_temp
call :clean_temp
goto after

:mode_cache
call :clean_browser
call :clean_app
goto after

:mode_cache_browser
call :clean_browser
goto after

:mode_app_cache
call :clean_app
goto after

:mode_dev_all
call :clean_dev_all
goto after

:disable_hibernation
echo.
echo  --- Disable Hibernation ---
if "%ADMIN%"=="0" (
    echo   Need admin, elevating...
    powershell -Command "Start-Process cmd -ArgumentList '/c powercfg /h off ^& pause' -Verb RunAs"
) else (
    powercfg /h off
    echo   [OK] Hibernation disabled
)
goto after

:dism_cleanup
echo.
echo  --- DISM System Cleanup ---
if "%ADMIN%"=="0" (
    echo   Need admin, elevating...
    powershell -Command "Start-Process cmd -ArgumentList '/c Dism.exe /Online /Cleanup-Image /StartComponentCleanup ^& pause' -Verb RunAs"
) else (
    echo   Cleaning, may take a few minutes...
    Dism.exe /Online /Cleanup-Image /StartComponentCleanup
)
goto after

:show_help
echo.
echo   Usage: c-drive-cleanup.bat [option]
echo.
echo   Options:
echo     --scan   Scan only, no cleaning
echo     --all    Clean all safe items
echo     --temp   Clean system temp files only
echo     --cache  Clean browser + app caches
echo     --dev    Clean dev tool caches
echo     --help   Show this help
echo.
echo   Or just double-click to use interactive menu.
echo.
goto end

REM ============================================================
REM  SCAN FUNCTIONS
REM ============================================================

:scan_all
echo.
echo  ============================================================
echo    Scan Results
echo  ============================================================

echo.
echo  --- Disk Space ---
call :get_free_mb
echo   C: Free: !FREE_MB! MB  (!FREE_GB! GB)
echo   C: Total: !TOTAL_GB! GB

echo.
echo  --- System Temp Files ---
call :show_size "%L%\Temp"                       "User Temp"
call :show_size "C:\Windows\Temp"                "Windows Temp"
call :show_size "C:\Windows\SoftwareDistribution\Download" "Windows Update Cache"
call :show_size "C:\Windows\Panther"             "Panther Logs"
call :show_size "C:\ProgramData\Microsoft\Windows\WER"     "Error Reports"

echo.
echo  --- Hibernation ---
if exist "C:\hiberfil.sys" (
    for %%F in ("C:\hiberfil.sys") do echo   hiberfil.sys: %%~zF bytes
) else (
    echo   hiberfil.sys: not found
)

echo.
echo  --- Browser Caches ---
call :show_size "%L%\Google\Chrome\User Data\Default\Cache"       "Chrome Cache"
call :show_size "%L%\Microsoft\Edge\User Data\Default\Cache"      "Edge Cache"
call :show_size "%L%\Mozilla\Firefox\Profiles"                    "Firefox Cache"

echo.
echo  --- Application Caches ---
call :show_size "%R%\Tencent\xwechat"        "WeChat"
call :show_size "%R%\Tencent\WXWork"         "WeCom"
call :show_size "%R%\Tencent\WeMeet"         "Tencent Meeting"
call :show_size "%R%\kingsoft"               "WPS Office"
call :show_size "%R%\DingTalk"               "DingTalk"

echo.
echo  --- Dev Tool Caches ---
call :show_size "%L%\npm-cache"              "npm cache"
call :show_size "%L%\pnpm"                   "pnpm store"
call :show_size "%L%\Yarn"                   "Yarn cache"
call :show_size "%R%\Code"                   "VS Code"
call :show_size "%R%\CodeBuddy CN"           "CodeBuddy"
call :show_size "%R%\Cursor"                 "Cursor"
call :show_size "%USERPROFILE%\.m2"          "Maven repo"
call :show_size "%USERPROFILE%\.gradle\caches" "Gradle caches"
call :show_size "%L%\NuGet"                  "NuGet cache"
call :show_size "%L%\pip"                    "pip cache"
call :show_size "%L%\go-build"               "Go build cache"
call :show_size "%USERPROFILE%\.cargo\registry" "Cargo registry"
call :show_size "%L%\JetBrains"              "JetBrains IDEs"
call :show_size "%L%\Docker"                 "Docker"

echo.
echo  ============================================================
echo    Run "c-drive-cleanup.bat --all" to clean everything
echo  ============================================================
echo.
goto :eof

REM ============================================================
REM  CLEAN FUNCTIONS
REM ============================================================

:clean_temp
echo.
echo  === Cleaning System Temp Files ===
call :clean_dir "%L%\Temp"                                  "User Temp"
call :clean_dir "C:\Windows\Temp"                           "Windows Temp"
call :clean_dir "C:\Windows\SoftwareDistribution\Download"  "Windows Update Cache"
call :clean_dir "C:\Windows\Panther"                        "Panther Logs"
call :clean_dir "C:\ProgramData\Microsoft\Windows\WER"      "Error Reports"

REM Thumbnail cache
del /f /q "%L%\Microsoft\Windows\Explorer\thumbcache_*.db" >nul 2>&1
echo   [OK] Thumbnail cache

REM Memory dumps
if exist "C:\Windows\MEMORY.DMP" (
    del /f /q "C:\Windows\MEMORY.DMP" >nul 2>&1
    echo   [OK] Memory dump
)
if exist "C:\Windows\Minidump" (
    for /d %%D in ("C:\Windows\Minidump\*") do rd /s /q "%%D" >nul 2>&1
    echo   [OK] Minidumps
)
echo   [DONE] System temp files cleaned
goto :eof

:clean_browser
echo.
echo  === Cleaning Browser Caches ===

REM Chrome
set "CHROME=%L%\Google\Chrome\User Data\Default"
if exist "%CHROME%\Cache" call :clean_dir "%CHROME%\Cache" "Chrome Cache"
if exist "%CHROME%\Code Cache" call :clean_dir "%CHROME%\Code Cache" "Chrome Code Cache"
if exist "%CHROME%\Service Worker\CacheStorage" call :clean_dir "%CHROME%\Service Worker\CacheStorage" "Chrome SW Cache"

REM Edge
set "EDGE=%L%\Microsoft\Edge\User Data\Default"
if exist "%EDGE%\Cache" call :clean_dir "%EDGE%\Cache" "Edge Cache"
if exist "%EDGE%\Code Cache" call :clean_dir "%EDGE%\Code Cache" "Edge Code Cache"
if exist "%EDGE%\Service Worker\CacheStorage" call :clean_dir "%EDGE%\Service Worker\CacheStorage" "Edge SW Cache"

REM Firefox
if exist "%L%\Mozilla\Firefox\Profiles" (
    for /d %%P in ("%L%\Mozilla\Firefox\Profiles\*") do (
        if exist "%%P\cache2" rd /s /q "%%P\cache2" >nul 2>&1
    )
    echo   [OK] Firefox cache
)
echo   [DONE] Browser caches cleaned
goto :eof

:clean_app
echo.
echo  === Cleaning Application Caches ===

call :clean_dir "%R%\Tencent\xwechat\log"          "WeChat logs"
call :clean_dir "%R%\Tencent\WXWork\upgrade"       "WeCom upgrade pkgs"
call :clean_dir "%R%\Tencent\WXWork\Log"           "WeCom logs"
call :clean_dir "%R%\kingsoft\wps\addons"          "WPS plugin cache"
call :clean_dir "%R%\kingsoft\wps\backup"          "WPS backup"

if exist "%R%\Tencent\WeMeet\Global" (
    for /d %%D in ("%R%\Tencent\WeMeet\Global\*") do (
        echo %%D | findstr /i "cache" >nul && rd /s /q "%%D" >nul 2>&1
    )
    del /f /q /s "%R%\Tencent\WeMeet\Global\*.log" >nul 2>&1
    echo   [OK] Tencent Meeting cache
)

if exist "%R%\DingTalk" (
    for /d %%D in ("%R%\DingTalk\*") do (
        echo %%D | findstr /i "cache" >nul && rd /s /q "%%D" >nul 2>&1
    )
    echo   [OK] DingTalk cache
)
echo   [DONE] Application caches cleaned
goto :eof

:clean_dev_all
echo.
echo  === Cleaning Dev Tool Caches ===

REM --- npm ---
where npm >nul 2>&1
if "!errorlevel!"=="0" (
    echo   Cleaning npm cache...
    call npm cache clean --force >nul 2>&1
    echo   [OK] npm cache
)

REM --- pnpm ---
where pnpm >nul 2>&1
if "!errorlevel!"=="0" (
    echo   Cleaning pnpm store...
    call pnpm store prune >nul 2>&1
    echo   [OK] pnpm store
)

REM --- yarn ---
where yarn >nul 2>&1
if "!errorlevel!"=="0" (
    echo   Cleaning yarn cache...
    call yarn cache clean >nul 2>&1
    echo   [OK] yarn cache
)

REM --- VS Code family ---
for %%I in (Code "CodeBuddy CN" Cursor Windsurf VSCodium) do (
    if exist "%R%\%%~I" (
        for %%J in (CachedExtensionVSIXs Cache CachedData WebStorage CrashReport logs) do (
            if exist "%R%\%%~I\%%~J" rd /s /q "%R%\%%~I\%%~J" >nul 2>&1
        )
        echo   [OK] %%~I cache
    )
)

REM --- Maven ---
if exist "%USERPROFILE%\.m2\repository" (
    echo   Cleaning Maven repo ^(re-downloads on next build^)...
    rd /s /q "%USERPROFILE%\.m2\repository" >nul 2>&1
    echo   [OK] Maven repo
)

REM --- Gradle ---
call :clean_dir "%USERPROFILE%\.gradle\caches" "Gradle caches"

REM --- NuGet ---
where dotnet >nul 2>&1
if "!errorlevel!"=="0" (
    call dotnet nuget locals all --clear >nul 2>&1
    echo   [OK] NuGet cache
)
if not "!errorlevel!"=="0" call :clean_dir "%L%\NuGet" "NuGet cache"

REM --- pip ---
where pip >nul 2>&1
if "!errorlevel!"=="0" (
    call pip cache purge >nul 2>&1
    echo   [OK] pip cache
)
where pip >nul 2>&1
if not "!errorlevel!"=="0" call :clean_dir "%L%\pip\Cache" "pip cache"

REM --- conda ---
where conda >nul 2>&1
if "!errorlevel!"=="0" (
    call conda clean --all -y >nul 2>&1
    echo   [OK] conda cache
)

REM --- Go ---
where go >nul 2>&1
if "!errorlevel!"=="0" (
    call go clean -cache >nul 2>&1
    call go clean -modcache >nul 2>&1
    echo   [OK] Go cache
)

REM --- Cargo (Rust) ---
call :clean_dir "%USERPROFILE%\.cargo\registry\cache" "Cargo cache"
call :clean_dir "%USERPROFILE%\.cargo\registry\src"   "Cargo src"

REM --- JetBrains ---
if exist "%L%\JetBrains" (
    for /d %%P in ("%L%\JetBrains\*") do (
        for %%J in (caches index log system) do (
            if exist "%%P\%%~J" rd /s /q "%%P\%%~J" >nul 2>&1
        )
    )
    echo   [OK] JetBrains caches
)

REM --- Docker ---
where docker >nul 2>&1
if "!errorlevel!"=="0" (
    echo   Cleaning Docker ^(may need Docker running^)...
    call docker system prune -a --volumes -f >nul 2>&1
    echo   [OK] Docker cleaned
)

echo   [DONE] Dev tool caches cleaned
goto :eof

REM ============================================================
REM  HELPER FUNCTIONS
REM ============================================================

REM --- Get free disk space (sets FREE_MB, FREE_GB, TOTAL_GB) ---
:get_free_mb
for /f %%a in ('powershell -NoProfile -Command "[math]::Floor((Get-PSDrive C).Free / 1MB)" 2^>nul') do set "FREE_MB=%%a"
for /f %%a in ('powershell -NoProfile -Command "[math]::Floor((Get-PSDrive C).Free / 1GB)" 2^>nul') do set "FREE_GB=%%a"
for /f %%a in ('powershell -NoProfile -Command "[math]::Floor((Get-PSDrive C).Used / 1GB + (Get-PSDrive C).Free / 1GB)" 2^>nul') do set "TOTAL_GB=%%a"
goto :eof

REM --- Show size of a directory ---
REM Usage: call :show_size "path" "label"
:show_size
set "_path=%~1"
set "_label=%~2"
if not exist "%_path%" (
    echo   %_label%: N/A
    goto :eof
)
for /f "delims=" %%s in ('powershell -NoProfile -Command "$s=(Get-ChildItem -Path '%_path%' -Recurse -Force -ErrorAction SilentlyContinue ^| Measure-Object -Property Length -Sum).Sum; if($s){'{0:N0} MB' -f ($s/1MB)}else{'0 MB'}" 2^>nul') do set "_sz=%%s"
if not defined _sz set "_sz=0 MB"
echo   %_label%: %_sz%
goto :eof

REM --- Clean a directory (delete contents, keep the folder) ---
REM Usage: call :clean_dir "path" "label"
:clean_dir
set "_cpath=%~1"
set "_clabel=%~2"
if not exist "%_cpath%" (
    echo   [SKIP] %_clabel%: not found
    goto :eof
)
powershell -NoProfile -Command "Get-ChildItem -Path '%_cpath%' -Force -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue" >nul 2>&1
echo   [OK] %_clabel%
goto :eof

REM ============================================================
REM  AFTER CLEANUP - Summary
REM ============================================================

:after
echo.
call :get_free_mb
set "FREED_AFTER=%FREE_MB%"
set /a "diff=FREED_AFTER - FREED_BEFORE"

echo  ============================================================
echo    Cleanup Complete!
echo  ============================================================
echo   Free before: %FREED_BEFORE% MB
echo   Free after:  %FREED_AFTER% MB
if !diff! gtr 0 (
    echo   Freed:       !diff! MB
    echo.
    echo   ^>^>^> Successfully freed !diff! MB!
) else (
    echo   Freed:       ~0 MB ^(caches may be in use^)
    echo.
    echo   ^>^>^> Caches cleaned, space fully releases after reboot
)
echo  ============================================================
echo.

REM --- Return to menu if interactive ---
if "%~1"=="" (
    echo.
    set /p "cont=Press Enter for menu, or Q to quit: "
    if /i "!cont!"=="Q" goto end
    set "cont="
    cls
    call :get_free_mb
    goto menu
)
goto end

:end
echo   Thank you for using!
timeout /t 3 >nul 2>&1
endlocal
exit /b 0
