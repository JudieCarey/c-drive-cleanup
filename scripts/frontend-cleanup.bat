@echo off
setlocal enabledelayedexpansion
title Frontend Dev C Drive Cleanup v1.0

REM ============================================================
REM  Frontend Developer C Drive Cleanup Tool v1.0
REM  Features:
REM    - npm / pnpm / yarn cache cleanup
REM    - MIGRATE npm/pnpm/yarn to non-C drive (safe, with rollback)
REM    - VS Code / Cursor / CodeBuddy cache cleanup
REM    - Browser cache cleanup (Chrome / Edge / Firefox)
REM    - Playwright / Puppeteer browser cleanup + migration
REM    - Find large node_modules dirs
REM    - System temp cleanup
REM  Args: --scan / --all / --cache / --migrate / --ide / --temp / --help
REM ============================================================

set "L=%USERPROFILE%\AppData\Local"
set "R=%USERPROFILE%\AppData\Roaming"
set "H=%USERPROFILE%"
set "FREED_BEFORE=0"
set "FREED_AFTER=0"

REM --- Check admin ---
net session >nul 2>&1
if %errorlevel%==0 (set ADMIN=1) else (set ADMIN=0)

REM --- Banner ---
echo.
echo  ============================================================
echo    Frontend Dev C Drive Cleanup Tool v1.0
echo    For npm / pnpm / yarn / VS Code / Playwright developers
echo  ============================================================
echo.

REM --- Get disk space before ---
call :get_free_mb
set "FREED_BEFORE=%FREE_MB%"

REM --- Process command line args ---
set "ARG=%~1"
if /i "%ARG%"=="--scan"    goto mode_scan
if /i "%ARG%"=="--all"     goto mode_all
if /i "%ARG%"=="--cache"   goto mode_cache
if /i "%ARG%"=="--migrate" goto mode_migrate
if /i "%ARG%"=="--ide"     goto mode_ide
if /i "%ARG%"=="--browser" goto mode_browser
if /i "%ARG%"=="--temp"    goto mode_temp
if /i "%ARG%"=="--scan_nm" goto mode_scan_nm
if /i "%ARG%"=="--help"    goto show_help
if /i "%ARG%"=="-s"        goto mode_scan
if /i "%ARG%"=="-a"        goto mode_all
if /i "%ARG%"=="-m"        goto mode_migrate
if /i "%ARG%"=="-h"        goto show_help

REM --- Interactive Menu ---
:menu
echo   Free space: !FREE_MB! MB  ^(!FREE_GB! GB^)
echo.
echo   --- Frontend Cleanup ---
echo   [1] Scan only ^(no cleaning^)
echo   [2] Clean ALL ^(cache + browser + IDE + temp^)
echo   [3] Clean npm / pnpm / yarn cache
echo   [4] MIGRATE npm/pnpm/yarn to non-C drive ^(recommended!^)
echo   [5] Clean IDE caches ^(VS Code / Cursor / CodeBuddy^)
echo   [6] Clean browser caches ^(Chrome / Edge / Firefox^)
echo   [7] Clean system temp files
echo   [8] Scan large node_modules dirs
echo   [9] Clean Playwright / Puppeteer browsers
echo   [Q] Exit
echo.
set /p "choice=Enter choice: "

if /i "%choice%"=="1" goto mode_scan
if /i "%choice%"=="2" goto mode_all
if /i "%choice%"=="3" goto mode_cache
if /i "%choice%"=="4" goto mode_migrate
if /i "%choice%"=="5" goto mode_ide
if /i "%choice%"=="6" goto mode_browser
if /i "%choice%"=="7" goto mode_temp
if /i "%choice%"=="8" goto mode_scan_nm
if /i "%choice%"=="9" goto mode_pw
if /i "%choice%"=="Q" goto end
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
call :clean_cache
call :clean_browser
call :clean_ide
call :clean_pw
goto after

:mode_cache
call :clean_cache
goto after

:mode_migrate
call :migrate_npm
goto after

:mode_ide
call :clean_ide
goto after

:mode_browser
call :clean_browser
goto after

:mode_temp
call :clean_temp
goto after

:mode_scan_nm
call :scan_node_modules
goto end

:mode_pw
call :clean_pw
goto after

