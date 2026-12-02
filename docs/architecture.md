# 架构与兼容性

## 模块

`ClipimgInfo` 管理菜单栏、设置窗口、监听状态和截图保存目录。`ScreenshotEvents` 通过 FSEvents 订阅选定的目录树，`ClipboardBridge` 从这些事件启动匹配并负责重新发布。桥接模块由 `ScreenshotMatcher` 对比原始数据。`ClipboardFixture` 是测试专用的独立写入进程。

## 接收与匹配

新建、重命名或修改图像文件的事件提供候选路径。FSEvents 报告事件丢失时，桥接器会用近期文件重新扫描目录。桥接器只接收单个剪贴板项，要求它同时有 PNG 和 TIFF，且没有文件 URL、纯文本或用于标记特殊来源的类型。保存与复制可以按任意顺序发生，每批事件最多触发六次尝试。找到某个剪贴板项和监听开启后创建的近期常规文件之间的唯一字节匹配后，桥接器才发布更新。

关闭监听或切换目录会撤销原来的事件订阅和在途匹配。监听目录被移动后，设置窗口显示目录不可用。用户可以重新选择保存目录。

ClipimgInfo 用目录和字节相等判断匹配。MacShot 4.4.0 的截图项本身没有可用于确认写入进程的来源标记。选择 MacShot 专用的保存目录能缩小候选范围。 [MacShot 4.4.0 剪贴板实现](https://github.com/sw33tLie/macshot/blob/v4.4.0/macshot/Services/ImageEncoder.swift#L216-L279)

## 发布与历史记录

桥接器准备一个包含全部原始类型和字节的新项，把 `public.file-url` 追加到其中，并用 `x.nspasteboard.ModifiedType` 携带旧的 `changeCount`。发布前复核文件状态和剪贴板版本。核对版本和取得写入所有权是两个 AppKit 操作，其他进程仍可能在两者之间写入剪贴板。 [Apple 的剪贴板所有权文档](https://developer.apple.com/documentation/appkit/nspasteboard/changecount)

Maccy 2.8.0 使用修改标记查找已记录的原写入。找到时替换该条历史，找不到时收录带 URL 的版本。插入或替换后，该记录可继续包含图片数据和引用。 [Maccy 的历史处理源码](https://github.com/p0deje/Maccy/blob/2.8.0/Maccy/Observables/History.swift#L161-L200)

所有匹配在本机进行。文件 URL 的寿命取决于 MacShot 保存的原文件。接收应用自行选择读取图片或文件引用，具体兼容性以 [实机验证范围](testing.md#实机验证)为准。

## 登录项与设置入口

登录项以 `SMAppService.mainApp` 的注册和授权状态为准。登录时由系统在后台启动应用并读取菜单栏偏好。主动重新打开应用时会恢复图标，再打开设置窗口。 [Apple Service Management](https://developer.apple.com/documentation/servicemanagement/smappservice)
