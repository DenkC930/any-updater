# Google Antigravity Linux 自动更新助手

适用于 Deepin / Debian 系 Linux 的 Google Antigravity 桌面端（及 `agy` CLI）官方更新工具与每日自动定时任务。

## 功能特性

- **直连官方源**：从 `https://antigravity.google/download/?os=linux` 解析最新 `Antigravity.tar.gz` 下载地址，不依赖第三方 APT 源。
- **精准版本对比**：直接解析 `/opt/Antigravity/resources/app.asar` 中的实际版本号进行语义版本比较。
- **后台暂存 + 原子替换**：
  - 当 Antigravity 正在运行时（`--auto` 模式），仅下载、校验并解压暂存到 `/opt/.Antigravity.staged`，不强行关闭当前会话，同时发送桌面通知提醒。
  - 下次开机（开机 90 秒后）或退出后手动运行 `antigravity-update`，即可秒级原子替换 `/opt/Antigravity`，自动修复 `chrome-sandbox` (`4755`) 权限，失败时自动回滚。
- **同步更新 CLI**：若检测到 `~/.local/bin/agy`，会一并触发 `agy update`。
- **每日自动检查**：通过 `systemd` timer 每天 `10:00`（含随机延迟与 `Persistent=true` 错过补跑）及开机 90 秒后自动检查。

## 目录说明

```text
antigravity-updater/
├── antigravity-update                # 主更新脚本（安装至 /usr/local/bin/antigravity-update）
├── systemd/
│   ├── antigravity-update.service    # systemd 服务单元
│   └── antigravity-update.timer      # systemd 定时器（每日 10:00 + 开机 90s）
├── sudoers/
│   └── antigravity-update            # 免密执行 sudoers 模板
├── install.sh                        # 一键部署脚本
├── uninstall.sh                      # 一键卸载脚本
└── README.md
```

## 快速安装

```bash
cd antigravity-updater
./install.sh
```

`install.sh` 会自动将 `DESKTOP_USER` 替换为当前执行安装的普通用户（默认为 `SUDO_USER` 或当前用户），并完成以下部署：
1. 安装 `/usr/local/bin/antigravity-update`
2. 配置 `/etc/sudoers.d/antigravity-update` 免密规则
3. 启用 `antigravity-update.timer`

## 常用命令

```bash
# 仅检查本地版本、官方最新版本与暂存状态
antigravity-update --check

# 手动升级（若当前正在运行则会暂存就绪并提示退出后执行）
antigravity-update

# 优雅关闭当前 Antigravity 窗口后立即升级
antigravity-update --kill

# 强制重新下载并覆盖当前版本
antigravity-update --force

# 查看定时器状态与更新日志
systemctl list-timers antigravity-update.timer
tail -n 30 /var/log/antigravity-update.log
```

## 卸载

```bash
cd antigravity-updater
./uninstall.sh
```
