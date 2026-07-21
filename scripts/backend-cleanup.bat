@echo off
setlocal enabledelayedexpansion
title Backend Dev C Drive Cleanup v1.0

REM ============================================================
REM  Backend Developer C Drive Cleanup Tool v1.0
REM  Focused on: Java/Maven/Gradle, Docker, Go, Rust, .NET,
REM              Python, WSL, JetBrains, Databases temp
REM  Args: --scan / --all / --jvm / --docker / --dotnet / --python
REM        / --go / --rust / --wsl / --ide / --temp / --help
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
echo    Backend Dev C Drive Cleanup Tool v1.0
echo    For Java / Docker / Go / Rust / .NET / Python developers
echo  ============================================================
echo.

REM --- Get disk space before ---
call :get_free_mb
set "FREED_BEFORE=%FREE_MB%"

REM --- Process command line args ---
set "ARG=%~1"
if /i "%ARG%"=="--scan"   goto mode_scan
if /i "%ARG%"=="--all"    goto mode_all
if /i "%ARG%"=="--jvm"    goto mode_jvm
if /i "%ARG%"=="--docker" goto mode_docker
if /i "%ARG%"=="--dotnet" goto mode_dotnet
if /i "%ARG%"=="--python" goto mode_python
if /i "%ARG%"=="--go"     goto mode_go
if /i "%ARG%"=="--rust"   goto mode_rust
if /i "%ARG%"=="--wsl"    goto mode_wsl
if /i "%ARG%"=="--ide"    goto mode_ide
if /i "%ARG%"=="--temp"   goto mode_temp
if /i "%ARG%"=="--help"   goto show_help
if /i "%ARG%"=="-s"       goto mode_scan
if /i "%ARG%"=="-a"       goto mode_all
if /i "%ARG%"=="-h"       goto show_help

REM --- Interactive Menu ---
:menu
echo   Free space: !FREE_MB! MB  (!FREE_GB! GB)
echo.
echo   --- Backend Cleanup Categories ---
echo   [1] Scan only ^(no cleaning^)
echo   [2] Clean ALL ^(system temp + all backend caches^)
echo   [3] JVM ecosystem ^(Maven / Gradle / Kotlin^)
echo   [4] Docker / Containers
echo   [5] .NET ecosystem ^(NuGet^)
echo   [6] Python ecosystem ^(pip / conda^)
echo   [7] Go ecosystem ^(build cache / mod cache^)
echo   [8] Rust ecosystem ^(Cargo registry^)
echo   [9] JetBrains IDEs ^(IntelliJ / GoLand / PyCharm^)
echo   [A] WSL disk compress ^(needs admin^)
echo   [B] System temp files
echo   [C] Disable hibernation ^(saves GBs, needs admin^)
echo   [Q] Exit
echo.
set /p "choice=Enter choice: "

if /i "%choice%"=="1" goto mode_scan
if /i "%choice%"=="2" goto mode_all
if /i "%choice%"=="3" goto mode_jvm
if /i "%choice%"=="4" goto mode_docker
if /i "%choice%"=="5" goto mode_dotnet
if /i "%choice%"=="6" goto mode_python
if /i "%choice%"=="7" goto mode_go
if /i "%choice%"=="8" goto mode_rust
if /i "%choice%"=="9" goto mode_ide
if /i "%choice%"=="A" goto mode_wsl
if /i "%choice%"=="B" goto mode_temp
if /i "%choice%"=="C" goto disable_hibernation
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
call :clean_jvm
call :clean_docker
call :clean_dotnet
call :clean_python
call :clean_go
call :clean_rust
call :clean_ide
goto after

:mode_jvm
call :clean_jvm
goto after

:mode_docker
call :clean_docker
goto after

:mode_dotnet
call :clean_dotnet
goto after

:mode_python
call :clean_python
goto after

:mode_go
call :clean_go
goto after

:mode_rust
call :clean_rust
goto after

:mode_ide
call :clean_ide
goto after

:mode_wsl
echo.
echo  --- WSL Disk Compress ---
if "%ADMIN%"=="0" (
    echo   Need admin, elevating...
    powershell -Command "Start-Process cmd -ArgumentList '/c wsl --shutdown ^& echo Shutting down WSL... ^& timeout /t 3 >nul ^& echo Done. ^& pause' -Verb RunAs"
) else (
    echo   Shutting down WSL...
    call wsl --shutdown >nul 2>&1
    timeout /t 3 >nul
    echo   [OK] WSL shut down. Run Optimize-VHD manually to compress.
    echo   Or use: wsl --manage ^<distro^> --set-sparse true
)
goto after

:mode_temp
call :clean_temp
goto after

:disable_hibernation
echo.
echo  --- Disable Hibernation ---
if "%ADMIN%"=="0" (
    echo   Need admin, elevating...
    powershell -Command "Start-Process cmd -ArgumentList '/c powercfg /h off ^& echo Hibernation disabled. ^& pause' -Verb RunAs"
) else (
    call powercfg /h off
    echo   [OK] Hibernation disabled
)
goto after

