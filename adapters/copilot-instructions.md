# Copilot Instructions - C Drive Cleanup

## C Drive Cleanup

When the user asks to clean C drive, free disk space, or optimize storage on Windows:

### Standalone Script
```bash
# Scan what can be cleaned:
bash ~/.codebuddy/skills/c-drive-cleanup/scripts/c-drive-cleanup.sh --scan

# Clean all safe items:
bash ~/.codebuddy/skills/c-drive-cleanup/scripts/c-drive-cleanup.sh --all

# Specific cleanup:
bash ~/.codebuddy/skills/c-drive-cleanup/scripts/c-drive-cleanup.sh --temp   # temp files
bash ~/.codebuddy/skills/c-drive-cleanup/scripts/c-drive-cleanup.sh --cache  # browser/app caches
bash ~/.codebuddy/skills/c-drive-cleanup/scripts/c-drive-cleanup.sh --dev    # dev caches
```

### Workflow
1. Run `--scan` to identify cleanable items
2. Present results, ask user which to clean
3. Execute appropriate option
4. Report disk space freed

### Safety
- Only delete: temp files, caches, logs, build artifacts
- Never delete: user data, databases, system files
- For hibernation (`powercfg /h off`) and DISM: ask user first
