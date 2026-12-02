import AppKit
import ClipboardBridge
import ServiceManagement
import SwiftUI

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
final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate, ObservableObject {
    private let preferences = UserDefaults.standard
    private let loginItem = SMAppService.mainApp
    private var statusItem: NSStatusItem!
    private let statusLine = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    private let toggle = NSMenuItem(title: "", action: #selector(toggleWatching), keyEquivalent: "")
    private var bridge: ClipboardBridge?
    private var settingsWindow: NSWindowController?

    @Published private(set) var directory: URL?
    @Published private(set) var watcherStatus = "请选择 MacShot 保存目录"
    @Published private(set) var menuBarVisible = true
    @Published private(set) var loginStatus = SMAppService.Status.notRegistered
    @Published private(set) var loginError: String?

    var isWatching: Bool { bridge?.isRunning == true }
    var isLoginItemRegistered: Bool { loginStatus == .enabled || loginStatus == .requiresApproval }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let arguments = CommandLine.arguments
        if let flag = arguments.firstIndex(of: "--folder"), arguments.indices.contains(flag + 1),
           let folder = Self.validDirectory(arguments[flag + 1]) {
            preferences.set(folder.path, forKey: "screenshotDirectory")
        }
        directory = preferences.string(forKey: "screenshotDirectory").flatMap(Self.validDirectory)
        menuBarVisible = !preferences.bool(forKey: "hideMenuBarIcon")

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
        let settings = NSMenuItem(title: "设置…", action: #selector(showSettings), keyEquivalent: ",")
        menu.addItem(settings)
        let quit = NSMenuItem(title: "退出 ClipimgInfo", action: #selector(quit), keyEquivalent: "q")
        menu.addItem(quit)
        for item in [toggle, choose, settings, quit] { item.target = self }
        statusItem.menu = menu
        statusItem.isVisible = menuBarVisible
        configureWatcher()
        if arguments.contains("--settings") { reopenFromLauncher() }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        reopenFromLauncher()
        return false
    }

    private func reopenFromLauncher() {
        if !menuBarVisible { setMenuBarVisible(true) }
        showSettings()
    }

    func applicationDidBecomeActive(_ notification: Notification) {
        loginStatus = loginItem.status
    }

    func windowWillClose(_ notification: Notification) {
        settingsWindow = nil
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
        toggle.isHidden = directory == nil
        guard let directory else {
            updateWatcherStatus("请选择 MacShot 保存目录")
            return
        }
        guard !preferences.bool(forKey: "paused") else {
            updateWatcherStatus("已暂停")
            return
        }
        guard Self.validDirectory(directory.path) != nil else {
            updateWatcherStatus("截图目录已移动或不可用")
            return
        }
        let bridge = ClipboardBridge(directory: directory) { [weak self] message in
            self?.updateWatcherStatus(message)
        }
        self.bridge = bridge
        if bridge.start() {
            updateWatcherStatus("正在监听文件事件")
        } else {
            updateWatcherStatus("无法监听截图目录")
        }
    }

    private func updateWatcherStatus(_ message: String) {
        watcherStatus = message
        statusLine.title = message
        toggle.title = isWatching ? "暂停监听" : "开始监听"
    }

    @objc func chooseFolder() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.directoryURL = directory
        panel.prompt = "选择"
        NSApp.activate(ignoringOtherApps: true)
        let complete: (NSApplication.ModalResponse) -> Void = { [weak self] response in
            guard let self, response == .OK, let path = panel.url?.path,
                  let selected = Self.validDirectory(path) else { return }
            self.directory = selected
            self.preferences.set(selected.path, forKey: "screenshotDirectory")
            self.configureWatcher()
        }
        if let window = settingsWindow?.window, window.isVisible {
            panel.beginSheetModal(for: window, completionHandler: complete)
        } else {
            panel.begin(completionHandler: complete)
        }
    }

    @objc func showSettings() {
        loginStatus = loginItem.status
        if settingsWindow == nil {
            let content = NSHostingController(rootView: ClipimgInfoSettings(app: self))
            let window = NSWindow(contentViewController: content)
            window.title = "ClipimgInfo 设置"
            window.styleMask = [.titled, .closable, .miniaturizable]
            window.setContentSize(NSSize(width: 510, height: 395))
            window.delegate = self
            window.center()
            settingsWindow = NSWindowController(window: window)
        }
        settingsWindow?.showWindow(nil)
        NSApp.activate(ignoringOtherApps: true)
        settingsWindow?.window?.makeKeyAndOrderFront(nil)
    }

    func setMenuBarVisible(_ visible: Bool) {
        preferences.set(!visible, forKey: "hideMenuBarIcon")
        menuBarVisible = visible
        statusItem.isVisible = visible
        if visible { statusItem.button?.toolTip = "ClipimgInfo" }
    }

    func setLoginItem(_ enabled: Bool) {
        loginError = nil
        loginStatus = loginItem.status
        guard enabled != isLoginItemRegistered else { return }
        do {
            if enabled { try loginItem.register() }
            else { try loginItem.unregister() }
        } catch {
            loginError = error.localizedDescription
        }
        loginStatus = loginItem.status
    }

    func setWatching(_ enabled: Bool) {
        preferences.set(!enabled, forKey: "paused")
        configureWatcher()
    }

    @objc private func toggleWatching() {
        setWatching(!isWatching)
    }

    @objc func quit() {
        bridge?.stop()
        NSApp.terminate(nil)
    }
}
