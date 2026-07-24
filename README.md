# Emacs Global Keys for Windows

一套基于 AutoHotkey v2 的 Windows 全局快捷键配置，把常用 Emacs 编辑键和 macOS 风格的 `Command` 快捷键带到 Windows。

## 功能

- Emacs 光标移动与编辑：`Ctrl+A/E/B/F/P/N/K/W/Y` 等
- macOS 风格操作：`Command/Win+C/V/N/O/S/W/Q` 等
- `Command/Win+4` 局部截图
- `Command/Win+5` 开始或停止录制当前应用
- `Command/Win+Space` 打开 PowerToys Command Palette
- `Ctrl+Space` 切换输入法
- 屏蔽单独按下 `Command/Win`，避免误触开始菜单
- 登录 Windows 后自动启动
- `Ctrl+Alt+F12` 随时暂停或恢复全部映射

完整键位参见 [SHORTCUTS.txt](SHORTCUTS.txt)。

## 安装

支持 64 位 Windows 10/11。

1. 点击 GitHub 页面上的 **Code → Download ZIP**。
2. 解压下载的 ZIP。
3. 双击 `install.cmd`。

安装器会把运行文件复制到 `%LOCALAPPDATA%\EmacsGlobalKeys`，创建当前用户的登录启动项，并立即启动快捷键。

仓库内附带 AutoHotkey v2.0.26 的 64 位运行文件，来源为 AutoHotkey 官方发布版。对应许可证见 [third-party/AutoHotkey-LICENSE.txt](third-party/AutoHotkey-LICENSE.txt)。

## PowerToys Command Palette

`Command/Win+Space` 会发送当前 PowerToys Command Palette 的默认激活键 `Win+Alt+Space`。因此：

- 需要安装并启用 Microsoft PowerToys Command Palette。
- 如果你修改了 Command Palette 的激活键，请同步修改 `OpenCommandPalette()` 函数。

`Ctrl+Space` 仍发送系统的 `Win+Space`，用于切换输入语言。

## 注意

- Windows 键就是 Mac 键盘连接到 Windows 后的 `Command` 键。
- 发生冲突时，本配置中的 Emacs/macOS 含义优先。
- Windows Terminal、PowerShell、cmd 和 Emacs 本体保留原生 Emacs/readline 编辑行为；全局 macOS 风格组合键仍然可用。
- Windows 安全组合键（例如 `Ctrl+Alt+Delete`）无法被普通应用覆盖。
- Xbox Game Bar 录屏通常只支持应用窗口，不能录制部分桌面或文件管理器界面。
- 以管理员身份运行的应用可能不会接收普通权限脚本发出的快捷键。

## 卸载

双击 `uninstall.cmd`。它会停止快捷键、移除登录启动项，并删除 `%LOCALAPPDATA%\EmacsGlobalKeys`。

## 自定义

编辑 `EmacsGlobalKeys.ahk` 后重新运行 `install.cmd`。AutoHotkey v2 热键符号：

- `^`：Ctrl
- `!`：Alt
- `+`：Shift
- `#`：Win / Command

## License

本仓库中的配置和安装脚本采用 [MIT License](LICENSE)。AutoHotkey 运行文件采用其自己的许可证。
