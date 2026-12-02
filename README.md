# ClipimgInfo

English | [中文](README.zh.md)

ClipimgInfo is a macOS menu bar companion for MacShot. When the clipboard image matches a recently saved screenshot, ClipimgInfo adds a file reference to that existing file. Image data stays available for ordinary paste, and the system file picker can use ⌘V to select the screenshot. Maccy can retain the preview and file reference in one history entry.

## Install with Homebrew

Install Apple's Command Line Tools with `xcode-select --install` if needed. The formula builds with the CLT version of Swift 6 or later and signs the app locally. [Apple's CLT installation guide](https://developer.apple.com/documentation/xcode/installing-the-command-line-tools/)

```sh
brew tap realdgd/clipimginfo https://github.com/realDGD/ClipimgInfo.git
brew install realdgd/clipimginfo/clipimginfo
clipimginfo
```

The formula lives in this repository. To update, quit ClipimgInfo from its menu, run `brew update` and `brew upgrade realdgd/clipimginfo/clipimginfo`, then run `clipimginfo` again.

## Set up MacShot

1. In MacShot, open **Settings → Screenshots**. Set **Enter / Quick Capture** to **Save + copy to clipboard**.
2. Under **Output**, set **Save action** to **Save to default folder**, select a local **Save folder**, turn off **Copy Path**, and choose **PNG** as the **Image format**.
3. Open ClipimgInfo. Choose **选择 MacShot 保存目录…** in its menu bar menu, then select the same folder. Allow ClipimgInfo to read the clipboard if macOS asks.
4. Take a screenshot and press Return to use the configured action, or use MacShot's Quick Capture. Press ⌘V in a native file picker to locate the original. Ordinary image paste remains available in apps that select an image representation.

If you use Maccy, enable storage for images and files to keep both the preview and the file reference. MacShot may save and copy asynchronously, so the file reference can appear a moment after the image.

## How it finds the file

ClipimgInfo checks the system clipboard change counter about every 200 ms while running. A new single-item PNG/TIFF clipboard entry triggers a short search of the folder you selected, including subfolders. ClipimgInfo compares the bytes of recent files against the image representations already on the clipboard. A unique match lets it attach the original file URL and preserve the original representations. The result is local to the Mac where the file was saved. [Architecture and compatibility](docs/architecture.md)

## Use it on another Mac

The app targets macOS 13 or later and builds natively for Apple Silicon and Intel. Homebrew installation requires a macOS version supported by both Homebrew and the Swift 6 CLT. Select the local MacShot save folder separately on each Mac. The reference points to the existing file on that machine. The full workflow was verified on Apple Silicon with MacShot 4.4.0 and Maccy 2.8.0. [Test scope](docs/testing.md) · [Homebrew requirements](https://docs.brew.sh/Installation)

For a local build, use Swift 6 or later, run `make build`, and open `.build/ClipimgInfo.app`.

## Development

- [Development guide](docs/development.md) covers local commands, CI, and packaging.
- [Testing guide](docs/testing.md) covers automated checks and the MacShot → Maccy → file picker smoke test.
- [Contribution guide](CONTRIBUTING.md) and [agent instructions](AGENTS.md) describe how to land changes.
- [Changelog](CHANGELOG.md) lists trial versions.
