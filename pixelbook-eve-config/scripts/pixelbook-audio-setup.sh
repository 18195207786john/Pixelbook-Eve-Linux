#!/usr/bin/env bash
set -euo pipefail

# Extract official Google Pixelbook (eve) ChromeOS audio DSP firmware
# Required for speaker / headphone / mic audio on Linux

if [[ $EUID -ne 0 ]]; then
  echo "请使用 sudo 运行此脚本: sudo bash $0" >&2
  exit 1
fi

WORKDIR=$(mktemp -d /tmp/eve-audio.XXXXXX)
trap 'losetup -D 2>/dev/null || true; umount "$WORKDIR/mnt" 2>/dev/null || true; rm -rf "$WORKDIR"' EXIT

echo "[1/4] 正在获取 Google 官方 Pixelbook (eve) 恢复镜像信息..."
EVE_URL=$(python3 -c '
import json, urllib.request
req = urllib.request.urlopen("https://dl.google.com/dl/edgedl/chromeos/recovery/recovery.json", timeout=20)
data = json.load(req)
for item in data:
    if item.get("hwidmatch", "").startswith("^EVE") or "eve" in item.get("file", "").lower():
        print(item["url"])
        break
')

if [[ -z "$EVE_URL" ]]; then
  echo "未能从 recovery.json 找到 eve 镜像地址" >&2
  exit 1
fi

echo "[2/4] 正在下载恢复镜像（约 1-2 GB，仅用于提取 4 个音频固件，完成后会自动删除）..."
curl -fL "$EVE_URL" -o "$WORKDIR/eve.bin.zip"
unzip -q "$WORKDIR/eve.bin.zip" -d "$WORKDIR"
BIN_FILE=$(find "$WORKDIR" -maxdepth 1 -name '*.bin' | head -n1)

echo "[3/4] 正在挂载 ChromeOS ROOT-A 分区并提取音频固件..."
mkdir -p "$WORKDIR/mnt"
LOOP_DEV=$(losetup --show -fP "$BIN_FILE")
mount -o ro "${LOOP_DEV}p3" "$WORKDIR/mnt"

mkdir -p /lib/firmware/intel /opt/google/dsm
cp -f "$WORKDIR/mnt/lib/firmware/9d71-GOOGLE-EVEMAX-0-tplg.bin" /lib/firmware/
cp -f "$WORKDIR/mnt/lib/firmware/dsp_lib_dsm_core_spt_release.bin" /lib/firmware/
cp -f "$WORKDIR/mnt/lib/firmware/intel/dsp_fw_C75061F3-F2B2-4DCC-8F9F-82ABB4131E66.bin" /lib/firmware/intel/
cp -f "$WORKDIR/mnt/opt/google/dsm/dsmparam.bin" /opt/google/dsm/

umount "$WORKDIR/mnt"
losetup -d "$LOOP_DEV"

echo "[4/4] 完成！已安装 Pixelbook (eve) 音频 DSP 固件，请重启系统生效。"
