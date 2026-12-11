# OpenWrt 多机型固件构建工程（ImmortalWrt 24.10.1 + OpenSurge + MaoFan + TurboACC）

基于 [meotao/Beeconmini-seed-ac2](https://github.com/meotao/Beeconmini-seed-ac2) 升级重构的模块化 OpenWrt 固件构建工程。

## 支持设备矩阵

| 设备标识 | 目标平台 | 输出主镜像 | Kernel Vermagic | 阶段定位 |
| --- | --- | --- | --- | --- |
| `seed-ac2` | `mediatek/filogic` (MT7981B, 无 Wi-Fi, RTL8373 + PoE) | `*-beeconmini_seed-ac2-squashfs-sysupgrade.bin` | `f2c63d42896f12da2b55f2c2b626e7be` | 阶段一默认构建 |
| `rax3000m-emmc` | `mediatek/filogic` (MT7981B, Wi-Fi 6, 64G eMMC) | `*-cmcc_rax3000m-squashfs-sysupgrade.itb` + eMMC 引导件 | `f2c63d42896f12da2b55f2c2b626e7be` | 阶段二扩展 |
| `x86-64` | `x86/64` (BIOS + UEFI 双启动) | `*-generic-squashfs-combined-efi.img.gz` 等 | `a99af258b23725bab7a4c5448b90efca` | 阶段二扩展 |

## 核心软件栈

- **源码基线**：`BeeconMini/immortalwrt` (`9d076a1`，ImmortalWrt 24.10.1 / Linux 6.6.86)
- **默认主题**：`huladabang/luci-theme-maofan` (`v1.2.0`，含 `luci-theme-maofan`、`luci-app-maofan`、`maofan-data`、`maofan-stun`)，首次开机自动激活为默认主题
- **透明代理**：自研 `meotao/opensurge-router` (`v0.1.1`)，全内置 `opensurge-openwrt` + `mihomo` + 7 页 LuCI + `kmod-nft-tproxy` + `kmod-nf-conntrack-netlink`
- **网络加速**：`chenmozhijin/turboacc` **2026-04 编译通过锁版**（`LUCI=2846e3eb85258ac9783d34ee6dda3e8e0644555c`，`PACKAGE=a82479aaebb34c90134d66be2200a9dd50f469fb`）
- **其他内置**：`dnsmasq-full`、OpenAppFilter (`OAF`)、`nlbwmon`、`vlmcsd`、`ttyd`（移入服务菜单）、`iStore`、`filemanager`、`autoreboot`
- **默认地址**：LAN IP `192.168.88.1`，无密码

## 仓库前置配置（私有仓令牌）

`meotao/opensurge-router` 当前为私有仓库。在 GitHub Actions 中构建前，需在目标仓库 **Settings → Secrets and variables → Actions** 中添加只读 Fine-grained PAT：

- Secret 名称：`OPENSURGE_REPO_TOKEN`
- 最小权限：`meotao/opensurge-router` 的 `Contents: Read-only`

若在本地已有 OpenSurge 源码目录，可通过环境变量直连跳过远程拉取：

```bash
OPENSURGE_LOCAL_DIR=/Volumes/data/cindy/opensurge-router bash scripts/integrate-packages.sh /workdir/openwrt
```

## 本地门禁校验

```bash
bash scripts/verify-repo.sh
```
