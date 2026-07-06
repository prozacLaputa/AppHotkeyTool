# 更新日志

本文件记录本项目所有值得关注的变更。

格式基于 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/)，并遵循 [语义化版本](https://semver.org/lang/zh-CN/)。

## [Unreleased]

## [0.1.0] - 2026-07-06

### 新增

- 新增 macOS 菜单栏快捷启动器。
- 支持添加 App、录制快捷键、配置动作和保存本地 JSON 配置。
- 默认支持 `PageDown` 切换 Ghostty。
- 支持辅助功能权限提示、开机启动开关、关闭窗口后继续监听。
- 新增 App 图标资源和本地打包脚本。

### 变更

- 以菜单栏入口作为主线形态，不占用 Dock。

### 修复

- 修复打包产物缺少图标资源的问题。
