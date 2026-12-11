module: configs/common/
level: L2
parent: ../CLAUDE.md
members:
  base.config: 全机型通用应用栈，声明 dnsmasq-full、MaoFan 4 包、OpenSurge 与 TPROXY 依赖、TurboACC、OAF、nlbwmon、vlmcsd 与基础工具
  sfe.config: TurboACC Shortcut-FE 可选叠加片段，启用 kmod-shortcut-fe、kmod-shortcut-fe-cm 与 kmod-fast-classifier
protocol: [PROTOCOL]: 变更时更新此头部，然后检查 CLAUDE.md