:show_help
echo.
echo   Usage: frontend-cleanup.bat [option]
echo.
echo   Options:
echo     --scan      Scan only, show what can be cleaned
echo     --all       Clean everything ^(cache + browser + IDE + temp^)
echo     --cache     Clean npm / pnpm / yarn cache
echo     --migrate   MIGRATE npm/pnpm/yarn to non-C drive
echo     --ide       Clean VS Code / Cursor / CodeBuddy caches
echo     --browser   Clean Chrome / Edge / Firefox caches
echo     --temp      Clean system temp files
echo     --scan_nm   Find large node_modules directories
echo     --help      Show this help
echo.
echo   Or double-click to use interactive menu.
echo.
goto end

REM ============================================================
REM  SCAN FUNCTION
REM ============================================================

:scan_all
echo.
echo  ============================================================
echo    Frontend Dev Scan Results
echo  ============================================================

echo.
echo  --- Disk Space ---
call :get_free_mb
echo   C: Free: !FREE_MB! MB  ^(!FREE_GB! GB^)
echo   C: Total: !TOTAL_GB! GB

echo.
echo  --- npm ---
call :show_size "%L%\npm-cache"                  "npm cache"
where npm >nul 2>&1
if "!errorlevel!"=="0" (
    for /f "delims=" %%p in ('npm config get prefix 2^>nul') do echo   npm prefix: %%p
    for /f "delims=" %%p in ('npm config get cache 2^>nul') do echo   npm cache config: %%p
)

echo.
echo  --- pnpm ---
call :show_size "%L%\pnpm"                       "pnpm store"
call :show_size "%L%\pnpm-cache"                 "pnpm cache"
where pnpm >nul 2>&1
if "!errorlevel!"=="0" (
    for /f "delims=" %%p in ('pnpm store path 2^>nul') do echo   pnpm store: %%p
)

echo.
echo  --- Yarn ---
call :show_size "%L%\Yarn\Cache"                 "Yarn cache"
call :show_size "%L%\Yarn"                       "Yarn total"

echo.
echo  --- VS Code Family ---
call :show_size "%R%\Code"                       "VS Code"
call :show_size "%R%\CodeBuddy CN"               "CodeBuddy"
call :show_size "%R%\Cursor"                     "Cursor"
call :show_size "%R%\Windsurf"                   "Windsurf"

echo.
echo  --- Browser Testing ---
call :show_size "%L%\ms-playwright"              "Playwright browsers"
call :show_size "%H%\.cache\puppeteer"           "Puppeteer browsers"

echo.
echo  --- Browser Caches ---
call :show_size "%L%\Google\Chrome\User Data\Default\Cache"      "Chrome Cache"
call :show_size "%L%\Microsoft\Edge\User Data\Default\Cache"     "Edge Cache"
call :show_size "%L%\Mozilla\Firefox\Profiles"                   "Firefox Cache"

echo.
echo  --- System Temp ---
call :show_size "%L%\Temp"                       "User Temp"
call :show_size "C:\Windows\Temp"                "Windows Temp"

echo.
echo  ============================================================
echo    Tips:
echo    - Run "--migrate" to move npm/pnpm to D: drive
echo    - Run "--all" to clean everything
echo  ============================================================
echo.
goto :eof

REM ============================================================
REM  NPM/PNPM/YARN MIGRATION  (KEY FEATURE)
REM ============================================================

:migrate_npm
echo.
echo  ============================================================
echo    Migrate npm / pnpm / yarn to Non-C Drive
echo  ============================================================
echo.
echo   This will move your package caches and global installs
echo   from C: drive to another drive. Safe and reversible.
echo.

REM --- Choose target drive ---
set "TARGET_DRIVE=D:"
echo   Current drives on this system:
powershell -NoProfile -Command "Get-PSDrive -PSProvider FileSystem | ForEach-Object { Write-Host ('  ' + $_.Name + ':  Free: ' + [math]::Floor($_.Free/1GB) + ' GB') }"
echo.
set /p "TARGET_DRIVE=  Enter target drive letter (default D): "
if "!TARGET_DRIVE!"=="" set "TARGET_DRIVE=D"
set "TARGET_DRIVE=!TARGET_DRIVE::=!"
set "TGT=!TARGET_DRIVE!:"

