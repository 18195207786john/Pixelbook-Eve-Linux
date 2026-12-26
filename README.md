# Pixelbook-Eve-Linux (2017 Google Pixelbook)

专为 **2017 款 Google Pixelbook (`eve`)**（已刷 MrChromebox UEFI 固件）定制的 Linux 内核与硬件驱动配置包。

## 包含内容
- **专用 Linux 内核（`.deb`）**：基于主线 Linux 内核，内置 ChromeOS EC、键盘背光、Intel Kaby Lake i915、SST/AVS 音频编解码器（`rt5514` / `rt5663` / `max98927`）、Wacom 触控屏与手写笔、Intel Wi-Fi/蓝牙、360° 平板模式传感器等全部驱动，并精简无关服务器硬件驱动以加快启动。
- **硬件驱动配置包（`pixelbook-eve-config`）**：
  - `61-eve-keyboard.hwdb`：顶部功能键（返回/前进/刷新/全屏/概览/亮度/音量）完美映射
  - `i915-eve.conf`：开启 `enable_dpcd_backlight=1` 解决屏幕亮度无法调节问题
  - `pixelbook-kbd-backlight`：键盘背光调节工具与 `udev` 权限规则
  - `pixelbook-audio-setup.sh`：一键从官方 ChromeOS `eve` 恢复镜像提取并安装声卡 DSP 固件

## 使用方法（在 Pixelbook 的 Ubuntu / Debian 系统中运行）
1. 从本仓库 [Releases](https://github.com/18195207786john/Pixelbook-Eve-Linux/releases) 下载最新编译好的 `linux-image-*.deb`、`linux-headers-*.deb` 和 `pixelbook-eve-config.tar.gz`。
2. 解压并运行一键安装：
   ```bash
   tar xzf pixelbook-eve-config.tar.gz
   cp linux-*.deb pixelbook-eve-config/
   cd pixelbook-eve-config
   sudo bash install.sh
   ```
3. （可选）一键修复声卡扬声器/麦克风：
   ```bash
   sudo bash scripts/pixelbook-audio-setup.sh
   ```
4. 重启 Pixelbook，在 GRUB 中选择 `-pixelbook-eve` 内核启动即可！
