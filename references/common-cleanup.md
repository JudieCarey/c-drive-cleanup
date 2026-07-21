# Common Cleanup Items (All Users)

These items are safe to clean for any Windows user, regardless of role.

## 1. System Temporary Files

### User Temp Folder
- **Path**: `C:\Users\<user>\AppData\Local\Temp`
- **Safety**: SAFE
- **Command**:
  ```bash
  rm -rf "$USER_HOME/AppData/Local/Temp"/* 2>/dev/null
  ```

### Windows Temp Folder
- **Path**: `C:\Windows\Temp`
- **Safety**: SAFE (may need admin)
- **Command**:
  ```bash
  rm -rf /c/Windows/Temp/* 2>/dev/null
  ```

### Windows Update Download Cache
- **Path**: `C:\Windows\SoftwareDistribution\Download`
- **Safety**: SAFE (stops wuauserv first for best results)
- **Command**:
  ```bash
  rm -rf /c/Windows/SoftwareDistribution/Download/* 2>/dev/null
  ```

### Windows Upgrade Logs (Panther)
- **Path**: `C:\Windows\Panther`
- **Safety**: SAFE (old upgrade logs, not needed after successful upgrade)
- **Command**:
  ```bash
  rm -rf /c/Windows/Panther/* 2>/dev/null
  ```

## 2. Browser Caches

### Google Chrome
- **Paths**:
  - `C:\Users\<user>\AppData\Local\Google\Chrome\User Data\Default\Cache`
  - `C:\Users\<user>\AppData\Local\Google\Chrome\User Data\Default\Code Cache`
  - `C:\Users\<user>\AppData\Local\Google\Chrome\User Data\Default\Service Worker\CacheStorage`
