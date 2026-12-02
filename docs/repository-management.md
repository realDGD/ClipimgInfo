# 项目管理参考

项目组织参考 DeepSeek Harness，基准提交为 `841f76d3c51966375ebed9b25512ebce4ac02079`。审查覆盖完整目录树、根级约定、文档分层、代理决策记录、测试分级、Git 钩子、PR 及 CI 与打包流程。 [基准目录树](https://github.com/deepseek-ai/deepseek-harness/tree/841f76d3c51966375ebed9b25512ebce4ac02079)

| 上游做法 | ClipimgInfo 中的落点 |
| --- | --- |
| 根 `AGENTS.md` 说明职责和入口，`CLAUDE.md` 指向同一份规则 | [AGENTS.md](../AGENTS.md) |
| 文档按主题归属，根文档只保留入口和必要概览 | [文档约定](AGENTS.md)、[架构](architecture.md)、[开发](development.md)、[测试](testing.md) |
| 长期决策按状态与类别存放，记录问题、决定、备选方案和后果 | [Agent Notes](../.agents/notes/README.md) |
| 源码检查、真实入口测试与产物验证各有证据 | [测试指南](testing.md) 与 [打包脚本](../Scripts/package-app.sh) |
| 本地与 CI 复用命令，Git 钩子保持短小 | [Makefile](../Makefile)、[CI](../.github/workflows/ci.yml)、[预提交钩子](../.githooks/pre-commit) |
| PR 说明动机、行为变化、测试和 AI 参与 | [PR 模板](../.github/pull_request_template.md) |

ClipimgInfo 使用单个 SwiftPM 包。源码、命令、文档与测试围绕菜单栏工具和剪贴板桥接组织。App 版本来自 Info.plist，Swift 依赖来自 Package.swift，构建与打包复用本机 Swift 和 macOS 工具。 [上游根约定](https://github.com/deepseek-ai/deepseek-harness/blob/841f76d3c51966375ebed9b25512ebce4ac02079/AGENTS.md) · [文档规范](https://github.com/deepseek-ai/deepseek-harness/blob/841f76d3c51966375ebed9b25512ebce4ac02079/docs/AGENTS.md) · [测试政策](https://github.com/deepseek-ai/deepseek-harness/blob/841f76d3c51966375ebed9b25512ebce4ac02079/docs/testing.md)
