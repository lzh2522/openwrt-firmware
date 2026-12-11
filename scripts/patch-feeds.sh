#!/usr/bin/env bash
# [INPUT]: 依赖 scripts/versions.env 与 scripts/patch-ttyd-menu.py；参数为 <openwrt_dir>
# [OUTPUT]: 更新安装 OpenWrt feeds 并修补 Rust、libxcrypt、sbwml golang 与 ttyd 菜单归位
# [POS]: scripts/ 的 feeds 更新与已知构建缺陷修补器
# [PROTOCOL]: 变更时更新此头部，然后检查 CLAUDE.md

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/versions.env
source "${SCRIPT_DIR}/versions.env"

OPENWRT_DIR="$(cd "${1:?Usage: patch-feeds.sh <openwrt_dir>}" && pwd)"
cd "${OPENWRT_DIR}"

echo "=== 更新并安装 feeds ==="
if ! grep -q "istore" feeds.conf.default; then
  echo "src-git istore ${ISTORE_FEED_URL}" >> feeds.conf.default
fi

./scripts/feeds update -a
./scripts/feeds install -a

echo "=== Patch A: Rust download-ci-llvm=false ==="
RUST_MK="feeds/packages/lang/rust/Makefile"
if [ -f "${RUST_MK}" ]; then
  sed -i 's/download-ci-llvm=true/download-ci-llvm=false/g' "${RUST_MK}"
  echo "✓ Rust patched"
fi

echo "=== Patch B: libxcrypt ${LIBXCRYPT_VERSION} + PKG_FORTIFY_SOURCE:=0 ==="
LIBXCRYPT_MK="feeds/packages/libs/libxcrypt/Makefile"
if [ -f "${LIBXCRYPT_MK}" ]; then
  sed -i "s/^PKG_VERSION:=.*/PKG_VERSION:=${LIBXCRYPT_VERSION}/" "${LIBXCRYPT_MK}"
  sed -i "s/^PKG_HASH:=.*/PKG_HASH:=${LIBXCRYPT_HASH}/" "${LIBXCRYPT_MK}"
  if ! grep -q '^PKG_FORTIFY_SOURCE' "${LIBXCRYPT_MK}"; then
    sed -i '/^include.*package\.mk/i PKG_FORTIFY_SOURCE:=0' "${LIBXCRYPT_MK}"
  fi
  PATCHED_VER="$(grep '^PKG_VERSION:=' "${LIBXCRYPT_MK}" | head -1 | cut -d '=' -f 2)"
  if [ "${PATCHED_VER}" != "${LIBXCRYPT_VERSION}" ]; then
    echo "ERROR: libxcrypt 版本修补失败，当前值: ${PATCHED_VER}" >&2
    exit 1
  fi
  echo "✓ libxcrypt -> ${PATCHED_VER}"
fi

echo "=== Patch C: 替换为 sbwml golang ==="
rm -rf feeds/packages/lang/golang
git clone --depth=1 "${SBWML_GOLANG_REPO}" feeds/packages/lang/golang
echo "✓ golang replaced"

echo "=== Patch D: ttyd 菜单归入服务 ==="
for TTYD_DIR in feeds/luci/applications/luci-app-ttyd package/feeds/luci/luci-app-ttyd; do
  if [ -d "${TTYD_DIR}" ]; then
    python3 "${SCRIPT_DIR}/patch-ttyd-menu.py" "${TTYD_DIR}"
  fi
done
echo "✓ feeds 补丁全部完成"
