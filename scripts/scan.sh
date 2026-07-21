#!/usr/bin/env bash
# C Drive Cleanup Scanner
# Scans Windows C drive for safe-to-clean items across user profiles
# Usage: bash scan.sh

set +e

echo "=========================================="
echo "  C Drive Cleanup Scanner"
echo "=========================================="
echo ""

# --- Disk Space ---
echo "=== DISK SPACE ==="
df -h /c/ 2>/dev/null | tail -1
echo ""

# --- User Home ---
USER_HOME="/c/Users/$USERNAME"
[ -z "$USERNAME" ] && USER_HOME="$HOME"
# Convert Windows path to Git Bash path
WIN_USER=$(basename "$USER_HOME")
echo "User: $WIN_USER"
echo ""

# --- System Temp Files ---
echo "=== SYSTEM TEMP FILES ==="
echo -n "User Temp: "; du -sh "$USER_HOME/AppData/Local/Temp" 2>/dev/null | cut -f1
echo -n "Windows Temp: "; du -sh /c/Windows/Temp 2>/dev/null | cut -f1
echo -n "Win Update Cache: "; du -sh /c/Windows/SoftwareDistribution/Download 2>/dev/null | cut -f1
echo -n "Windows Panther: "; du -sh /c/Windows/Panther 2>/dev/null | cut -f1
echo -n "Prefetch: "; du -sh /c/Windows/Prefetch 2>/dev/null | cut -f1
echo -n "Error Reports: "; du -sh /c/ProgramData/Microsoft/Windows/WER 2>/dev/null | cut -f1
echo -n "Memory Dump: "; ls -lh /c/Windows/MEMORY.DMP 2>/dev/null | awk '{print $5}'
echo -n "Minidump: "; du -sh /c/Windows/Minidump 2>/dev/null | cut -f1
echo ""

# --- Hibernation ---
echo "=== HIBERNATION ==="
echo -n "hiberfil.sys: "; ls -lh /c/hiberfil.sys 2>/dev/null | awk '{print $5}' || echo "not found"
echo ""

# --- Browser Caches ---
echo "=== BROWSER CACHES ==="
for browser in Google Chrome "Microsoft/Edge" Mozilla; do
    browser_name=$(echo "$browser" | rev | cut -d/ -f1 | rev)
    cache_path="$USER_HOME/AppData/Local/$browser/User Data"
    [ "$browser_name" = "Firefox" ] || [ "$browser_name" = "Mozilla" ] && cache_path="$USER_HOME/AppData/Local/Mozilla/Firefox/Profiles"
    if [ -d "$cache_path" ]; then
        echo -n "$browser_name: "; du -sh "$cache_path" 2>/dev/null | cut -f1
    fi
done
echo ""

# --- Package Manager Caches ---
echo "=== PACKAGE MANAGER CACHES ==="
echo -n "npm-cache: "; du -sh "$USER_HOME/AppData/Local/npm-cache" 2>/dev/null | cut -f1
echo -n "npm-cache (Roaming): "; du -sh "$USER_HOME/AppData/Roaming/npm-cache" 2>/dev/null | cut -f1
echo -n "pnpm store: "; du -sh "$USER_HOME/AppData/Local/pnpm" 2>/dev/null | cut -f1
echo -n "yarn cache: "; du -sh "$USER_HOME/AppData/Local/Yarn" 2>/dev/null | cut -f1
echo -n "NuGet: "; du -sh "$USER_HOME/AppData/Local/NuGet" 2>/dev/null | cut -f1
echo -n "pip cache: "; du -sh "$USER_HOME/AppData/Local/pip" 2>/dev/null | cut -f1
echo -n "Gradle: "; du -sh "$USER_HOME/.gradle" 2>/dev/null | cut -f1
echo -n "Maven: "; du -sh "$USER_HOME/.m2" 2>/dev/null | cut -f1
echo -n "Go cache: "; du -sh "$USER_HOME/AppData/Local/go-build" 2>/dev/null | cut -f1
echo -n "Cargo cache: "; du -sh "$USER_HOME/.cargo" 2>/dev/null | cut -f1
echo ""

# --- IDE Caches ---
echo "=== IDE CACHES ==="
echo -n "VS Code: "; du -sh "$USER_HOME/AppData/Roaming/Code" 2>/dev/null | cut -f1
echo -n "VS Code Cache (Local): "; du -sh "$USER_HOME/AppData/Local/Programs/Microsoft VS Code" 2>/dev/null | cut -f1
echo -n "CodeBuddy: "; du -sh "$USER_HOME/AppData/Roaming/CodeBuddy CN" 2>/dev/null | cut -f1
echo -n "IntelliJ: "; du -sh "$USER_HOME/AppData/Local/JetBrains" 2>/dev/null | cut -f1
echo -n "Android Studio: "; du -sh "$USER_HOME/AppData/Local/Google/AndroidStudio" 2>/dev/null | cut -f1
echo -n "Eclipse: "; du -sh "$USER_HOME/.eclipse" 2>/dev/null | cut -f1
echo ""

# --- Application Caches ---
echo "=== APPLICATION CACHES ==="
echo -n "WeChat (xwechat): "; du -sh "$USER_HOME/AppData/Roaming/Tencent/xwechat" 2>/dev/null | cut -f1
echo -n "WeCom (WXWork): "; du -sh "$USER_HOME/AppData/Roaming/Tencent/WXWork" 2>/dev/null | cut -f1
echo -n "Tencent Meeting: "; du -sh "$USER_HOME/AppData/Roaming/Tencent/WeMeet" 2>/dev/null | cut -f1
echo -n "QQ: "; du -sh "$USER_HOME/AppData/Roaming/Tencent/QQ" 2>/dev/null | cut -f1
echo -n "QQ Music: "; du -sh "$USER_HOME/AppData/Roaming/Tencent/QQMusic" 2>/dev/null | cut -f1
echo -n "WPS: "; du -sh "$USER_HOME/AppData/Roaming/kingsoft" 2>/dev/null | cut -f1
echo -n "DingTalk: "; du -sh "$USER_HOME/AppData/Roaming/DingTalk" 2>/dev/null | cut -f1
echo ""

# --- Docker / Container ---
echo "=== DOCKER / CONTAINER ==="
echo -n "Docker: "; du -sh "$USER_HOME/AppData/Local/Docker" 2>/dev/null | cut -f1
echo -n "WSL data: "; du -sh "$USER_HOME/AppData/Local/Packages" 2>/dev/null | cut -f1
echo ""

# --- System Component Store ---
echo "=== SYSTEM COMPONENTS ==="
echo -n "WinSxS: "; du -sh /c/Windows/WinSxS 2>/dev/null | cut -f1
echo -n "Windows Installer: "; du -sh /c/Windows/Installer 2>/dev/null | cut -f1
echo ""

# --- Other Drives ---
echo "=== OTHER DRIVES ==="
for drive in d e f; do
    if [ -d "/$drive" ]; then
        echo -n "${drive^^}: "; df -h "/$drive/" 2>/dev/null | tail -1 | awk '{print $2 " total, " $4 " free"}'
    fi
done
echo ""

# --- Top Directories ---
echo "=== TOP 10 LARGEST DIRS IN USER HOME ==="
du -sh "$USER_HOME"/*/ 2>/dev/null | sort -rh | head -10
echo ""

echo "=========================================="
echo "  Scan Complete"
echo "=========================================="