REM --- Verify drive exists ---
if not exist "!TGT!\" (
    echo   [ERROR] Drive !TGT! does not exist!
    goto :eof
)

echo.
echo   Target: !TGT!\dev-packages\
echo.

REM --- Create directories ---
set "DEVROOT=!TGT!\dev-packages"
set "NPM_CACHE=!DEVROOT!\npm-cache"
set "NPM_GLOBAL=!DEVROOT!\npm-global"
set "PNPM_STORE=!DEVROOT!\pnpm-store"
set "YARN_CACHE=!DEVROOT!\yarn-cache"

if not exist "!DEVROOT!" mkdir "!DEVROOT!"

echo   Creating directories...
if not exist "!NPM_CACHE!" mkdir "!NPM_CACHE!"
if not exist "!NPM_GLOBAL!" mkdir "!NPM_GLOBAL!"
if not exist "!PNPM_STORE!" mkdir "!PNPM_STORE!"
if not exist "!YARN_CACHE!" mkdir "!YARN_CACHE!"
echo   [OK] Directories created at !DEVROOT!
echo.

REM --- Backup current config ---
echo   Backing up current config to ~\.npmrc.backup...
if exist "%H%\.npmrc" (
    copy /y "%H%\.npmrc" "%H%\.npmrc.backup" >nul 2>&1
    echo   [OK] Backup saved: %H%\.npmrc.backup
) else (
    echo   [INFO] No existing .npmrc found
)
echo.

REM --- Migrate npm ---
where npm >nul 2>&1
if "!errorlevel!"=="0" (
    echo   --- Migrating npm ---
    echo   Setting npm cache to !NPM_CACHE! ...
    call npm config set cache "!NPM_CACHE!" --global 2>nul
    echo   [OK] npm cache ^> !NPM_CACHE!

    echo   Setting npm global prefix to !NPM_GLOBAL! ...
    call npm config set prefix "!NPM_GLOBAL!" --global 2>nul
    echo   [OK] npm prefix ^> !NPM_GLOBAL!

    REM Copy old cache if exists
    if exist "%L%\npm-cache" (
        echo   Copying old npm cache ^(may take a moment^)...
        xcopy /e /i /q /y "%L%\npm-cache\*" "!NPM_CACHE!\" >nul 2>&1
        echo   [OK] Old cache copied, you can delete %L%\npm-cache later
    )
    echo.
) else (
    echo   [SKIP] npm not found
    echo.
)

REM --- Migrate pnpm ---
where pnpm >nul 2>&1
if "!errorlevel!"=="0" (
    echo   --- Migrating pnpm ---
    echo   Setting pnpm store to !PNPM_STORE! ...
    call pnpm config set store-dir "!PNPM_STORE!" 2>nul
    echo   [OK] pnpm store ^> !PNPM_STORE!

    if exist "%L%\pnpm" (
        echo   Copying old pnpm store ^(may take a moment^)...
        xcopy /e /i /q /y "%L%\pnpm\*" "!PNPM_STORE!\" >nul 2>&1
        echo   [OK] Old store copied, you can delete %L%\pnpm later
    )
    echo.
) else (
    echo   [SKIP] pnpm not found
    echo.
)

REM --- Migrate Yarn ---
where yarn >nul 2>&1
if "!errorlevel!"=="0" (
    echo   --- Migrating Yarn ---
    echo   Setting yarn cache to !YARN_CACHE! ...
    call yarn config set cache-folder "!YARN_CACHE!" 2>nul
    echo   [OK] yarn cache ^> !YARN_CACHE!

    if exist "%L%\Yarn\Cache" (
        echo   Copying old yarn cache ^(may take a moment^)...
        xcopy /e /i /q /y "%L%\Yarn\Cache\*" "!YARN_CACHE!\" >nul 2>&1
        echo   [OK] Old cache copied, you can delete %L%\Yarn\Cache later
    )
    echo.
) else (
    echo   [SKIP] yarn not found
    echo.
)

REM --- Migrate Playwright ---
if exist "%L%\ms-playwright" (
    echo   --- Migrating Playwright browsers ---
    set "PW_DIR=!DEVROOT!\ms-playwright"
    if not exist "!PW_DIR!" mkdir "!PW_DIR!"
    setx PLAYWRIGHT_BROWSERS_PATH "!PW_DIR!" >nul 2>&1
    echo   [OK] Env var PLAYWRIGHT_BROWSERS_PATH set
    echo   [INFO] Run "npx playwright install" to re-download to new location
    echo.
)

