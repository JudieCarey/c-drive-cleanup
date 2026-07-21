# CLAUDE.md - C Drive Cleanup

## C Drive Cleanup Instructions

When asked to clean C drive, free disk space, or optimize Windows storage:

### Standalone Script
```bash
bash ~/.codebuddy/skills/c-drive-cleanup/scripts/c-drive-cleanup.sh --scan   # scan only
bash ~/.codebuddy/skills/c-drive-cleanup/scripts/c-drive-cleanup.sh --all    # clean all
bash ~/.codebuddy/skills/c-drive-cleanup/scripts/c-drive-cleanup.sh --temp   # temp only
bash ~/.codebuddy/skills/c-drive-cleanup/scripts/c-drive-cleanup.sh --cache  # caches only
bash ~/.codebuddy/skills/c-drive-cleanup/scripts/c-drive-cleanup.sh --dev    # dev caches only
```

### Workflow
1. Run scan, present results to user
2. Ask which categories to clean
3. Execute, report space freed before/after

### Safety
- SAFE: temp files, caches, logs, build artifacts
- CAUTION: hibernation file, DISM cleanup (ask first)
- NEVER: delete user data, database files, system files

### Reference Docs
- ~/.codebuddy/skills/c-drive-cleanup/references/common-cleanup.md
- ~/.codebuddy/skills/c-drive-cleanup/references/frontend-cleanup.md
- ~/.codebuddy/skills/c-drive-cleanup/references/backend-cleanup.md
