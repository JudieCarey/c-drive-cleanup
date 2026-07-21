# 搜索优化建议

这份文件用于优化 `JudieCarey/c-drive-cleanup` 在 GitHub 和搜索引擎中的可发现性。

## GitHub About

建议在 GitHub 仓库右侧 About 中填写：

```text
Windows C drive cleanup toolkit and Codex Skill for safely scanning and cleaning temp files, browser caches, app caches, and developer tool caches.
```

中文版本：

```text
Windows C 盘清理工具与 Codex Skill，支持扫描和清理临时文件、浏览器缓存、应用缓存、前端/后端开发工具缓存。
```

## GitHub Topics

建议添加这些 Topics：

```text
windows
c-drive
c-drive-cleanup
disk-cleanup
disk-cleaner
windows-cleanup
cache-cleaner
temp-files
developer-tools
frontend
backend
npm-cache
pnpm
yarn
maven
gradle
docker
codex-skill
batch-script
powershell
```

如果 topics 数量想控制得更少，优先保留：

```text
windows
c-drive-cleanup
disk-cleanup
cache-cleaner
developer-tools
codex-skill
batch-script
```

## README 关键词

README 中已经覆盖这些关键词：

- C 盘清理
- C盘空间不足
- Windows C drive cleanup
- Windows disk cleanup script
- Windows cleanup tool
- temp file cleaner
- browser cache cleaner
- developer cache cleanup
- npm cache cleanup
- pnpm store cleanup
- yarn cache cleanup
- Maven cache cleanup
- Gradle cache cleanup
- Docker cache cleanup
- Codex Skill

后续更新文档时，保持这些关键词自然出现即可，不要堆砌。

## Release 标题

发布版本建议使用：

```text
C Drive Cleanup v1.0.0 - Windows disk cleanup scripts and Codex Skill
```

## Release 描述模板

```markdown
## C Drive Cleanup v1.0.0

A Windows C drive cleanup toolkit and Codex Skill for safely scanning and cleaning temp files, browser caches, application caches, and developer tool caches.

### Highlights

- Interactive Windows batch cleanup tool
- Scan-only mode before cleaning
- Frontend developer cleanup for npm, pnpm, yarn, VS Code, Cursor, Playwright, Puppeteer
- Backend developer cleanup for Maven, Gradle, NuGet, pip, conda, Go, Cargo, Docker, JetBrains
- Codex Skill workflow and reference cleanup guides

### Recommended Start

Run scan mode first:

```bat
scripts\c-drive-cleanup.bat --scan
```
```

## GitHub Social Preview

建议上传一张 `1280 x 640` 的 social preview 图片，文案可以是：

```text
C Drive Cleanup
Safe Windows cleanup scripts for users and developers
```

画面元素建议：

- Windows C 盘空间条
- 缓存类别：Temp、Browser、npm、Docker、IDE
- 项目标识：Batch Scripts + Codex Skill

## 搜索引擎标题与描述

如果后续做项目主页，可以使用：

```html
<title>C Drive Cleanup - Windows Disk Cleanup Scripts and Codex Skill</title>
<meta name="description" content="C Drive Cleanup helps Windows users safely scan and clean C drive temp files, browser caches, application caches, and developer tool caches for frontend and backend workflows.">
```

中文页面：

```html
<title>C Drive Cleanup - Windows C 盘清理工具与 Codex Skill</title>
<meta name="description" content="C Drive Cleanup 帮助 Windows 用户安全扫描和清理 C 盘临时文件、浏览器缓存、应用缓存，以及前端和后端开发工具缓存。">
```

## 建议补充文件

- `LICENSE`：建议 MIT
- `CHANGELOG.md`：记录脚本和规则变化
- `.github/ISSUE_TEMPLATE/bug_report.md`：收集 Windows 版本、运行方式、错误输出
- `.github/ISSUE_TEMPLATE/cleanup_rule.md`：让用户提交新的安全清理路径

## 维护建议

- 每次新增清理规则时，在 README 中同步更新关键词和适用场景
- 不要把项目描述写成泛泛的“系统优化工具”，要突出 Windows、C drive、cache cleanup、developer cleanup
- GitHub Topics 中使用 `c-drive`，不要写成 `c-driver`
- Release 附上脚本入口和推荐的 `--scan` 命令