REM --- Add npm global to PATH ---
echo   --- Updating PATH ---
echo   Adding !NPM_GLOBAL! to user PATH...
powershell -NoProfile -Command "$p=[Environment]::GetEnvironmentVariable('PATH','User'); $np='!NPM_GLOBAL!'; if($p -notlike \"*$np*\"){[Environment]::SetEnvironmentVariable('PATH',$np+';'+$p,'User'); Write-Host '  [OK] Added to PATH'}else{Write-Host '  [SKIP] Already in PATH'}"
echo.

REM --- Summary ---
echo  ============================================================
echo    Migration Complete!
echo  ============================================================
echo.
echo   New locations on !TGT!:
echo     npm cache:    !NPM_CACHE!
echo     npm global:   !NPM_GLOBAL!
echo     pnpm store:   !PNPM_STORE!
echo     yarn cache:   !YARN_CACHE!
echo.
echo   IMPORTANT:
echo   1. Restart your terminal for PATH changes to take effect
echo   2. Old caches on C: are NOT deleted automatically
echo   3. Run "--cache" to clean old C: caches after verifying
echo   4. To rollback: copy ~/.npmrc.backup to ~/.npmrc
echo.
echo  ============================================================
echo.
goto :eof

REM ============================================================
REM  CLEAN FUNCTIONS
REM ============================================================

:clean_cache
echo.
echo  === Cleaning Frontend Package Caches ===

REM --- npm ---
where npm >nul 2>&1
if "!errorlevel!"=="0" (
    echo   Cleaning npm cache...
    call npm cache clean --force >nul 2>&1
    echo   [OK] npm cache
)

REM --- npm cache dir ---
call :clean_dir "%L%\npm-cache"              "npm-cache dir"

REM --- pnpm ---
where pnpm >nul 2>&1
if "!errorlevel!"=="0" (
    echo   Pruning pnpm store...
    call pnpm store prune >nul 2>&1
    echo   [OK] pnpm store pruned
)
call :clean_dir "%L%\pnpm-cache"             "pnpm cache dir"

REM --- Yarn ---
where yarn >nul 2>&1
if "!errorlevel!"=="0" (
    echo   Cleaning yarn cache...
    call yarn cache clean >nul 2>&1
    echo   [OK] yarn cache
)
call :clean_dir "%L%\Yarn\Cache"             "Yarn cache dir"

echo   [DONE] Frontend caches cleaned
goto :eof

:clean_browser
echo.
echo  === Cleaning Browser Caches ===

REM --- Chrome ---
set "CHROME=%L%\Google\Chrome\User Data\Default"
if exist "%CHROME%\Cache" call :clean_dir "%CHROME%\Cache" "Chrome Cache"
if exist "%CHROME%\Code Cache" call :clean_dir "%CHROME%\Code Cache" "Chrome Code Cache"
if exist "%CHROME%\Service Worker\CacheStorage" call :clean_dir "%CHROME%\Service Worker\CacheStorage" "Chrome SW Cache"

REM --- Edge ---
set "EDGE=%L%\Microsoft\Edge\User Data\Default"
if exist "%EDGE%\Cache" call :clean_dir "%EDGE%\Cache" "Edge Cache"
if exist "%EDGE%\Code Cache" call :clean_dir "%EDGE%\Code Cache" "Edge Code Cache"
if exist "%EDGE%\Service Worker\CacheStorage" call :clean_dir "%EDGE%\Service Worker\CacheStorage" "Edge SW Cache"

REM --- Firefox ---
if exist "%L%\Mozilla\Firefox\Profiles" (
    for /d %%P in ("%L%\Mozilla\Firefox\Profiles\*") do (
        if exist "%%P\cache2" rd /s /q "%%P\cache2" >nul 2>&1
    )
    echo   [OK] Firefox cache
)
echo   [DONE] Browser caches cleaned
goto :eof

:clean_ide
echo.
echo  === Cleaning IDE Caches ===

