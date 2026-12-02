# Agent Note: 复用截图原文件并关联 Maccy 历史

Status: implemented

## Problem

MacShot 从截图剪贴板移除文件引用后，依赖文件 URL 的选择窗口失去了 `⌘V` 定位能力。另存一份截图产生额外文件，重新发布时加上自动生成标记又可能让 Maccy 漏掉整条记录。 [MacShot #442](https://github.com/sw33tLie/macshot/issues/442)

## Decision

ClipimgInfo 使用与剪贴板图片逐字节匹配的现存截图，重新发布带文件 URL 和旧 `changeCount` 的新项。Maccy 使用专门的修改类型处理这次更新。 [运行行为](../../../../docs/architecture.md#发布与历史记录) · [剪贴板工具间约定](https://github.com/p0deje/Maccy/issues/429#issuecomment-1182575226)

## Alternatives considered

- 原地追加类型。独立进程在命名剪贴板实验中无法修改原写入进程的项。
- 在 Maccy 忽略 MacShot。Maccy 的应用过滤查询当前前台程序，筛选结果会随焦点改变。 [Maccy 2.8.0](https://github.com/p0deje/Maccy/blob/2.8.0/Maccy/Clipboard.swift#L159-L192)
- 等待 MacShot 原生选项。上游在 #447 跟踪保存后附加文件 URL。 [MacShot #447](https://github.com/sw33tLie/macshot/issues/447)

## Consequences

现有图片字节和文件可直接复用。系统仍观察到第二次剪贴板发布，Maccy 可以把两次写入关联到一条历史。以 [实机验证](../../../../docs/testing.md#实机验证)检验安装环境中的记录数、图片预览和文件选择结果。
