# AGENTS.md - C Drive Cleanup

## Windows C Drive Cleanup

When asked to clean C drive or free disk space on Windows:

### Standalone Script (Primary Method)
```bash
bash ~/.codebuddy/skills/c-drive-cleanup/scripts/c-drive-cleanup.sh --scan   # scan
bash ~/.codebuddy/skills/c-drive-cleanup/scripts/c-drive-cleanup.sh --all    # clean all safe items
bash ~/.codebuddy/skills/c-drive-cleanup/scripts/c-drive-cleanup.sh --temp   # temp files only
bash ~/.codebuddy/skills/c-drive-cleanup/scripts/c-drive-cleanup.sh --cache  # browser/app caches
bash ~/.codebuddy/skills/c-drive-cleanup/scripts/c-drive-cleanup.sh --dev    # dev tool caches
```

### Workflow
1. Scan first, show results
2. Ask user what to clean
3. Execute, report before/after disk space

### Safety Rules
- Only clean: temp files, caches, logs, build artifacts
- Never delete: user documents, databases, system files
- Admin operations (powercfg, DISM): explain and ask first

### Reference Files
- common-cleanup.md (all users)
- frontend-cleanup.md (npm/pnpm/VS Code)
- backend-cleanup.md (Maven/Gradle/Docker/JetBrains)
