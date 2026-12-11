module: configs/common/
level: L2
parent: ../CLAUDE.md
members:
  base.config: 全机型通用应用栈，声明 dnsmasq-full、MaoFan 4 包、OpenSurge 与 OpenClash 共存备份、TurboACC、OAF、nlbwmon、vlmcsd 与基础工具
  sfe.config: TurboACC Shortcut-FE CM 可选叠加片段，启用 kmod-shortcut-fe 与 kmod-shortcut-fe-cm（与 fast-classifier 互斥）
protocol: [PROTOCOL]: 变更时更新此头部，然后检查 CLAUDE.md
