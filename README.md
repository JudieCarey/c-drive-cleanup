# C Drive Cleanup

[![Platform](https://img.shields.io/badge/platform-Windows%2010%20%7C%2011-blue)](#)
[![Scripts](https://img.shields.io/badge/scripts-Batch%20%2B%20Bash-lightgrey)](#)
[![Codex Skill](https://img.shields.io/badge/Codex-Skill-black)](#)

一个面向 Windows 的 C 盘清理工具与 Codex Skill，帮助普通用户、前端开发者和后端开发者扫描系统盘占用，并清理临时文件、浏览器缓存、开发工具缓存、IDE 缓存和常见应用缓存。

English summary: C Drive Cleanup is a Windows disk cleanup toolkit and Codex Skill for freeing C drive space safely. It includes scan scripts, interactive `.bat` cleanup tools, and role-specific cleanup guides for regular users, frontend developers, and backend developers.

## 功能亮点

- 扫描 C 盘剩余空间和常见大体积缓存目录
- 清理 Windows 临时目录、更新缓存、错误报告、缩略图缓存和转储文件
- 清理 Chrome、Edge、Firefox 等浏览器缓存
- 清理微信、企业微信、腾讯会议、WPS、钉钉等常见应用缓存和日志
- 为前端开发者清理 npm、pnpm、yarn、VS Code、Cursor、CodeBuddy、Playwright、Puppeteer 缓存
- 为后端开发者清理 Maven、Gradle、NuGet、pip、conda、Go、Cargo、Docker、JetBrains 缓存
- 支持交互式菜单，也支持命令行参数
- 提供 Codex Skill 说明，便于在 Codex 中按用户类型执行更安全的清理流程

## 安全原则

这个项目优先清理缓存、日志、临时文件和可重新生成的开发依赖缓存。

- 不清理桌面、文档、图片、下载目录中的个人文件
- 不删除 `System32`、启动文件、注册表、数据库数据目录等高风险内容
- 不整目录删除应用数据，只清理明确的 cache、log、temp、upgrade 等子目录
- 对 Docker、WSL、休眠文件、DISM 组件清理等影响较大的操作保留单独入口
- 建议先运行扫描模式，再决定要清理哪些类别

## 快速使用

克隆仓库后，在 Windows 上直接运行脚本：

```bat
scripts\c-drive-cleanup.bat
```

或先只扫描，不清理：

```bat
scripts\c-drive-cleanup.bat --scan
```

常用参数：

| 命令 | 说明 |
| --- | --- |
| `--scan` | 只扫描，不清理 |
| `--all` | 清理全部安全项 |
| `--temp` | 只清理系统临时文件 |
| `--cache` | 清理浏览器和应用缓存 |
| `--dev` | 清理开发工具缓存 |
| `--help` | 查看帮助 |

也可以双击 `scripts\c-drive-cleanup.bat` 使用交互式菜单。

## 前端开发者

前端开发者建议使用专用脚本：

```bat
scripts\frontend-cleanup.bat
```

常用参数：

| 命令 | 说明 |
| --- | --- |
| `--scan` | 扫描前端相关缓存 |
| `--all` | 清理包管理器、浏览器、IDE、临时文件等缓存 |
| `--cache` | 清理 npm、pnpm、yarn 缓存 |
| `--migrate` | 将 npm、pnpm、yarn 缓存迁移到非 C 盘 |
| `--ide` | 清理 VS Code、Cursor、CodeBuddy 等 IDE 缓存 |
| `--browser` | 清理 Chrome、Edge、Firefox 缓存 |
| `--scan_nm` | 扫描较大的 `node_modules` 目录 |

`--migrate` 会把包管理器缓存和全局安装目录移动到其他盘，适合长期被 `npm-cache`、`pnpm store`、Playwright 浏览器占满 C 盘的用户。

## 后端开发者

后端开发者建议使用专用脚本：

```bat
scripts\backend-cleanup.bat
```

常用参数：

| 命令 | 说明 |
| --- | --- |
| `--scan` | 扫描后端相关缓存 |
| `--all` | 清理全部后端开发缓存和系统临时文件 |
| `--jvm` | 清理 Maven、Gradle、Kotlin 缓存 |
| `--docker` | 清理 Docker 镜像、容器、卷和构建缓存 |
| `--dotnet` | 清理 NuGet 缓存 |
| `--python` | 清理 pip、conda 缓存 |
| `--go` | 清理 Go build cache 和 module cache |
| `--rust` | 清理 Cargo registry cache |
| `--wsl` | 关闭 WSL 并提示压缩虚拟磁盘 |
| `--ide` | 清理 JetBrains、VS Code 系 IDE 缓存 |
| `--temp` | 清理系统临时文件 |

## Bash 扫描

如果你使用 Git Bash，可以运行扫描脚本查看 C 盘缓存分布：

```bash
bash scripts/scan.sh
```

该脚本会输出：

- C 盘总量、已用、剩余空间
- 系统临时文件和 Windows 缓存
- 浏览器缓存
- npm、pnpm、yarn、NuGet、pip、Gradle、Maven、Go、Cargo 等缓存
- IDE、应用、Docker、WSL 相关目录大小
- 用户目录下占用较大的目录

## Codex Skill 用法

仓库根目录的 `SKILL.md` 可以作为 Codex Skill 使用。它描述了完整工作流：

1. 运行扫描脚本收集 C 盘状态
2. 根据工具检测结果判断用户类型：普通用户、前端开发者、后端开发者或全栈开发者
3. 展示可清理项、风险等级和预计可释放空间
4. 按用户选择执行对应清理策略
5. 输出清理前后空间对比和维护建议

参考文档：

- `references/common-cleanup.md`
- `references/frontend-cleanup.md`
- `references/backend-cleanup.md`

适配器文件：

- `adapters/AGENTS.md`
- `adapters/CLAUDE.md`
- `adapters/copilot-instructions.md`
- `adapters/trae-rules.md`

## 项目结构

```text
c-drive-cleanup/
├── SKILL.md
├── adapters/
│   ├── AGENTS.md
│   ├── CLAUDE.md
│   ├── copilot-instructions.md
│   └── trae-rules.md
├── references/
│   ├── common-cleanup.md
│   ├── frontend-cleanup.md
│   └── backend-cleanup.md
└── scripts/
    ├── scan.sh
    ├── c-drive-cleanup.bat
    ├── c-drive-cleanup.sh
    ├── frontend-cleanup.bat
    └── backend-cleanup.bat
```

## 注意事项

- 首次使用建议运行 `--scan`
- 清理前请关闭正在使用的浏览器、IDE、Docker Desktop 或相关应用
- 需要管理员权限的项目会触发 Windows UAC 或需要手动以管理员身份运行
- Maven、Gradle、NuGet、Go、Cargo 等开发缓存被清理后，下次构建会重新下载依赖
- Docker 清理可能删除未使用镜像、容器、卷和构建缓存，请先确认没有需要保留的数据
- WSL 和数据库数据目录不应通过普通文件删除方式清理

## 适合的搜索关键词

这个项目覆盖这些场景：

- C 盘清理
- C盘空间不足
- Windows C drive cleanup
- Windows disk cleanup script
- frontend developer cache cleanup
- npm pnpm yarn cache cleanup
- backend developer cache cleanup
- Maven Gradle Docker cache cleanup
- Codex Skill Windows cleanup

## 贡献

欢迎提交 Issue 或 Pull Request，尤其是：

- 增加新的安全清理路径
- 改进扫描结果展示
- 增加更多开发工具缓存规则
- 改进 Windows 批处理脚本兼容性
- 补充中英文文档

新增清理规则时，请标注安全等级：

- `SAFE`：可重新生成的缓存、日志、临时文件
- `CAUTION`：会影响下次启动、构建、下载或登录状态的内容
- `DANGER`：默认不应删除的数据目录

## License

如果你希望开源复用，建议为仓库补充 `LICENSE` 文件，例如 MIT License。