- **Safety**: SAFE (browser rebuilds cache automatically, won't lose bookmarks/passwords/history)
- **Command**:
  ```bash
  rm -rf "$USER_HOME/AppData/Local/Google/Chrome/User Data/Default/Cache/"* 2>/dev/null
  rm -rf "$USER_HOME/AppData/Local/Google/Chrome/User Data/Default/Code Cache/"* 2>/dev/null
  rm -rf "$USER_HOME/AppData/Local/Google/Chrome/User Data/Default/Service Worker/CacheStorage/"* 2>/dev/null
  ```

### Microsoft Edge
- **Paths**: Same structure as Chrome, under `Microsoft\Edge\User Data\Default`
- **Safety**: SAFE
- **Command**: Same pattern, replace `Google/Chrome` with `Microsoft/Edge`

### Firefox
- **Path**: `C:\Users\<user>\AppData\Local\Mozilla\Firefox\Profiles\<profile>\cache2`
- **Safety**: SAFE
- **Command**:
  ```bash
  find "$USER_HOME/AppData/Local/Mozilla/Firefox/Profiles" -name "cache2" -type d -exec rm -rf {} + 2>/dev/null
  ```

## 3. Windows Caches

### Thumbnail Cache
- **Path**: `C:\Users\<user>\AppData\Local\Microsoft\Windows\Explorer\thumbcache_*.db`
- **Safety**: SAFE (rebuilt automatically)
- **Command**:
  ```bash
  rm -rf "$USER_HOME/AppData/Local/Microsoft/Windows/Explorer"/thumbcache_*.db 2>/dev/null
  ```

### Windows Error Reports
- **Path**: `C:\ProgramData\Microsoft\Windows\WER`
- **Safety**: SAFE (old crash reports)
- **Command**:
  ```bash
  rm -rf /c/ProgramData/Microsoft/Windows/WER/* 2>/dev/null
  ```

### Memory Dump Files
- **Paths**: `C:\Windows\MEMORY.DMP`, `C:\Windows\Minidump\*`
- **Safety**: SAFE (crash dumps for debugging, not needed unless investigating a specific BSOD)
- **Command**:
  ```bash
  rm -f /c/Windows/MEMORY.DMP 2>/dev/null
  rm -rf /c/Windows/Minidump/* 2>/dev/null
  ```

## 4. Application Caches

### WeChat / WeCom (Enterprise WeChat)
- **Paths**:
  - WeChat logs: `%APPDATA%\Tencent\xwechat\log`
  - WeCom upgrade packages: `%APPDATA%\Tencent\WXWork\upgrade`
  - WeCom logs: `%APPDATA%\Tencent\WXWork\Log`
- **Safety**: CAUTION - only clean log/upgrade subdirectories, never delete chat data
- **Commands**:
  ```bash
  rm -rf "$APPDATA/Tencent/xwechat/log"/* 2>/dev/null
  rm -rf "$APPDATA/Tencent/WXWork/upgrade"/* 2>/dev/null
  rm -rf "$APPDATA/Tencent/WXWork/Log"/* 2>/dev/null
  ```

### Tencent Meeting (VooV Meeting)
- **Path**: `%APPDATA%\Tencent\WeMeet\Global`
- **Safety**: CAUTION - only clean cache and log subdirectories
- **Command**:
  ```bash
  find "$APPDATA/Tencent/WeMeet/Global" -maxdepth 2 -name "cache*" -type d -exec rm -rf {} + 2>/dev/null
  find "$APPDATA/Tencent/WeMeet/Global" -maxdepth 2 -name "*.log" -delete 2>/dev/null
  ```

### WPS Office
- **Path**: `%APPDATA%\kingsoft\wps\addons`
- **Safety**: SAFE (plugins re-download automatically)
- **Command**:
  ```bash
  rm -rf "$APPDATA/kingsoft/wps/addons"/* 2>/dev/null
  ```

### QQ
- **Path**: `%APPDATA%\Tencent\QQ`
- **Safety**: CAUTION - only clean cache subdirectories
- **Command**:
  ```bash
  find "$APPDATA/Tencent/QQ" -maxdepth 3 -name "cache*" -type d -exec rm -rf {} + 2>/dev/null
  ```

### DingTalk
- **Path**: `%APPDATA%\DingTalk`
- **Safety**: CAUTION - only clean cache/log subdirectories
- **Command**:
  ```bash
  find "$APPDATA/DingTalk" -maxdepth 3 -name "cache*" -type d -exec rm -rf {} + 2>/dev/null
  ```

## 5. Hibernation File (Optional, needs admin)

### Disable Hibernation
- **Path**: `C:\hiberfil.sys`
- **Safety**: CAUTION - disables hibernate feature. Use `powercfg /h on` to re-enable.
- **Impact**: Saves disk space equal to physical RAM size (typically 8-32GB)
- **Command**:
  ```bash
  powershell -Command "Start-Process cmd -ArgumentList '/c powercfg /h off' -Verb RunAs -WindowStyle Hidden -Wait"
  ```

## 6. Windows Component Cleanup (Optional, needs admin)

### DISM Component Store Cleanup
- **Safety**: CAUTION - removes superseded components, cannot be undone
- **Command**:
  ```bash
  powershell -Command "Start-Process cmd -ArgumentList '/c Dism.exe /Online /Cleanup-Image /StartComponentCleanup' -Verb RunAs -WindowStyle Hidden -Wait"
  ```

## 7. Windows Disk Cleanup Tool

### Run cleanmgr
- **Safety**: SAFE (GUI tool, user selects what to clean)
- **Command**:
  ```bash
  powershell -Command "Start-Process cleanmgr -ArgumentList '/d C' -WindowStyle Normal"
  ```

## Cleanup Checklist

```
[ ] 1. User Temp files
[ ] 2. Windows Temp files
[ ] 3. Windows Update cache
[ ] 4. Windows Panther logs
[ ] 5. Browser caches (Chrome/Edge/Firefox)
[ ] 6. Thumbnail cache
[ ] 7. Error reports
[ ] 8. Memory dumps
[ ] 9. Application caches (WeChat/WeCom/WPS/QQ/DingTalk)
[ ] 10. (Optional) Disable hibernation
[ ] 11. (Optional) DISM component cleanup
[ ] 12. (Optional) Windows Disk Cleanup tool
```
