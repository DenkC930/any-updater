#!/usr/bin/env bash
set -euo pipefail

sudo bash -c '
set -euo pipefail
systemctl disable --now antigravity-update.timer 2>/dev/null || true
rm -f /etc/systemd/system/antigravity-update.service
rm -f /etc/systemd/system/antigravity-update.timer
systemctl daemon-reload
rm -f /etc/sudoers.d/antigravity-update
rm -f /usr/local/bin/antigravity-update
'

echo "已卸载 antigravity-update 及每日定时任务。"
echo "如需清理缓存与日志，可手动执行: sudo rm -rf /var/cache/antigravity-updater /var/log/antigravity-update.log /opt/.Antigravity.staged"
