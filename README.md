# 快捷启动

简体中文 | [English](README_EN.md)

> 一个轻量的 macOS 菜单栏快捷启动器，用全局快捷键打开、聚焦或隐藏常用 App。

## 简介

快捷启动是一个原生 macOS 小工具，用来替代 Karabiner / Raycast / shell 脚本拼接出来的 App 切换链路。它常驻菜单栏，不占 Dock，通过 `CGEventTap` 监听全局快捷键，并使用 `NSWorkspace` / `NSRunningApplication` 直接启动、激活或隐藏 App。

默认配置包含 `PageDown` 切换 Ghostty，你也可以在中文设置界面中添加更多 App 映射。

## 功能特性

- 菜单栏常驻，不占 Dock
- 关闭设置窗口后继续监听快捷键
- 添加、删除、启用或禁用 App 快捷键
- 选择 `.app` 并自动读取 Bundle ID
- 录制全局快捷键，支持 PageDown 等无修饰键功能键
- 动作支持：切换、激活、启动、隐藏
- 高级设置支持防抖和是否拦截原按键
- 配置保存到本机 JSON 文件
- 支持开机启动开关
- 打包产物包含 App 图标资源

## 截图

![快捷启动设置界面预览](docs/screenshots/hero.png)

## 环境要求

- macOS 14 或更高版本
- Xcode 26 / Swift 6 工具链（开发构建）
- 使用全局快捷键监听需要辅助功能权限

## 安装

推荐从 GitHub Release 下载最新版：

[下载 AppHotkeyTool-v0.1.0-macos-arm64.zip](https://github.com/prozacLaputa/AppHotkeyTool/releases/download/v0.1.0/AppHotkeyTool-v0.1.0-macos-arm64.zip)

下载后解压，将 `快捷启动.app` 拖入“应用程序”文件夹并打开。首次运行后，请到：

```text
系统设置 -> 隐私与安全性 -> 辅助功能
```

添加并勾选打包后的 `快捷启动.app`。

## 使用

启动后，菜单栏会出现键盘图标。点击图标可以：

- 打开快捷启动
- 重新载入配置
- 退出

常用配置流程：

1. 点击菜单栏图标，选择“打开快捷启动”。
2. 点击“添加 App”。
3. 选择一个 `.app`。
4. 录制快捷键。
5. 选择动作：切换、激活、启动或隐藏。
6. 点击“保存”。

默认配置文件位置：

```text
~/Library/Application Support/AppHotkeyTool/config.json
```

## 快捷键

| 默认快捷键 | 动作 | 目标 |
| --- | --- | --- |
| PageDown | 切换 | Ghostty |

字母、数字和普通符号键建议搭配 Command / Option / Control / Shift 使用；功能键和导航键可以单独作为全局快捷键。

## 开发

```sh
swift build
swift test
swift run AppHotkeyTool
scripts/package_app.sh
```

开发说明：

- `dist/`、`.build/`、`.swiftpm/` 是构建产物，不进入公开仓库。
- 打包脚本会编译 `Assets.xcassets`，生成 `Assets.car` 和 App 图标资源。
- 该工具不是完整 Karabiner 替代品，不做 HID 重映射，也不模拟虚拟键盘。

## 更新日志

见 [CHANGELOG.md](CHANGELOG.md)。

## 许可证

本项目使用 MIT License。
