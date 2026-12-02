import ServiceManagement
import SwiftUI

struct ClipimgInfoSettings: View {
    @ObservedObject var app: AppDelegate

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—"
    }

    var body: some View {
        Form {
            Section("启动与显示") {
                // Explicit closures avoid a Swift 6.1 IRGen crash when converting a method to a Binding setter.
                Toggle("登录时启动", isOn: Binding(
                    get: { app.isLoginItemRegistered }, set: { app.setLoginItem($0) }
                ))
                if app.loginStatus == .requiresApproval {
                    Button("在系统设置中检查登录项") { SMAppService.openSystemSettingsLoginItems() }
                }
                if let error = app.loginError {
                    Text(error).foregroundStyle(.red).font(.callout)
                }
                Toggle("显示在菜单栏", isOn: Binding(
                    get: { app.menuBarVisible }, set: { app.setMenuBarVisible($0) }
                ))
                if !app.menuBarVisible {
                    Text("若要再次显示图标，请重新启动 ClipimgInfo（运行 clipimginfo）。")
                        .foregroundStyle(.secondary)
                        .font(.callout)
                }
            }
            Section("MacShot") {
                Toggle("监听截图目录", isOn: Binding(
                    get: { app.isWatching }, set: { app.setWatching($0) }
                ))
                .disabled(app.directory == nil)
                LabeledContent("截图目录") {
                    Text(app.directory?.abbreviatingWithTildeInPath ?? "未选择")
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .truncationMode(.middle)
                        .textSelection(.enabled)
                }
                Button("选择保存目录…") { app.chooseFolder() }
                LabeledContent("状态", value: app.watcherStatus)
            }
            Section {
                LabeledContent("版本", value: version)
                Button("退出 ClipimgInfo") { app.quit() }
            }
        }
        .formStyle(.grouped)
    }
}

private extension URL {
    var abbreviatingWithTildeInPath: String { (path as NSString).abbreviatingWithTildeInPath }
}
