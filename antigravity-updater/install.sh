#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_USER="${SUDO_USER:-$(id -un)}"
if [[ "$TARGET_USER" == "root" ]]; then
  echo "ERROR: 请使用普通用户执行 ./install.sh（需要时会通过 sudo 提权）。" >&2
  exit 1
fi
TARGET_UID="$(id -u "$TARGET_USER")"

tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

sed -e "s/^readonly DESKTOP_USER=.*/readonly DESKTOP_USER=\"${TARGET_USER}\"/" \
    -e "s/^readonly DESKTOP_UID=.*/readonly DESKTOP_UID=\"${TARGET_UID}\"/" \
    "${SCRIPT_DIR}/antigravity-update" > "${tmpdir}/antigravity-update"

sed "s/@USER@/${TARGET_USER}/g" "${SCRIPT_DIR}/sudoers/antigravity-update" > "${tmpdir}/sudoers"

sudo bash -c "
set -euo pipefail
install -o root -g root -m 0755 '${tmpdir}/antigravity-update' /usr/local/bin/antigravity-update
visudo -cf '${tmpdir}/sudoers'
install -o root -g root -m 0440 '${tmpdir}/sudoers' /etc/sudoers.d/antigravity-update
install -o root -g root -m 0644 '${SCRIPT_DIR}/systemd/antigravity-update.service' /etc/systemd/system/antigravity-update.service
install -o root -g root -m 0644 '${SCRIPT_DIR}/systemd/antigravity-update.timer' /etc/systemd/system/antigravity-update.timer
systemctl daemon-reload
systemctl enable --now antigravity-update.timer
"

echo "安装完成！当前配置用户: ${TARGET_USER} (uid=${TARGET_UID})"
echo "运行 'antigravity-update --check' 可立即检查版本。"
