# Frontend Developer Cleanup Guide

Additional cleanup items specific to frontend development workflows.

## 1. npm Cache

### npm Download Cache
- **Path**: `C:\Users\<user>\AppData\Local\npm-cache`
- **Safety**: SAFE (npm re-downloads packages as needed)
- **Command**:
  ```bash
  npm cache clean --force
  # Or manually:
  rm -rf "$USER_HOME/AppData/Local/npm-cache"/* 2>/dev/null
  ```

### Migrate npm Cache to Another Drive (Optional)
- **Safety**: SAFE (configuration change)
- **Command**:
  ```bash
  mkdir -p /d/npm-cache
  npm config set cache "D:\npm-cache" --global
  rm -rf "$USER_HOME/AppData/Local/npm-cache"/* 2>/dev/null
  ```

## 2. pnpm Store

### pnpm Content-Addressable Store
- **Path**: `C:\Users\<user>\AppData\Local\pnpm` (or configured store path)
- **Safety**: CAUTION - contains shared package store. Use pnpm commands, not manual deletion.
- **Command**:
  ```bash
  pnpm store prune  # removes unreferenced packages
  # Check store path:
  pnpm store path
  ```

## 3. Yarn Cache

### Yarn Download Cache
- **Path**: `C:\Users\<user>\AppData\Local\Yarn\Cache`
- **Safety**: SAFE (yarn re-downloads as needed)
- **Command**:
  ```bash
  yarn cache clean
  # Or manually:
  rm -rf "$USER_HOME/AppData/Local/Yarn/Cache"/* 2>/dev/null
  ```

## 4. node_modules Cleanup

### Orphaned node_modules Directories
- **Path**: Various project directories
- **Safety**: CAUTION - will require `npm install` before running projects again
- **Scan Command**:
  ```bash
  # Find all node_modules and their sizes:
  find /c/Users/$USERNAME -maxdepth 5 -name "node_modules" -type d -prune 2>/dev/null | while read dir; do
      echo "$(du -sh "$dir" 2>/dev/null | cut -f1)  $dir"
  done | sort -rh | head -20
  ```
- **Clean Command** (for a specific project):
  ```bash
  rm -rf /path/to/project/node_modules
  ```

## 5. IDE Caches

### VS Code
- **Paths**:
  - Extension VSIX cache: `%APPDATA%\Code\CachedExtensionVSIXs`
  - Runtime cache: `%APPDATA%\Code\Cache`
  - Cached data: `%APPDATA%\Code\CachedData`
  - Web storage: `%APPDATA%\Code\WebStorage`
- **Safety**: SAFE (VS Code rebuilds these automatically)
- **Command**:
  ```bash
  rm -rf "$APPDATA/Code/CachedExtensionVSIXs"/* 2>/dev/null
  rm -rf "$APPDATA/Code/Cache"/* 2>/dev/null
  rm -rf "$APPDATA/Code/CachedData"/* 2>/dev/null
  rm -rf "$APPDATA/Code/WebStorage"/* 2>/dev/null
  ```

### CodeBuddy
- **Paths**: Same structure as VS Code under `%APPDATA%\CodeBuddy CN\`
  - `WebStorage`, `CachedData`, `CrashReport`, `CachedExtensionVSIXs`, `Cache`
- **Safety**: SAFE
- **Command**:
  ```bash
  rm -rf "$APPDATA/CodeBuddy CN/WebStorage/"* 2>/dev/null
  rm -rf "$APPDATA/CodeBuddy CN/CachedData/"* 2>/dev/null
  rm -rf "$APPDATA/CodeBuddy CN/CrashReport/"* 2>/dev/null
  rm -rf "$APPDATA/CodeBuddy CN/CachedExtensionVSIXs/"* 2>/dev/null
  rm -rf "$APPDATA/CodeBuddy CN/Cache/"* 2>/dev/null
  ```

### Cursor / Windsurf / Other VS Code Forks
- **Paths**: Same structure under `%APPDATA%\Cursor\`, `%APPDATA%\Windsurf\`, etc.
- **Safety**: SAFE
- **Command**: Same pattern, replace `Code` with the fork name

## 6. Build Tool Caches

### Vite / Webpack Build Output
- **Path**: Project-level `dist/`, `build/` directories
- **Safety**: CAUTION - must rebuild before deploying
- **Command**: Clean per-project as needed

### TypeScript Build Info
- **Path**: Project-level `*.tsbuildinfo` files
- **Safety**: SAFE (incremental build cache, will be regenerated)
- **Scan**:
  ```bash
  find /c/Users/$USERNAME -maxdepth 5 -name "*.tsbuildinfo" 2>/dev/null
  ```

### ESLint Cache
- **Path**: Project-level `.eslintcache` files
- **Safety**: SAFE
- **Scan**:
  ```bash
  find /c/Users/$USERNAME -maxdepth 5 -name ".eslintcache" 2>/dev/null
  ```

## 7. Browser Testing Caches

### Playwright Browsers
- **Path**: `C:\Users\<user>\AppData\Local\ms-playwright`
- **Safety**: CAUTION - will need `npx playwright install` to re-download
- **Command**:
  ```bash
  du -sh "$USER_HOME/AppData/Local/ms-playwright" 2>/dev/null
  # To clean: rm -rf "$USER_HOME/AppData/Local/ms-playwright"/* 2>/dev/null
  # To reinstall: npx playwright install
  ```

### Puppeteer Chromium
- **Path**: `C:\Users\<user>\AppData\Local\ puppeteer`
- **Safety**: CAUTION - will need `npx puppeteer browsers install chrome` to re-download
- **Command**:
  ```bash
  du -sh "$USER_HOME/.cache/puppeteer" 2>/dev/null
  ```

## Cleanup Checklist (Frontend Dev)

```
Common Items:
[ ] 1. User/Windows Temp files
[ ] 2. Browser caches
[ ] 3. Thumbnail cache
[ ] 4. Application caches

Frontend Specific:
[ ] 5. npm cache (npm cache clean --force)
[ ] 6. pnpm store prune
[ ] 7. yarn cache clean
[ ] 8. VS Code / CodeBuddy caches
[ ] 9. (Optional) Clean orphaned node_modules
[ ] 10. (Optional) Playwright/Puppeteer browsers
[ ] 11. (Optional) Migrate npm cache to D drive
```
