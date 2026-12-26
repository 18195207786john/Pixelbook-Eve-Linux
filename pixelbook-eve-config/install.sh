#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ $EUID -ne 0 ]]; then
  echo "请使用 sudo 运行安装脚本: sudo bash $0" >&2
  exit 1
fi

echo "=== 2017 Google Pixelbook (eve) Linux 内核与硬件配置安装器 ==="

# 1. Install compiled Pixelbook kernel .deb packages if present
DEB_FILES=("$SCRIPT_DIR"/linux-*.deb)
if [[ -e "${DEB_FILES[0]}" ]]; then
  echo "[1/5] 正在安装 Pixelbook (eve) 专用 Linux 内核..."
  dpkg -i "$SCRIPT_DIR"/linux-*.deb || apt-get install -f -y
else
  echo "[1/5] 当前目录未发现 .deb 内核包，跳过内核安装，仅应用硬件驱动配置。"
fi

# 2. Keyboard top-row mapping (hwdb)
echo "[2/5] 正在配置 Pixelbook 顶部功能键映射..."
mkdir -p /etc/udev/hwdb.d
cp -f "$SCRIPT_DIR/udev/61-eve-keyboard.hwdb" /etc/udev/hwdb.d/61-eve-keyboard.hwdb
systemd-hwdb update
udevadm trigger

# 3. Display & keyboard backlight
echo "[3/5] 正在配置屏幕背光 (i915 DPCD) 与键盘背光权限..."
mkdir -p /etc/modprobe.d /etc/udev/rules.d
cp -f "$SCRIPT_DIR/modprobe/i915-eve.conf" /etc/modprobe.d/i915-eve.conf
cp -f "$SCRIPT_DIR/udev/90-eve-backlight.rules" /etc/udev/rules.d/90-eve-backlight.rules
install -m 755 "$SCRIPT_DIR/bin/pixelbook-kbd-backlight" /usr/local/bin/pixelbook-kbd-backlight
if [[ -n "${SUDO_USER:-}" ]]; then
  usermod -aG video "$SUDO_USER" || true
fi
udevadm control --reload-rules
udevadm trigger

# 4. GRUB kernel parameters
echo "[4/5] 正在更新 GRUB 内核启动参数..."
if [[ -f /etc/default/grub ]]; then
  if ! grep -q "enable_dpcd_backlight=1" /etc/default/grub; then
    sed -i 's/GRUB_CMDLINE_LINUX_DEFAULT="\([^"]*\)"/GRUB_CMDLINE_LINUX_DEFAULT="\1 i915.enable_dpcd_backlight=1"/' /etc/default/grub
    update-grub || true
  fi
fi

# 5. Optional audio firmware setup
echo "[5/5] 硬件基础配置完成！"
echo "如需一键提取并安装 Pixelbook 扬声器/麦克风音频 DSP 固件，请运行："
echo "  sudo bash $SCRIPT_DIR/scripts/pixelbook-audio-setup.sh"
echo "完成后请重启 Pixelbook！"