:show_help
echo.
echo   Usage: backend-cleanup.bat [option]
echo.
echo   Options:
echo     --scan    Scan only, show what can be cleaned
echo     --all     Clean everything ^(system + all backend^)
echo     --jvm     Maven / Gradle / Kotlin caches
echo     --docker  Docker images / containers / volumes
echo     --dotnet  NuGet package cache
echo     --python  pip / conda cache
echo     --go      Go build cache + module cache
echo     --rust    Cargo registry cache
echo     --wsl     Compress WSL virtual disk
echo     --ide     JetBrains IDE caches
echo     --temp    System temp files only
echo     --help    Show this help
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
echo    Backend Dev Scan Results
echo  ============================================================

echo.
echo  --- Disk Space ---
call :get_free_mb
echo   C: Free: !FREE_MB! MB  ^(!FREE_GB! GB^)
echo   C: Total: !TOTAL_GB! GB

echo.
echo  --- JVM Ecosystem ---
call :show_size "%H%\.m2\repository"                    "Maven repo"
call :show_size "%H%\.gradle\caches"                    "Gradle caches"
call :show_size "%H%\.gradle\wrapper\dists"             "Gradle wrapper dists"
call :show_size "%H%\.konan"                            "Kotlin/Native cache"
call :show_size "%H%\.kotlin"                           "Kotlin cache"

echo.
echo  --- Docker / Containers ---
call :show_size "%L%\Docker"                            "Docker data"
call :show_size "%L%\Docker\wsl"                        "Docker WSL data"

echo.
echo  --- .NET Ecosystem ---
call :show_size "%H%\.nuget\packages"                   "NuGet packages"
call :show_size "%L%\NuGet\v3-cache"                    "NuGet v3 cache"

echo.
echo  --- Python Ecosystem ---
call :show_size "%L%\pip\Cache"                         "pip cache"
call :show_size "%H%\.conda"                            "conda cache"
call :show_size "%H%\.cache\pip"                        "pip alt cache"

echo.
echo  --- Go Ecosystem ---
call :show_size "%L%\go-build"                          "Go build cache"
call :show_size "%H%\go\pkg\mod"                        "Go module cache"

echo.
echo  --- Rust Ecosystem ---
call :show_size "%H%\.cargo\registry\cache"             "Cargo cache"
call :show_size "%H%\.cargo\registry\src"               "Cargo src"

echo.
echo  --- IDE Caches ---
call :show_size "%L%\JetBrains"                         "JetBrains IDEs"

echo.
echo  --- System Temp ---
call :show_size "%L%\Temp"                              "User Temp"
call :show_size "C:\Windows\Temp"                       "Windows Temp"
call :show_size "C:\Windows\SoftwareDistribution\Download" "Windows Update Cache"

echo.
echo  --- WSL ---
call :show_size "%L%\Packages\CanonicalGroupLimited.UbuntuonWindows_79rhkp1fndgsc" "Ubuntu WSL"
call :show_size "%L%\Packages\CanonicalGroupLimited.Ubuntu_79rhkp1fndgsc"          "Ubuntu WSL v2"

echo.
echo  --- Hibernation ---
if exist "C:\hiberfil.sys" (
    for %%F in ("C:\hiberfil.sys") do echo   hiberfil.sys: %%~zF bytes
) else (
    echo   hiberfil.sys: not found
)

echo.
echo  ============================================================
echo    Run "backend-cleanup.bat --all" to clean everything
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

del /f /q "%L%\Microsoft\Windows\Explorer\thumbcache_*.db" >nul 2>&1
echo   [OK] Thumbnail cache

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

:clean_jvm
echo.
echo  === Cleaning JVM Ecosystem ===

REM --- Maven ---
if exist "%H%\.m2\repository" (
    echo   Cleaning Maven repo ^(re-downloads on next build^)...
    rd /s /q "%H%\.m2\repository" >nul 2>&1
    echo   [OK] Maven .m2/repository
)

REM --- Gradle caches ---
call :clean_dir "%H%\.gradle\caches"             "Gradle caches"

REM --- Gradle wrapper dists ---
call :clean_dir "%H%\.gradle\wrapper\dists"      "Gradle wrapper dists"

REM --- Kotlin/Native cache ---
call :clean_dir "%H%\.konan"                     "Kotlin/Native cache"

REM --- Kotlin daemon cache ---
call :clean_dir "%H%\.kotlin"                    "Kotlin cache"

echo   [DONE] JVM ecosystem cleaned
goto :eof

:clean_docker
echo.
echo  === Cleaning Docker / Containers ===

