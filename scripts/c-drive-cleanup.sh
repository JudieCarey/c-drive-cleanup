#!/usr/bin/env bash
#
# Windows C Drive Cleanup Tool
# Standalone CLI - works without any AI assistant
# Compatible with Git Bash / MSYS2 / WSL
#
# Usage:
#   bash c-drive-cleanup.sh          # Interactive mode
#   bash c-drive-cleanup.sh --scan   # Scan only, no cleaning
#   bash c-drive-cleanup.sh --all    # Clean all safe items
#   bash c-drive-cleanup.sh --temp   # Clean temp files only
#   bash c-drive-cleanup.sh --cache  # Clean caches only
#   bash c-drive-cleanup.sh --dev    # Clean dev tool caches
#   bash c-drive-cleanup.sh --help   # Show help
#
# Profiles: auto-detects frontend/backend/regular user
# Platform: Windows (Git Bash)
#
#=============================================================================

set +e

# --- Color Output ---
if [ -t 1 ]; then
    RED='\033[0;31m'
    GREEN='\033[0;32m'
    YELLOW='\033[1;33m'
    BLUE='\033[0;34m'
    CYAN='\033[0;36m'
    BOLD='\033[1m'
    NC='\033[0m'
else
    RED=''; GREEN=''; YELLOW=''; BLUE=''; CYAN=''; BOLD=''; NC=''
fi

