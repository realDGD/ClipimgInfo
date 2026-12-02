# AGENTS.md

ClipimgInfo 是 macOS 菜单栏工具。改动剪贴板或文件匹配前，阅读 [架构](docs/architecture.md)和 [测试指南](docs/testing.md)。

| 路径 | 职责 |
| --- | --- |
| `Sources/ClipimgInfo/` | 菜单栏、保存目录选择和监听状态 |
| `Sources/ClipboardBridge/` | 剪贴板生命周期、文件匹配与重新发布 |
| `Sources/ClipboardFixture/` | 自动测试使用的独立写入进程 |
| `Tests/ClipboardBridgeTests/` | 命名剪贴板与测试目录上的验证 |
| `Resources/`、`Scripts/` | App 元数据、构建与打包 |
| `Formula/` | 同仓库 Homebrew 安装配方 |

- 保留原有剪贴板声明类型与字节。新增的 URL 指向唯一匹配的现存截图，文件匹配与写入之间重新核对剪贴板版本。
- 自动测试生成独立的命名剪贴板和临时目录，实机链路使用 [测试指南](docs/testing.md)中的验证步骤。
- 根据改动范围选验证。涉及打包和跨模块改动时用 `make check`，完成后记录实际结果。
- 当前行为写在 [docs](docs/AGENTS.md)。长期设计理由写入 [决策记录](.agents/notes/README.md)。
- 提交前检查暂存区，源码放进 Git，构建产物、测试截图和个人配置留在本地。构建命令及本地钩子说明见 [开发指南](docs/development.md)。
