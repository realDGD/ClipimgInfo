# ClipimgInfo

English | [中文](README.zh.md)

ClipimgInfo is a macOS menu bar companion for MacShot. When the clipboard image matches a recently saved screenshot, ClipimgInfo adds a file reference to that existing file. Image data stays available for ordinary paste, and the system file picker can use ⌘V to select the screenshot. Maccy can retain the preview and file reference in one history entry.

## Try it

1. On macOS, build the app with `make build` using Swift 6 or later, then open `.build/ClipimgInfo.app`.
2. In MacShot, use **Save + copy to clipboard**. In ClipimgInfo, select the same screenshot save folder.
3. Take a screenshot. Paste it as an image, or press ⌘V in a native file picker to locate the file.

PNG is the verified MacShot save format. ClipimgInfo requires a unique, recent file with bytes matching a clipboard representation. [Architecture and compatibility](docs/architecture.md)

## Development

- [Development guide](docs/development.md) covers local commands, CI, and packaging.
- [Testing guide](docs/testing.md) covers automated checks and the MacShot → Maccy → file picker smoke test.
- [Contribution guide](CONTRIBUTING.md) and [agent instructions](AGENTS.md) describe how to land changes.
- [Changelog](CHANGELOG.md) lists trial versions.
