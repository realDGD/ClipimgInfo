# ClipimgInfo

[English](README.md) | 中文

ClipimgInfo 是配合 MacShot 使用的 macOS 菜单栏工具。剪贴板里的图片与刚保存的截图匹配时，它会补上指向现有文件的引用。平时可以照常粘贴图片，也可以在系统文件选择框里按 `⌘V` 定位截图。Maccy 可以在一条历史记录里保留图片预览和文件引用。

## 试用

1. 在 macOS 上用 Swift 6 或更新版本运行 `make build`，然后打开 `.build/ClipimgInfo.app`。
2. 在 MacShot 里使用「保存并复制图片」，并在 ClipimgInfo 菜单栏里选择同一个截图保存目录。
3. 截一张图。你可以直接粘贴图片，或在系统文件选择框里按 `⌘V` 定位文件。

实机验证使用 MacShot 的 PNG 保存格式。ClipimgInfo 要求近期保存的文件中有且只有一个与剪贴板图片表示逐字节相同。 [架构与兼容性](docs/architecture.md)

## 开发

- [开发指南](docs/development.md)记录本地命令、CI 和打包方式。
- [测试指南](docs/testing.md)记录自动测试和 MacShot、Maccy、文件选择框的实机验证。
- [贡献指南](CONTRIBUTING.md)和 [AGENTS.md](AGENTS.md)记录协作约定。
- [变更记录](CHANGELOG.md)记录试用版本。
