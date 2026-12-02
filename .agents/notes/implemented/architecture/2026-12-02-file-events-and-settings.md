# Agent Note: 文件事件触发和后台应用设置

Status: implemented

## Problem

定时查询剪贴板会在没有截图时持续唤醒进程。随着 ClipimgInfo 增加登录时启动和菜单栏显示偏好，用户也需要一种明确的后台设置入口。

## Decision

用 FSEvents 订阅 MacShot 选定的目录树。通常只比较事件提供的文件，事件丢失时扫描近期文件。每批事件只在有限窗口内检查剪贴板，并继续以字节匹配、文件状态和剪贴板的 `changeCount` 保护发布过程。 [架构](../../../../docs/architecture.md#接收与匹配)

登录时启动使用 `SMAppService.mainApp`，设置窗口显示系统报告的登录项状态。菜单栏可独立隐藏，主动重新打开应用时按 MacShot 的方式恢复图标并打开设置。 [设置说明](../../../../README.zh.md#设置)

## Alternatives considered

- 固定间隔查询剪贴板，能覆盖无落盘复制且会持续产生空闲唤醒。
- 全局键盘监听可以观察到某些复制按键，需要额外权限，也无法覆盖通过菜单或异步代码完成的截图复制。
- 自行写入 LaunchAgent 文件会留下应用负责清理和兼容的注册状态。macOS 的登录项服务提供了系统管理的状态与授权入口。

## Consequences

监听范围以本机选定目录的文件事件为限。单独复制一张历史图片没有新文件事件时，ClipimgInfo 不会补 URL。系统登录项授权继续由用户控制。 [测试指南](../../../../docs/testing.md)
