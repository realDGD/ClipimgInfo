# 架构与兼容性

## 模块

`ClipimgInfo` 管理菜单栏、暂停状态和截图保存目录。`ClipboardBridge` 读取系统剪贴板并负责重新发布。桥接模块通过 `ScreenshotMatcher` 在所选目录对比原始数据。`ClipboardFixture` 是测试专用的独立写入进程。

## 接收与匹配

桥接器只接收单个剪贴板项，要求它同时有 PNG 和 TIFF，且没有文件 URL、纯文本或用于标记特殊来源的类型。保存与复制可能异步完成，短时间内会重试匹配。匹配要求选定目录中的一个近期创建并修改的常规文件与对应剪贴板表示逐字节相同。找不到唯一匹配时，桥接器跳过这次更新。

ClipimgInfo 用目录和字节相等判断匹配。MacShot 4.4.0 的截图项本身没有可用于确认写入进程的来源标记。选择 MacShot 专用的保存目录能缩小候选范围。 [MacShot 4.4.0 剪贴板实现](https://github.com/sw33tLie/macshot/blob/v4.4.0/macshot/Services/ImageEncoder.swift#L216-L279)

## 发布与历史记录

桥接器准备一个包含全部原始类型和字节的新项，把 `public.file-url` 追加到其中，并用 `x.nspasteboard.ModifiedType` 携带旧的 `changeCount`。发布前复核文件状态和剪贴板版本。核对版本和取得写入所有权是两个 AppKit 操作，其他进程仍可能在两者之间写入剪贴板。 [Apple 的剪贴板所有权文档](https://developer.apple.com/documentation/appkit/nspasteboard/changecount)

Maccy 2.8.0 使用修改标记查找已记录的原写入。找到时替换该条历史，找不到时收录带 URL 的版本。插入或替换后，该记录可继续包含图片数据和引用。 [Maccy 的历史处理源码](https://github.com/p0deje/Maccy/blob/2.8.0/Maccy/Observables/History.swift#L161-L200)

所有匹配在本机进行。文件 URL 的寿命取决于 MacShot 保存的原文件。接收应用自行选择读取图片或文件引用，具体兼容性以 [实机验证范围](testing.md#实机验证)为准。
