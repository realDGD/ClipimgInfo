import AppKit
import ClipboardBridge

@main
struct ClipimgInfoApp {
    @MainActor
    static func main() {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        let delegate = AppDelegate()
        app.delegate = delegate
        withExtendedLifetime(delegate) { app.run() }
    }
}

@MainActor
private final class AppDelegate: NSObject, NSApplicationDelegate {
    private let preferences = UserDefaults.standard
    private var statusItem: NSStatusItem!
    private let statusLine = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    private let toggle = NSMenuItem(title: "", action: #selector(toggleWatching), keyEquivalent: "")
    private var directory: URL?
    private var bridge: ClipboardBridge?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let arguments = CommandLine.arguments
        if let flag = arguments.firstIndex(of: "--folder"), arguments.indices.contains(flag + 1),
           let folder = Self.validDirectory(arguments[flag + 1]) {
            preferences.set(folder.path, forKey: "screenshotDirectory")
        }
        directory = preferences.string(forKey: "screenshotDirectory").flatMap(Self.validDirectory)

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = NSImage(systemSymbolName: "photo.badge.arrow.down", accessibilityDescription: "ClipimgInfo")
            ?? NSImage(systemSymbolName: "photo", accessibilityDescription: "ClipimgInfo")
        let menu = NSMenu()
        menu.addItem(statusLine)
        menu.addItem(.separator())
        menu.addItem(toggle)
        let choose = NSMenuItem(title: "选择 MacShot 保存目录…", action: #selector(chooseFolder), keyEquivalent: "")
        menu.addItem(choose)
        menu.addItem(.separator())
        let quit = NSMenuItem(title: "退出 ClipimgInfo", action: #selector(quit), keyEquivalent: "q")
        menu.addItem(quit)
        for item in [toggle, choose, quit] { item.target = self }
        statusItem.menu = menu
        configureWatcher()
    }

    private static func validDirectory(_ path: String) -> URL? {
        let url = URL(fileURLWithPath: NSString(string: path).expandingTildeInPath, isDirectory: true)
            .standardizedFileURL.resolvingSymlinksInPath()
        guard (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true,
              FileManager.default.isReadableFile(atPath: url.path) else { return nil }
        return url
    }

    private func configureWatcher() {
        bridge?.stop()
        bridge = nil
        toggle.title = "开始监听"
        toggle.isHidden = directory == nil
        guard let directory else {
            statusLine.title = "请选择 MacShot 保存目录"
            return
        }
        guard !preferences.bool(forKey: "paused") else {
            statusLine.title = "已暂停"
            return
        }
        let bridge = ClipboardBridge(directory: directory) { [weak self] message in
            self?.statusLine.title = message
        }
        self.bridge = bridge
        bridge.start()
        statusLine.title = "监听中 · \(directory.lastPathComponent)"
        toggle.title = "暂停监听"
    }

    @objc private func chooseFolder() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.directoryURL = directory
        panel.prompt = "选择"
        NSApp.activate(ignoringOtherApps: true)
        panel.begin { [weak self] response in
            guard let self, response == .OK, let path = panel.url?.path,
                  let selected = Self.validDirectory(path) else { return }
            self.directory = selected
            self.preferences.set(selected.path, forKey: "screenshotDirectory")
            self.configureWatcher()
        }
    }

    @objc private func toggleWatching() {
        preferences.set(bridge != nil, forKey: "paused")
        configureWatcher()
    }

    @objc private func quit() {
        bridge?.stop()
        NSApp.terminate(nil)
    }
}
