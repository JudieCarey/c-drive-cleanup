---
name: c-drive-cleanup
description: >-
  Safely clean up Windows C drive to free disk space. This skill should be used when
  users ask to clean C drive, free up disk space, clear cache, or optimize storage on
  Windows systems. Supports three user profiles: regular users, frontend developers,
  and backend developers. Scans for safe-to-remove items including temp files, browser
  caches, package manager caches, IDE caches, application caches, and system component
  stores. Triggers on phrases like "clean C drive", "free disk space", "C 盘清理",
  "清理磁盘", "释放空间", "磁盘空间不足", "C盘空间不足", and "清理缓存".
---

# C Drive Cleanup

## Overview

Safely clean up Windows C drive by scanning and removing temporary files, caches,
and other non-essential data. The skill automatically detects user type (regular,
frontend developer, backend developer) and applies appropriate cleanup strategies.

## Workflow

### Step 1: Detect User Type and Disk Status

Run the scan script to gather system information:

```bash
bash <skill-dir>/scripts/scan.sh
```

The script outputs:
- C drive total/used/free space
- Top space-consuming directories
- Detected development tools (npm, dotnet, Java, Python, Docker, etc.)
- Detected applications (browsers, chat apps, IDEs)

Based on the output, classify the user:
- **Regular User**: No development tools detected
- **Frontend Developer**: Has npm/yarn/pnpm, VS Code, node, etc.
- **Backend Developer**: Has Java/Maven/Gradle, Python/pip, Docker, Go, etc.
- **Full-stack**: Has both frontend and backend tools

### Step 2: Present Scan Results

Display a summary table showing:
1. Current disk usage (used/total/free)
2. List of items that can be safely cleaned, grouped by category
3. Estimated space recoverable for each item

Ask the user which categories they want to clean (use ask_followup_question with
multiSelect). Offer options like:
- "All safe items" (recommended)
- "System temp files only"
- "Development caches only"
- "Application caches only"
- "Let me choose specific items"

### Step 3: Execute Cleanup

Execute cleanup based on user selection. Reference the appropriate cleanup guide:
- All users: `references/common-cleanup.md`
- Frontend developers: `references/frontend-cleanup.md`
- Backend developers: `references/backend-cleanup.md`

Important rules during execution:
1. Always record disk space before and after cleanup
2. Run independent cleanup commands in parallel where possible
3. For items requiring admin privileges, use:
   `powershell -Command "Start-Process cmd -ArgumentList '/c <command>' -Verb RunAs -WindowStyle Hidden -Wait"`
4. Never delete user personal files (Documents, Desktop, Photos, Downloads content)
5. Never delete application data directories wholesale - only clean cache/log/temp subdirectories

### Step 4: Optional Deep Clean

After basic cleanup, offer optional deep clean items:
- Disable hibernation (`powercfg /h off`) - saves space equal to RAM size
- DISM component cleanup (`Dism.exe /Online /Cleanup-Image /StartComponentCleanup`)
- Migrate package manager caches to another drive
- Run Windows Disk Cleanup tool (`cleanmgr`)

### Step 5: Generate Report

Output a final summary including:
- Total space freed
- Before/after comparison table
- List of all items cleaned with sizes
- Recommendations for ongoing maintenance

## Safety Rules

- Only clean items marked as SAFE in the reference guides
- For items marked CAUTION, always explain the impact and ask for confirmation
- For items marked ADMIN, use elevated PowerShell
- Never clean: user documents, system32, program files, registry, boot files
- Always verify a directory exists before attempting to clean it
- If a cleanup command fails, report it but continue with other items

## User Type Detection Heuristics

| Signal | User Type |
|--------|-----------|
| npm/yarn/pnpm + node + VS Code | Frontend |
| java/jdk + maven/gradle + IntelliJ | Backend (Java) |
| python/pip/conda + VS Code/PyCharm | Backend (Python) |
| go + gopath | Backend (Go) |
| dotnet/nuget + VS/Rider | Backend (.NET) |
| docker + k8s | DevOps/Backend |
| No dev tools detected | Regular User |
| Mix of frontend + backend | Full-stack |
