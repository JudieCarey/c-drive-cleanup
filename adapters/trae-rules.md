# Trae Rules - C Drive Cleanup

When user asks to clean C drive, free disk space, or optimize Windows storage:

## Standalone Script
```bash
bash ~/.codebuddy/skills/c-drive-cleanup/scripts/c-drive-cleanup.sh --scan   # scan
bash ~/.codebuddy/skills/c-drive-cleanup/scripts/c-drive-cleanup.sh --all    # clean all
bash ~/.codebuddy/skills/c-drive-cleanup/scripts/c-drive-cleanup.sh --temp   # temp only
bash ~/.codebuddy/skills/c-drive-cleanup/scripts/c-drive-cleanup.sh --cache  # caches
bash ~/.codebuddy/skills/c-drive-cleanup/scripts/c-drive-cleanup.sh --dev    # dev caches
```

## Workflow
1. Scan -> present results -> ask user -> execute -> report freed space
2. Safety: only clean temp/caches/logs, never user data/databases/system files
3. Admin operations (hibernation/DISM): explain and ask first

## Reference
- common-cleanup.md, frontend-cleanup.md, backend-cleanup.md
