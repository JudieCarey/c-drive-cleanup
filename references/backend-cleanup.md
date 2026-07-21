# Backend Developer Cleanup Guide

Additional cleanup items specific to backend development workflows.

## 1. Java / JVM Ecosystem

### Maven Local Repository
- **Path**: `C:\Users\<user>\.m2\repository`
- **Safety**: SAFE (Maven re-downloads dependencies as needed, may be slow on next build)
- **Command**:
  ```bash
  # Check size first:
  du -sh "$USER_HOME/.m2/repository" 2>/dev/null

  # Clean all:
  rm -rf "$USER_HOME/.m2/repository"/* 2>/dev/null

  # Or clean only old SNAPSHOT dependencies (safer):
  find "$USER_HOME/.m2/repository" -name "*-SNAPSHOT*" -type d -prune -exec rm -rf {} + 2>/dev/null
  ```

### Gradle Cache
- **Path**: `C:\Users\<user>\.gradle\caches`
- **Safety**: SAFE (Gradle re-downloads as needed)
- **Command**:
  ```bash
  # Check size:
  du -sh "$USER_HOME/.gradle/caches" 2>/dev/null

  # Clean caches (keep wrapper):
  rm -rf "$USER_HOME/.gradle/caches"/* 2>/dev/null

  # Or use Gradle command:
  gradle --stop
  gradle cleanBuildCache
  ```

### Gradle Wrapper Distributions
- **Path**: `C:\Users\<user>\.gradle\wrapper\dists`
- **Safety**: CAUTION - old Gradle versions, keep current version
- **Command**:
  ```bash
  # List versions:
  ls -la "$USER_HOME/.gradle/wrapper/dists/"
  # Remove old versions manually
  ```

### Kotlin Compiler Cache
- **Path**: `C:\Users\<user>\.konan`
- **Safety**: SAFE
- **Command**:
  ```bash
  du -sh "$USER_HOME/.konan" 2>/dev/null
  rm -rf "$USER_HOME/.konan"/* 2>/dev/null
  ```

## 2. Python Ecosystem

### pip Cache
- **Path**: `C:\Users\<user>\AppData\Local\pip\Cache`
- **Safety**: SAFE
- **Command**:
  ```bash
  pip cache purge
  # Or manually:
  rm -rf "$USER_HOME/AppData/Local/pip/Cache"/* 2>/dev/null
  ```

### Conda Cache & Environments
- **Path**: `C:\Users\<user>\.conda`, `C:\Users\<user>\anaconda3`, `C:\Users\<user>\miniconda3`
- **Safety**: CAUTION - environments contain installed packages
- **Command**:
  ```bash
  # Clean conda cache (safe):
  conda clean --all -y

  # Check env size:
  du -sh "$USER_HOME/anaconda3" 2>/dev/null
  du -sh "$USER_HOME/miniconda3" 2>/dev/null
  ```

### Virtualenv Cache
- **Path**: `C:\Users\<user>\.cache\pip`, `C:\Users\<user>\AppData\Local\pip`
- **Safety**: SAFE
- **Command**:
  ```bash
  rm -rf "$USER_HOME/.cache/pip"/* 2>/dev/null
  ```

### pyenv Versions
- **Path**: `C:\Users\<user>\.pyenv\pyenv\versions`
- **Safety**: CAUTION - only remove Python versions you don't need
- **Command**:
  ```bash
  du -sh "$USER_HOME/.pyenv" 2>/dev/null
  # List versions: ls "$USER_HOME/.pyenv/pyenv/versions/"
  ```

## 3. .NET Ecosystem

### NuGet Cache
- **Path**: `C:\Users\<user>\.nuget\packages`, `C:\Users\<user>\AppData\Local\NuGet`
- **Safety**: SAFE (packages re-download on restore)
- **Command**:
  ```bash
  dotnet nuget locals all --clear
  # Or manually:
  rm -rf "$USER_HOME/.nuget/packages"/* 2>/dev/null
  rm -rf "$USER_HOME/AppData/Local/NuGet/v3-cache"/* 2>/dev/null
  rm -rf "$USER_HOME/AppData/Local/NuGet/plugins-cache"/* 2>/dev/null
  ```

### .NET Build Artifacts
- **Path**: Project-level `bin/`, `obj/` directories
- **Safety**: SAFE (will be regenerated on build)
- **Command**:
  ```bash
  dotnet clean
  ```

## 4. Go Ecosystem

### Go Build Cache
- **Path**: `C:\Users\<user>\AppData\Local\go-build`
- **Safety**: SAFE
- **Command**:
  ```bash
  go clean -cache
  # Or manually:
  rm -rf "$USER_HOME/AppData/Local/go-build"/* 2>/dev/null
  ```

### Go Module Cache
- **Path**: `%GOPATH%\pkg\mod` (usually `C:\Users\<user>\go\pkg\mod`)
- **Safety**: SAFE (modules re-download as needed)
- **Command**:
  ```bash
  go clean -modcache
  ```

