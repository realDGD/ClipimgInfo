# Agent Note: 在本机用 CLT 安装 ClipimgInfo

Status: implemented

## Problem

用户需要在 Apple Silicon 和 Intel Mac 上通过 Homebrew 安装菜单栏 App。GitHub 源码、版本和 Homebrew 配方需要在同一个仓库维护。

## Decision

同仓库的 Formula 从 GitHub Release 下载固定版本的源码归档并校验 SHA-256。构建显式使用系统独立 CLT 的 Swift 工具链，本机签名的 App 安装到 Homebrew 的 `libexec`，`clipimginfo` 命令通过 Launch Services 打开它。 [Formula](../../../../Formula/clipimginfo.rb) · [发布步骤](../../../../docs/development.md#homebrew-版本)

## Alternatives considered

- 二进制 Cask 配合 Developer ID 签名与公证，适合具备相应发布凭据的预构建分发。
- 单独的 tap 仓库采用 Homebrew 默认命名，版本更新需要同步管理两处仓库。

## Consequences

安装需要提供 Swift 6 或更新版本的 CLT。单一源码归档供两种架构各自构建。每次发布先生成且验证归档，再在 `main` 更新 Formula 的版本和校验和。

Homebrew 的构建沙箱包住整个 Formula 安装过程。SwiftPM 在此环境内使用 `--disable-sandbox`，避免给 `Package.swift` 创建第二层沙箱。
