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

The formula lives in this repository. To update, quit ClipimgInfo, run `brew update` and `brew upgrade realdgd/clipimginfo/clipimginfo`, then run `clipimginfo` again.

## Set up MacShot

1. In MacShot, open **Settings → Capture**. Set **Enter / Quick Capture** to **Save + copy to clipboard**.
2. Under **Output**, set **Save action** to **Save to default folder**, select a local **Save folder**, turn off **Copy Path**, and choose **PNG** as the **Image format**.
3. Open ClipimgInfo settings and click **选择保存目录…** to select the same folder. Allow ClipimgInfo to read the clipboard if macOS asks.
4. Take a screenshot and press Return to use the configured action, or use MacShot's Quick Capture. Press ⌘V in a native file picker to locate the original. Ordinary image paste remains available in apps that select an image representation.

If you use Maccy, enable storage for images and files to keep both the preview and the file reference. MacShot may save and copy asynchronously, so the file reference can appear a moment after the image.

## How it finds the file

ClipimgInfo receives macOS file events for new or changed images in the selected folder and its subfolders. A file event starts a short retry window for matching the clipboard image byte for byte. If it finds a unique match, it attaches the URL of the original file and preserves the image data. An idle folder triggers no clipboard polling. Copying an image from history without saving a new file has no file event to start a match. [Architecture and compatibility](docs/architecture.md)

## Settings

Choose **设置…** from the menu bar or run `clipimginfo`. The settings window shows the selected folder, watcher status, and version. From there you can pause the watcher, show or hide the menu bar icon, and enable launch at login. If macOS requests approval, use the Login Items link in the window. Run `clipimginfo` again to restore the icon and open settings.

## Use it on another Mac

The app targets macOS 13 or later and builds natively for Apple Silicon and Intel. Homebrew installation requires a macOS version supported by both Homebrew and the Swift 6 CLT. Select the local MacShot save folder separately on each Mac. The reference points to the existing file on that machine. The full workflow was verified on Apple Silicon with MacShot 4.4.0 and Maccy 2.8.0. [Test scope](docs/testing.md) · [Homebrew requirements](https://docs.brew.sh/Installation)

For a local build, use Swift 6 or later, run `make build`, and open `.build/ClipimgInfo.app`.

## Development

- [Development guide](docs/development.md) covers local commands, CI, and packaging.
- [Testing guide](docs/testing.md) covers automated checks and the MacShot → Maccy → file picker smoke test.
- [Contribution guide](CONTRIBUTING.md) and [agent instructions](AGENTS.md) describe how to land changes.
- [Changelog](CHANGELOG.md) lists trial versions.
