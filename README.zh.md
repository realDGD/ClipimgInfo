# ClipimgInfo

[English](README.md) | 中文

ClipimgInfo 是配合 MacShot 使用的 macOS 菜单栏工具。剪贴板里的图片与刚保存的截图匹配时，它会补上指向现有文件的引用。平时可以照常粘贴图片，也可以在系统文件选择框里按 `⌘V` 定位截图。Maccy 可以在一条历史记录里保留图片预览和文件引用。

## 用 Homebrew 安装

需要 Apple 的 Command Line Tools（CLT），未安装时可运行 `xcode-select --install`。Formula 使用 CLT 提供的 Swift 6 或更新版本，在本机编译和签名。 [Apple 的 CLT 安装指南](https://developer.apple.com/documentation/xcode/installing-the-command-line-tools/)

```sh
brew tap realdgd/clipimginfo https://github.com/realDGD/ClipimgInfo.git
brew install realdgd/clipimginfo/clipimginfo
clipimginfo
```

Formula 就在本仓库。升级时先退出 ClipimgInfo，执行 `brew update` 和 `brew upgrade realdgd/clipimginfo/clipimginfo`，再运行 `clipimginfo` 启动。

## 配置 MacShot

1. 在 MacShot「设置 → 捕获」中，把「回车 / 快速捕获」设为「存储 + 拷贝到剪贴板」（Save + copy to clipboard）。
2. 在「输出」中，把「保存操作」设为「保存到默认文件夹」，并设置本地「存储文件夹」。关闭「拷贝路径」（Copy Path），「图片格式」选择 PNG。
3. 打开 ClipimgInfo 设置，点「选择保存目录…」，选同一个目录。如果 macOS 提示访问剪贴板，请允许 ClipimgInfo 读取。
4. 框选后按回车，或使用 MacShot 的快速捕获。在原生文件选择框按一次 `⌘V` 可以定位到原文件。读取图像表示的应用仍能直接粘贴图片。

如果使用 Maccy，在存储设置里勾选图片和文件，历史记录即可保留预览和文件引用。MacShot 保存和复制是两个异步操作，文件引用可能稍晚于图片出现。

## 如何找到截图

ClipimgInfo 监听所选目录及子目录的图片写入事件。收到事件后才检查剪贴板，并短暂重试字节比对。找到唯一匹配时，补上原文件 URL，并保留原始图像数据。目录空闲时不轮询剪贴板。从历史重新复制图片时，如果没有新文件写入，也不会触发匹配。 [架构与兼容性](docs/architecture.md)

## 设置

从菜单栏选「设置…」，或运行 `clipimginfo`。设置窗口可以调整「登录时启动」「显示在菜单栏」和截图目录监听，并显示当前目录、状态和版本。如果 macOS 要求授权，可在窗口里跳转到系统的登录项设置。隐藏菜单栏图标后，重新运行 `clipimginfo` 会恢复图标并打开设置。

## 在其他 Mac 使用

App 的系统目标为 macOS 13 或更新版本，可在 Apple Silicon 或 Intel 上原生构建。Homebrew 安装还需满足 Homebrew 和 Swift 6 CLT 各自的系统要求。每台 Mac 都要选择自己的 MacShot 保存目录。完整流程已在 Apple Silicon、MacShot 4.4.0 和 Maccy 2.8.0 上实测。 [验证范围](docs/testing.md) · [Homebrew 系统要求](https://docs.brew.sh/Installation)

手动构建可用 Swift 6 或更新版本运行 `make build`，再打开 `.build/ClipimgInfo.app`。

## 开发

- [开发指南](docs/development.md)记录本地命令、CI 和打包方式。
- [测试指南](docs/testing.md)记录自动测试和 MacShot、Maccy、文件选择框的实机验证。
- [贡献指南](CONTRIBUTING.md)和 [AGENTS.md](AGENTS.md)记录协作约定。
- [变更记录](CHANGELOG.md)记录试用版本。