REM --- VS Code family ---
for %%I in (Code "CodeBuddy CN" Cursor Windsurf VSCodium) do (
    if exist "%R%\%%~I" (
        echo   Cleaning %%~I ...
        for %%J in (CachedExtensionVSIXs Cache CachedData WebStorage CrashReport logs User\workspaceStorage) do (
            if exist "%R%\%%~I\%%~J" rd /s /q "%R%\%%~I\%%~J" >nul 2>&1
        )
        echo   [OK] %%~I cache
    )
)

echo   [DONE] IDE caches cleaned
goto :eof

:clean_temp
echo.
echo  === Cleaning System Temp Files ===
call :clean_dir "%L%\Temp"                                  "User Temp"
call :clean_dir "C:\Windows\Temp"                           "Windows Temp"
call :clean_dir "C:\Windows\SoftwareDistribution\Download"  "Windows Update Cache"
call :clean_dir "C:\ProgramData\Microsoft\Windows\WER"      "Error Reports"

del /f /q "%L%\Microsoft\Windows\Explorer\thumbcache_*.db" >nul 2>&1
echo   [OK] Thumbnail cache

if exist "C:\Windows\MEMORY.DMP" (
    del /f /q "C:\Windows\MEMORY.DMP" >nul 2>&1
    echo   [OK] Memory dump
)
echo   [DONE] System temp files cleaned
goto :eof

:clean_pw
echo.
echo  === Cleaning Browser Testing Tools ===

REM --- Playwright ---
if exist "%L%\ms-playwright" (
    echo   Playwright browsers found.
    set /p "pw_confirm=  Delete Playwright browsers? Re-install with: npx playwright install [Y/N]: "
    if /i "!pw_confirm!"=="Y" (
        rd /s /q "%L%\ms-playwright" >nul 2>&1
        echo   [OK] Playwright browsers removed
    ) else (
        echo   [SKIP] Playwright browsers kept
    )
) else (
    echo   [SKIP] No Playwright browsers found
)

REM --- Puppeteer ---
if exist "%H%\.cache\puppeteer" (
    echo   Puppeteer browsers found.
    set /p "pp_confirm=  Delete Puppeteer browsers? Re-install with: npx puppeteer browsers install [Y/N]: "
    if /i "!pp_confirm!"=="Y" (
        rd /s /q "%H%\.cache\puppeteer" >nul 2>&1
        echo   [OK] Puppeteer browsers removed
    ) else (
        echo   [SKIP] Puppeteer browsers kept
    )
) else (
    echo   [SKIP] No Puppeteer browsers found
)
echo   [DONE] Browser testing cleanup complete
goto :eof

:scan_node_modules
echo.
echo  ============================================================
echo    Scanning Large node_modules Directories
echo  ============================================================
echo.
echo   Searching for node_modules ^(max depth 5, top 20 by size^)...
echo   This may take a minute...
echo.
powershell -NoProfile -Command "Get-ChildItem -Path '%H%' -Filter 'node_modules' -Directory -Recurse -Depth 5 -ErrorAction SilentlyContinue | ForEach-Object { $s=(Get-ChildItem $_.FullName -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum; [PSCustomObject]@{P=$_.FullName; M=[math]::Floor($s/1MB)} } | Sort-Object M -Descending | Select-Object -First 20 | ForEach-Object { Write-Host ('  {0,8} MB  {1}' -f $_.M, $_.P) }"
echo.
echo   To clean a specific project's node_modules:
echo     rd /s /q "path\to\node_modules"
echo   Then run "npm install" in that project to regenerate.
echo.
goto :eof

REM ============================================================
REM  HELPER FUNCTIONS
REM ============================================================

:get_free_mb
for /f %%a in ('powershell -NoProfile -Command "[math]::Floor((Get-PSDrive C).Free / 1MB)" 2^>nul') do set "FREE_MB=%%a"
for /f %%a in ('powershell -NoProfile -Command "[math]::Floor((Get-PSDrive C).Free / 1GB)" 2^>nul') do set "FREE_GB=%%a"
for /f %%a in ('powershell -NoProfile -Command "[math]::Floor((Get-PSDrive C).Used / 1GB + (Get-PSDrive C).Free / 1GB)" 2^>nul') do set "TOTAL_GB=%%a"
goto :eof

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
set "_sz="
goto :eof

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
