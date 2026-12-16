# 冒泡 Lite

> 只留一张卡片：来消息，右上角提醒。

冒泡 Lite 是「冒泡」的精简版。它只做一件事——微信、企业微信、飞书、钉钉、QQ 来新消息时，在屏幕右上角滑出一张 macOS 风格的毛玻璃卡片；点一下卡片，对应的聊天窗口就到最前面，也可以给每个应用绑一个唤起快捷键。

和完整版的区别只有一处：**底部 Dock 栏整套功能被移除**（常驻长条、图标拖拽排序、开始 / 此电脑 / 回收站 / 设置 / 资源管理器系统项、应用栏登记、隐藏任务栏）。卡片、设置、托盘、系统通知监听都和完整版一致。

单文件 C# WinForms，不需要任何运行库。

## 下载安装

最新版：[冒泡Lite-1.0.1.zip](https://github.com/sujian159/bubble-lite/releases/latest/download/bubble-lite-1.0.1.zip) ｜ [所有版本](https://github.com/sujian159/bubble-lite/releases)

双击 `冒泡Lite安装程序.exe`，点「安装」：

- 程序装到 `%LOCALAPPDATA%\Programs\冒泡Lite`
- 建开始菜单和桌面快捷方式
- 写开机自启（值名 `冒泡Lite`，和完整版互不影响）
- 装完启动，托盘（右下角 ^）出现「冒泡 Lite」图标

可以和完整版「冒泡」同时安装、同时运行：程序目录、配置目录、进程名、自启项都分开。

## 用法

- 托盘图标左键双击：弹一张演示卡片
- 托盘图标右键：显示演示卡片 / 设置… / 暂停提醒 / 开机启动 / 打开数据目录 / 清空历史 / 关于 / 退出
- 设置窗口四页：通用、外观、唤醒、关于
- 本地调试：`http://127.0.0.1:8757/demo?app=wecom`（`wechat` / `wecom` / `feishu` / `dingtalk` / `qq`）

## 配置文件

```
%LOCALAPPDATA%\冒泡Lite\config.json   设置
%LOCALAPPDATA%\冒泡Lite\items.json    最近提醒历史
%LOCALAPPDATA%\冒泡Lite\host.log      运行日志
```

## 1.0.1 修复

- **点卡片唤起新版客户端后窗口卡住、点不动**：改用程序自带的唤出快捷键，不再从外部强行显示窗口。新版聊天客户端被外部显示后会一直以为自己还在托盘里，画面和输入都停住——窗口出来了，点哪都没反应。
- 五家内置了唤出快捷键的即时通讯客户端统一走这条路径，唤起失败也不再退回强硬显示，而是改点托盘图标，让程序自己走出来。
- 浏览器、编辑器这类普通程序不受影响，仍走原来的快速显示路径。

## 1.0.0 首版

从完整版 2.5.16 复制，整段移除 Dock：`DockEntry`、`DockScan`、`DockForm`、`DockManager` 四个类约 2050 行，外加设置页 Dock 选项卡、配置里的 7 个 `dock_*` 字段、启动与托盘流程里的调用。

## 构建

```powershell
pwsh -File build.ps1              # 编译 + 部署 + 启动
pwsh -File build.ps1 -Pack        # 另外打一份 zip 到桌面
```

主程序源码在 `host\InfoAlertHost.cs`，安装器在 `tools\BubbleSetup.cs`。