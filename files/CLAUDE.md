module: files/
level: L2
parent: ../CLAUDE.md
members:
  etc/: 固件配置覆盖目录，含 uci-defaults/（MaoFan 默认主题、uhttpd 上传修复、Aethersailor IPv6、OPKG 初始源）、opkg/mirrors.list（7 镜像候选池）与 hotplug.d/iface/96-opkg-mirror（WAN 联网触发选源）
  usr/: 固件运行期工具目录，含 sbin/opkg-select-mirror（并行测速并原子切换最快 OPKG 镜像源）
protocol: [PROTOCOL]: 变更时更新此头部，然后检查 CLAUDE.md
