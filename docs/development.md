# 开发指南

使用 macOS 和包含 Swift 6 或更新版本的 Apple 工具链。构建 App 可用独立的 Command Line Tools，运行 XCTest 使用兼容的 Xcode 环境。项目由 SwiftPM 构建，App 的最低目标系统和版本号写在 [Info.plist](../Resources/Info.plist)。

## 本地命令

| 命令 | 结果 |
| --- | --- |
| `make test` | 运行 Swift 测试 |
| `make build` | 构建并校验 `.build/ClipimgInfo.app` 的本地签名 |
| `make package` | 生成 `.build/ClipimgInfo-<版本>.zip` 并校验解压后的 App 签名 |
| `make check` | 顺序执行测试与打包校验 |

用 `open .build/ClipimgInfo.app` 启动构建结果。若试用版已经在运行，可以用 `make check CLIPIMGINFO_OUTPUT_DIR=.build/check` 在另一个目录验证打包。

## Git 与 CI

`main` 保存当前可验证的版本。按改动范围运行 [测试指南](testing.md)对应的检查，提交前用 `git diff --cached` 审查暂存内容。此仓库提供一个轻量的暂存区空白检查钩子。新克隆可以用 `git config --local core.hooksPath .githooks` 启用。

GitHub Actions 在提交到 `main` 和拉取请求时分别跑 Apple Silicon 与 Intel 两个任务。每个任务执行 `make test`，再用 Command Line Tools 执行 `make package` 并校验架构。推送到 `main` 的任务保留已验证 ZIP。 [CI 工作流](../.github/workflows/ci.yml) · [PR 模板](../.github/pull_request_template.md)

## 试用包

更新版本时，同步维护 `CFBundleShortVersionString`、`CFBundleVersion` 和 [变更记录](../CHANGELOG.md)。用 `make check` 验证打包，再在实际 Mac 上运行相关 [实机步骤](testing.md#实机验证)。默认产物为 ad hoc 签名的本地试用包。版本包和实机图片放在 `.build/` 或 `artifacts/`。

## Homebrew 版本

选用 CI 已通过的提交作为版本标签，从该提交用 `git archive` 生成新的、带版本号的源码归档。将归档上传至本仓库的 GitHub Release，再把归档地址和 `shasum -a 256` 的结果更新到 [Formula](../Formula/clipimginfo.rb)。已经被 Formula 引用的归档应保持同一内容。用 `brew install realdgd/clipimginfo/clipimginfo` 和 `brew test realdgd/clipimginfo/clipimginfo` 验证交付。