where docker >nul 2>&1
if "!errorlevel!"=="0" (
    echo   Pruning Docker system ^(needs Docker Desktop running^)...
    echo.
    echo   --- Docker disk usage before ---
    call docker system df 2>nul
    echo.
    call docker system prune -a --volumes -f >nul 2>&1
    call docker builder prune -a -f >nul 2>&1
    echo   [OK] Docker pruned ^(images, containers, volumes, build cache^)
    echo.
    echo   --- Docker disk usage after ---
    call docker system df 2>nul
) else (
    echo   [SKIP] Docker not installed or not in PATH
    echo   You can manually clean: %L%\Docker
)

echo   [DONE] Docker cleanup complete
goto :eof

:clean_dotnet
echo.
echo  === Cleaning .NET Ecosystem ===

where dotnet >nul 2>&1
if "!errorlevel!"=="0" (
    echo   Clearing NuGet HTTP cache...
    call dotnet nuget locals http-cache --clear >nul 2>&1
    echo   [OK] NuGet HTTP cache
    echo   Clearing NuGet global packages...
    call dotnet nuget locals global-packages --clear >nul 2>&1
    echo   [OK] NuGet global packages
    echo   Clearing NuGet temp cache...
    call dotnet nuget locals temp --clear >nul 2>&1
    echo   [OK] NuGet temp cache
)

call :clean_dir "%H%\.nuget\packages"             "NuGet .nuget/packages"
call :clean_dir "%L%\NuGet\v3-cache"              "NuGet v3-cache"
call :clean_dir "%L%\NuGet\plugins-cache"         "NuGet plugins-cache"

echo   [DONE] .NET ecosystem cleaned
goto :eof

:clean_python
echo.
echo  === Cleaning Python Ecosystem ===

REM --- pip ---
where pip >nul 2>&1
if "!errorlevel!"=="0" (
    call pip cache purge >nul 2>&1
    echo   [OK] pip cache purged
)
call :clean_dir "%L%\pip\Cache"                   "pip cache dir"
call :clean_dir "%H%\.cache\pip"                  "pip alt cache"

REM --- conda ---
where conda >nul 2>&1
if "!errorlevel!"=="0" (
    echo   Cleaning conda cache ^(keeps environments^)...
    call conda clean --all -y >nul 2>&1
    echo   [OK] conda cache cleaned
) else (
    call :clean_dir "%H%\.conda\pkgs"             "conda packages cache"
)

echo   [DONE] Python ecosystem cleaned
goto :eof

:clean_go
echo.
echo  === Cleaning Go Ecosystem ===

where go >nul 2>&1
if "!errorlevel!"=="0" (
    echo   Cleaning Go build cache...
    call go clean -cache >nul 2>&1
    echo   [OK] Go build cache
    echo   Cleaning Go module cache ^(re-downloads on next build^)...
    call go clean -modcache >nul 2>&1
    echo   [OK] Go module cache
    echo   Cleaning Go test cache...
    call go clean -testcache >nul 2>&1
    echo   [OK] Go test cache
) else (
    call :clean_dir "%L%\go-build"                "Go build cache"
    call :clean_dir "%H%\go\pkg\mod"              "Go module cache"
)

echo   [DONE] Go ecosystem cleaned
goto :eof

:clean_rust
echo.
echo  === Cleaning Rust Ecosystem ===

call :clean_dir "%H%\.cargo\registry\cache"       "Cargo registry cache"
call :clean_dir "%H%\.cargo\registry\src"         "Cargo registry src"

where cargo >nul 2>&1
if "!errorlevel!"=="0" (
    echo   Cleaning Cargo build artifacts in ~/.cargo...
    call cargo cache -a >nul 2>&1
    if "!errorlevel!"=="0" echo   [OK] cargo cache cleaned
)

echo   [DONE] Rust ecosystem cleaned
goto :eof

:clean_ide
echo.
echo  === Cleaning IDE Caches ===

REM --- JetBrains family ---
if exist "%L%\JetBrains" (
    echo   Cleaning JetBrains caches ^(IntelliJ / GoLand / PyCharm / Rider^)...
    for /d %%P in ("%L%\JetBrains\*") do (
        for %%J in (caches index log system tmp) do (
            if exist "%%P\%%~J" rd /s /q "%%P\%%~J" >nul 2>&1
        )
    )
    echo   [OK] JetBrains caches cleaned
)

REM --- Eclipse ---
call :clean_dir "%H%\.eclipse\jdt"                "Eclipse JDT cache"

REM --- VS Code family ---
for %%I in (Code "CodeBuddy CN" Cursor Windsurf VSCodium) do (
    if exist "%R%\%%~I" (
        for %%J in (CachedExtensionVSIXs Cache CachedData WebStorage CrashReport logs) do (
            if exist "%R%\%%~I\%%~J" rd /s /q "%R%\%%~I\%%~J" >nul 2>&1
        )
        echo   [OK] %%~I cache
    )
)

echo   [DONE] IDE caches cleaned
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