## 5. Rust Ecosystem

### Cargo Cache
- **Path**: `C:\Users\<user>\.cargo\registry`
- **Safety**: SAFE (registry cache, re-downloads as needed)
- **Command**:
  ```bash
  cargo cache -a  # if cargo-cache installed
  # Or manually:
  rm -rf "$USER_HOME/.cargo/registry/cache"/* 2>/dev/null
  rm -rf "$USER_HOME/.cargo/registry/src"/* 2>/dev/null
  ```

## 6. Docker / Containers

### Docker Images and Data
- **Path**: `C:\Users\<user>\AppData\Local\Docker`
- **Safety**: CAUTION - removes all Docker data
- **Command**:
  ```bash
  # Check size:
  du -sh "$USER_HOME/AppData/Local/Docker" 2>/dev/null

  # Safe cleanup (removes unused):
  docker system prune -a --volumes
  docker builder prune -a

  # Check what will be cleaned:
  docker system df
  ```

### WSL (Windows Subsystem for Linux)
- **Path**: `C:\Users\<user>\AppData\Local\Packages\CanonicalGroupLimited*`
- **Safety**: CAUTION - contains entire Linux filesystem
- **Command**:
  ```bash
  # Check size:
  du -sh "$USER_HOME/AppData/Local/Packages"/CanonicalGroupLimited* 2>/dev/null

  # Compress WSL disk (inside WSL):
  wsl --shutdown
  # Then in Windows: Optimize-VHD
  ```

## 7. IDE Caches

### IntelliJ IDEA / WebStorm / PyCharm / GoLand / Rider
- **Path**: `C:\Users\<user>\AppData\Local\JetBrains`
- **Safety**: SAFE (caches and indexes, rebuilt on startup)
- **Command**:
  ```bash
  # Check size:
  du -sh "$USER_HOME/AppData/Local/JetBrains" 2>/dev/null

  # Clean caches (keep settings):
  find "$USER_HOME/AppData/Local/JetBrains" -maxdepth 3 -name "caches" -type d -exec rm -rf {} + 2>/dev/null
  find "$USER_HOME/AppData/Local/JetBrains" -maxdepth 3 -name "index" -type d -exec rm -rf {} + 2>/dev/null
  find "$USER_HOME/AppData/Local/JetBrains" -maxdepth 3 -name "log" -type d -exec rm -rf {} + 2>/dev/null
  ```

### Eclipse
- **Path**: `C:\Users\<user>\.eclipse`, workspace `.metadata`
- **Safety**: CAUTION - workspace metadata contains settings
- **Command**:
  ```bash
  rm -rf "$USER_HOME/.eclipse"/* 2>/dev/null
  ```

### Android Studio
- **Path**: `C:\Users\<user>\AppData\Local\Google\AndroidStudio`
- **Safety**: SAFE (caches, not projects)
- **Command**:
  ```bash
  find "$USER_HOME/AppData/Local/Google/AndroidStudio" -maxdepth 3 -name "caches" -type d -exec rm -rf {} + 2>/dev/null
  ```

### Android SDK Build Tools
- **Path**: `C:\Users\<user>\AppData\Local\Android\Sdk`
- **Safety**: CAUTION - can remove old build-tools/platforms versions
- **Command**:
  ```bash
  # Check size:
  du -sh "$USER_HOME/AppData/Local/Android/Sdk" 2>/dev/null
  # Use SDK Manager to remove old versions
  ```

## 8. Database Data

### PostgreSQL Data
- **Path**: `C:\Program Files\PostgreSQL\<version>\data`
- **Safety**: DANGER - never delete, contains all database data

### MySQL Data
- **Path**: `C:\ProgramData\MySQL`
- **Safety**: DANGER - never delete, contains all database data

### Redis Dump
- **Path**: Usually configured in redis.conf
- **Safety**: CAUTION - contains persistent Redis data

> Note: Database cleanup should be done through database commands, not file deletion.

## Cleanup Checklist (Backend Dev)

```
Common Items:
[ ] 1. User/Windows Temp files
[ ] 2. Browser caches
[ ] 3. Thumbnail cache
[ ] 4. Application caches

Backend Specific (Java):
[ ] 5. Maven .m2/repository cache
[ ] 6. Gradle .gradle/caches
[ ] 7. Old Gradle wrapper versions

Backend Specific (Python):
[ ] 8. pip cache
[ ] 9. conda clean --all

Backend Specific (.NET):
[ ] 10. NuGet cache (dotnet nuget locals all --clear)

Backend Specific (Go):
[ ] 11. go clean -cache
[ ] 12. go clean -modcache

Backend Specific (Rust):
[ ] 13. Cargo registry cache

Containers:
[ ] 14. docker system prune
[ ] 15. WSL disk compress

IDE:
[ ] 16. JetBrains caches/index/log
[ ] 17. Android Studio caches
[ ] 18. (Optional) Android SDK old versions
```