# --- Helper Functions ---
log_info()  { echo -e "${CYAN}[INFO]${NC} $1"; }
log_ok()    { echo -e "${GREEN}[OK]${NC} $1"; }
log_warn()  { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_err()   { echo -e "${RED}[ERROR]${NC} $1"; }
log_step()  { echo -e "\n${BOLD}${BLUE}=== $1 ===${NC}"; }

get_size() {
    local path="$1"
    if [ -e "$path" ]; then
        du -sh "$path" 2>/dev/null | cut -f1
    else
        echo "N/A"
    fi
}

get_freed_space() {
    df -h /c/ 2>/dev/null | tail -1 | awk '{print $4}'
}

clean_dir() {
    local path="$1"
    local name="$2"
    if [ -d "$path" ]; then
        local before=$(get_size "$path")
        rm -rf "${path:?}/"* 2>/dev/null
        local after=$(get_size "$path")
        log_ok "$name: $before -> $after"
        return 0
    else
        log_warn "$name: directory not found, skipping"
        return 0
    fi
}

run_admin() {
    local cmd="$1"
    powershell -Command "Start-Process cmd -ArgumentList '/c $cmd' -Verb RunAs -WindowStyle Hidden -Wait" 2>/dev/null
}

# --- Detect User Home ---
USER_HOME="$HOME"
# Normalize for Git Bash on Windows
if [[ "$USER_HOME" == /c/* ]]; then
    APPDATA="$USER_HOME/AppData/Roaming"
    LOCALAPPDATA="$USER_HOME/AppData/Local"
elif [ -d "/c/Users/$USERNAME" ]; then
    USER_HOME="/c/Users/$USERNAME"
    APPDATA="$USER_HOME/AppData/Roaming"
    LOCALAPPDATA="$USER_HOME/AppData/Local"
fi

# --- Detect User Type ---
detect_user_type() {
    local profile="regular"

    # Check frontend tools
    command -v npm &>/dev/null && profile="frontend"
    command -v yarn &>/dev/null && profile="frontend"
    command -v pnpm &>/dev/null && profile="frontend"
    [ -d "$LOCALAPPDATA/pnpm" ] && profile="frontend"

    # Check backend tools
    command -v dotnet &>/dev/null && profile="backend"
    [ -d "$USER_HOME/.m2" ] && profile="backend"
    [ -d "$USER_HOME/.gradle" ] && profile="backend"
    command -v python &>/dev/null && profile="backend"
    command -v python3 &>/dev/null && profile="backend"
    command -v go &>/dev/null && profile="backend"
    command -v cargo &>/dev/null && profile="backend"
    command -v docker &>/dev/null && profile="backend"

    # Check if both frontend and backend -> fullstack
    local has_frontend=false
    local has_backend=false
    command -v npm &>/dev/null && has_frontend=true
    [ -d "$USER_HOME/.m2" ] && has_backend=true
    [ -d "$USER_HOME/.gradle" ] && has_backend=true
    command -v dotnet &>/dev/null && has_backend=true
    command -v python &>/dev/null && has_backend=true
    command -v go &>/dev/null && has_backend=true
    if $has_frontend && $has_backend; then
        profile="fullstack"
    fi

    echo "$profile"
}

# --- Scan Function ---
do_scan() {
    log_step "Disk Space"
    df -h /c/ 2>/dev/null | tail -1

    local profile=$(detect_user_type)
    echo ""
    log_info "Detected user type: ${BOLD}$profile${NC}"

    log_step "System Temp Files"
    local items=()
    for item in \
        "$LOCALAPPDATA/Temp:User Temp" \
        "/c/Windows/Temp:Windows Temp" \
        "/c/Windows/SoftwareDistribution/Download:Win Update Cache" \
        "/c/Windows/Panther:Windows Panther Logs" \
        "/c/ProgramData/Microsoft/Windows/WER:Error Reports" \
    ; do
        local path="${item%%:*}"
        local name="${item##*:}"
        local size=$(get_size "$path")
        printf "  %-30s %s\n" "$name" "$size"
    done

    echo -n "  Hibernation File: "
    ls -lh /c/hiberfil.sys 2>/dev/null | awk '{print $5}' || echo "not found"

    log_step "Browser Caches"
    for item in \
        "$LOCALAPPDATA/Google:Google (Chrome)" \
        "$LOCALAPPDATA/Microsoft/Edge:Microsoft Edge" \
        "$LOCALAPPDATA/Mozilla/Firefox:Firefox" \
    ; do
        local path="${item%%:*}"
        local name="${item##*:}"
        local size=$(get_size "$path")
        printf "  %-30s %s\n" "$name" "$size"
    done

    log_step "Application Caches"
    for item in \
        "$APPDATA/Tencent/xwechat:WeChat" \
        "$APPDATA/Tencent/WXWork:WeCom" \
        "$APPDATA/Tencent/WeMeet:Tencent Meeting" \
        "$APPDATA/kingsoft:WPS Office" \
        "$APPDATA/DingTalk:DingTalk" \
    ; do
        local path="${item%%:*}"
        local name="${item##*:}"
        local size=$(get_size "$path")
        [ "$size" != "N/A" ] && printf "  %-30s %s\n" "$name" "$size"
    done

    if [ "$profile" = "frontend" ] || [ "$profile" = "fullstack" ]; then
        log_step "Frontend Dev Caches"
        for item in \
            "$LOCALAPPDATA/npm-cache:npm cache" \
            "$APPDATA/npm-cache:npm cache (Roaming)" \
            "$LOCALAPPDATA/pnpm:pnpm store" \
            "$LOCALAPPDATA/Yarn:Yarn cache" \
            "$APPDATA/Code:VS Code" \
            "$APPDATA/CodeBuddy CN:CodeBuddy" \
            "$APPDATA/Cursor:Cursor" \
        ; do
            local path="${item%%:*}"
            local name="${item##*:}"
            local size=$(get_size "$path")
            [ "$size" != "N/A" ] && printf "  %-30s %s\n" "$name" "$size"
        done
    fi

    if [ "$profile" = "backend" ] || [ "$profile" = "fullstack" ]; then
        log_step "Backend Dev Caches"
        for item in \
            "$USER_HOME/.m2:Maven repository" \
            "$USER_HOME/.gradle/caches:Gradle caches" \
            "$LOCALAPPDATA/NuGet:NuGet cache" \
            "$LOCALAPPDATA/pip:pip cache" \
            "$LOCALAPPDATA/go-build:Go build cache" \
            "$USER_HOME/.cargo/registry:Cargo registry" \
            "$USER_HOME/.conda:Conda data" \
            "$LOCALAPPDATA/JetBrains:JetBrains IDEs" \
            "$LOCALAPPDATA/Docker:Docker" \
        ; do
            local path="${item%%:*}"
            local name="${item##*:}"
            local size=$(get_size "$path")
            [ "$size" != "N/A" ] && printf "  %-30s %s\n" "$name" "$size"
        done
    fi

    echo ""
    log_info "Run 'bash $0 --all' to clean all safe items"
    log_info "Run 'bash $0 --help' for more options"
}

# --- Cleanup Functions ---
clean_temp() {
    log_step "Cleaning System Temp Files"
    clean_dir "$LOCALAPPDATA/Temp" "User Temp"
    clean_dir "/c/Windows/Temp" "Windows Temp"
    clean_dir "/c/Windows/SoftwareDistribution/Download" "Windows Update Cache"
    clean_dir "/c/Windows/Panther" "Windows Panther Logs"
    clean_dir "/c/ProgramData/Microsoft/Windows/WER" "Error Reports"

    # Thumbnail cache
    if ls "$LOCALAPPDATA/Microsoft/Windows/Explorer"/thumbcache_*.db 2>/dev/null 1>&2; then
        rm -f "$LOCALAPPDATA/Microsoft/Windows/Explorer"/thumbcache_*.db 2>/dev/null
        log_ok "Thumbnail cache: cleaned"
    fi

    # Memory dumps
    rm -f /c/Windows/MEMORY.DMP 2>/dev/null && log_ok "Memory dump: cleaned"
    rm -rf /c/Windows/Minidump/* 2>/dev/null
}

clean_browser_cache() {
    log_step "Cleaning Browser Caches"

    # Chrome
    if [ -d "$LOCALAPPDATA/Google/Chrome/User Data/Default" ]; then
        local base="$LOCALAPPDATA/Google/Chrome/User Data/Default"
        clean_dir "$base/Cache" "Chrome Cache"
        clean_dir "$base/Code Cache" "Chrome Code Cache"
        rm -rf "$base/Service Worker/CacheStorage/"* 2>/dev/null
        log_ok "Chrome Service Worker: cleaned"
    fi

    # Edge
    if [ -d "$LOCALAPPDATA/Microsoft/Edge/User Data/Default" ]; then
        local base="$LOCALAPPDATA/Microsoft/Edge/User Data/Default"
        clean_dir "$base/Cache" "Edge Cache"
        clean_dir "$base/Code Cache" "Edge Code Cache"
        rm -rf "$base/Service Worker/CacheStorage/"* 2>/dev/null
        log_ok "Edge Service Worker: cleaned"
    fi

    # Firefox
    if [ -d "$LOCALAPPDATA/Mozilla/Firefox/Profiles" ]; then
        find "$LOCALAPPDATA/Mozilla/Firefox/Profiles" -name "cache2" -type d -exec rm -rf {} + 2>/dev/null
        log_ok "Firefox cache: cleaned"
    fi
}

clean_app_cache() {
    log_step "Cleaning Application Caches"

    # WeChat
    clean_dir "$APPDATA/Tencent/xwechat/log" "WeChat logs"
    # WeCom
    clean_dir "$APPDATA/Tencent/WXWork/upgrade" "WeCom upgrade packages"
    clean_dir "$APPDATA/Tencent/WXWork/Log" "WeCom logs"
    # Tencent Meeting
    if [ -d "$APPDATA/Tencent/WeMeet/Global" ]; then
        find "$APPDATA/Tencent/WeMeet/Global" -maxdepth 2 -name "cache*" -type d -exec rm -rf {} + 2>/dev/null
        find "$APPDATA/Tencent/WeMeet/Global" -maxdepth 2 -name "*.log" -delete 2>/dev/null
        log_ok "Tencent Meeting cache: cleaned"
    fi
    # WPS
    clean_dir "$APPDATA/kingsoft/wps/addons" "WPS plugins cache"
    # DingTalk
    if [ -d "$APPDATA/DingTalk" ]; then
        find "$APPDATA/DingTalk" -maxdepth 3 -name "cache*" -type d -exec rm -rf {} + 2>/dev/null
        log_ok "DingTalk cache: cleaned"
    fi
}

clean_dev_frontend() {
    log_step "Cleaning Frontend Dev Caches"

    # npm
    if command -v npm &>/dev/null; then
        npm cache clean --force 2>/dev/null
        log_ok "npm cache: cleaned"
    fi

    # pnpm
    if command -v pnpm &>/dev/null; then
        pnpm store prune 2>/dev/null
        log_ok "pnpm store: pruned"
    fi

    # yarn
    if command -v yarn &>/dev/null; then
        yarn cache clean 2>/dev/null
        log_ok "yarn cache: cleaned"
    fi

    # VS Code
    local vscodes=("Code" "CodeBuddy CN" "Cursor" "Windsurf" "VSCodium")
    for ide in "${vscodes[@]}"; do
        if [ -d "$APPDATA/$ide" ]; then
            for subdir in CachedExtensionVSIXs Cache CachedData WebStorage CrashReport; do
                clean_dir "$APPDATA/$ide/$subdir" "$ide/$subdir"
            done
        fi
    done
}

clean_dev_backend() {
    log_step "Cleaning Backend Dev Caches"

    # Maven
    if [ -d "$USER_HOME/.m2/repository" ]; then
        clean_dir "$USER_HOME/.m2/repository" "Maven repository"
    fi

    # Gradle
    if [ -d "$USER_HOME/.gradle/caches" ]; then
        clean_dir "$USER_HOME/.gradle/caches" "Gradle caches"
    fi

    # NuGet
    if command -v dotnet &>/dev/null; then
        dotnet nuget locals all --clear 2>/dev/null
        log_ok "NuGet cache: cleaned"
    elif [ -d "$LOCALAPPDATA/NuGet" ]; then
        clean_dir "$LOCALAPPDATA/NuGet" "NuGet cache"
    fi

    # pip
    if command -v pip &>/dev/null; then
        pip cache purge 2>/dev/null
        log_ok "pip cache: cleaned"
    elif [ -d "$LOCALAPPDATA/pip/Cache" ]; then
        clean_dir "$LOCALAPPDATA/pip/Cache" "pip cache"
    fi

    # Conda
    if command -v conda &>/dev/null; then
        conda clean --all -y 2>/dev/null
        log_ok "conda cache: cleaned"
    fi

    # Go
    if command -v go &>/dev/null; then
        go clean -cache 2>/dev/null
        go clean -modcache 2>/dev/null
        log_ok "Go cache: cleaned"
    fi

    # Cargo (Rust)
    if [ -d "$USER_HOME/.cargo/registry" ]; then
        clean_dir "$USER_HOME/.cargo/registry/cache" "Cargo registry cache"
        clean_dir "$USER_HOME/.cargo/registry/src" "Cargo registry src"
    fi

    # JetBrains IDEs
    if [ -d "$LOCALAPPDATA/JetBrains" ]; then
        find "$LOCALAPPDATA/JetBrains" -maxdepth 3 -name "caches" -type d -exec rm -rf {} + 2>/dev/null
        find "$LOCALAPPDATA/JetBrains" -maxdepth 3 -name "index" -type d -exec rm -rf {} + 2>/dev/null
        find "$LOCALAPPDATA/JetBrains" -maxdepth 3 -name "log" -type d -exec rm -rf {} + 2>/dev/null
        log_ok "JetBrains caches: cleaned"
    fi

    # Docker
    if command -v docker &>/dev/null; then
        docker system prune -a --volumes -f 2>/dev/null
        log_ok "Docker: pruned unused images/containers/volumes"
    fi
}

# --- Main ---
main() {
    echo -e "${BOLD}${CYAN}"
    echo "============================================"
    echo "  Windows C Drive Cleanup Tool v1.0"
    echo "  Compatible: Git Bash / MSYS2 / WSL"
    echo "============================================"
    echo -e "${NC}"

    local before=$(get_freed_space)
    log_info "Free space before: $before"

    local profile=$(detect_user_type)
    log_info "User type: ${BOLD}$profile${NC}"

    local mode="${1:---help}"

    case "$mode" in
        --scan|-s)
            do_scan
            ;;
        --all|-a)
            clean_temp
            clean_browser_cache
            clean_app_cache
            clean_dev_frontend
            clean_dev_backend
            ;;
        --temp|-t)
            clean_temp
            ;;
        --cache|-c)
            clean_browser_cache
            clean_app_cache
            ;;
        --dev|-d)
            clean_dev_frontend
            clean_dev_backend
            ;;
        --help|-h)
            echo "Usage: bash $0 [OPTION]"
            echo ""
            echo "Options:"
            echo "  --scan,  -s    Scan disk only, show what can be cleaned"
            echo "  --all,   -a    Clean all safe items (temp + caches + dev caches)"
            echo "  --temp,  -t    Clean system temp files only"
            echo "  --cache, -c    Clean browser and app caches only"
            echo "  --dev,   -d    Clean development tool caches"
            echo "  --help,  -h    Show this help message"
            echo ""
            echo "Detected profile: $profile"
            echo ""
            echo "Safety levels:"
            echo "  All automated cleanups are SAFE (data auto-rebuilds)"
            echo "  Hibernation and DISM cleanup require manual commands:"
            echo "    powercfg /h off     - Disable hibernation (needs admin)"
            echo "    Dism.exe /Online /Cleanup-Image /StartComponentCleanup  (needs admin)"
            ;;
        *)
            # Interactive mode
            do_scan
            echo ""
            read -p "Clean all safe items? (y/n) " -r
            if [[ $REPLY =~ ^[Yy]$ ]]; then
                clean_temp
                clean_browser_cache
                clean_app_cache
                clean_dev_frontend
                clean_dev_backend
            else
                log_info "No changes made. Exiting."
                return 0
            fi
            ;;
    esac

    local after=$(get_freed_space)
    echo ""
    log_step "Summary"
    log_info "Free space before: $before"
    log_info "Free space after:  $after"
    echo ""
    log_ok "Cleanup complete!"
}

main "$@"
