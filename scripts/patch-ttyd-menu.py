#!/usr/bin/env python3
"""
[INPUT]: 接收单个参数 <luci-app-ttyd 目录>，读取其 menu.d/*.json 与 *.lua
[OUTPUT]: 原地将 luci-app-ttyd 菜单入口从 admin/system/ttyd 迁移到 admin/services/ttyd
[POS]: scripts/ 的 LuCI 菜单修补工具，由 scripts/patch-feeds.sh 调用
[PROTOCOL]: 变更时更新此头部，然后检查 CLAUDE.md
"""

import glob
import json
import os
import sys


def patch_json(path: str) -> bool:
    with open(path, encoding="utf-8") as f:
        raw = f.read()
    original = raw

    raw = raw.replace('"admin/system/ttyd/ttyd"', '"admin/services/ttyd/ttyd"')
    raw = raw.replace('"admin/system/ttyd/config"', '"admin/services/ttyd/config"')
    raw = raw.replace('"admin/system/ttyd"', '"admin/services/ttyd"')

    if raw == original:
        print(f"  [json] no changes: {path}")
        return False

    try:
        data = json.loads(raw)
        keys = [k for k in data if "ttyd" in k]
        print(f"  [json] patched keys: {keys}")
    except json.JSONDecodeError as exc:
        print(f"  [json] ERROR: broken JSON after patch: {exc}", file=sys.stderr)
        sys.exit(1)

    with open(path, "w", encoding="utf-8") as f:
        f.write(raw)
    return True


def patch_lua(path: str) -> bool:
    with open(path, encoding="utf-8") as f:
        raw = f.read()
    original = raw
    for old, new in (
        ('entry({"admin","system","ttyd"}', 'entry({"admin","services","ttyd"}'),
        ('entry({"admin", "system", "ttyd"}', 'entry({"admin", "services", "ttyd"}'),
    ):
        raw = raw.replace(old, new)
    if raw == original:
        return False
    with open(path, "w", encoding="utf-8") as f:
        f.write(raw)
    print(f"  [lua] patched: {path}")
    return True


def patch_dir(directory: str) -> None:
    print(f"Patching: {directory}")
    patched = False
    for path in glob.glob(os.path.join(directory, "**", "menu.d", "*.json"), recursive=True):
        if patch_json(path):
            patched = True
    for path in glob.glob(os.path.join(directory, "**", "*.lua"), recursive=True):
        if patch_lua(path):
            patched = True
    print(f"  {'✓ done' if patched else '⚠ nothing matched'}")


if __name__ == "__main__":
    if len(sys.argv) < 2 or not os.path.isdir(sys.argv[1]):
        print("Usage: patch-ttyd-menu.py <dir>", file=sys.stderr)
        sys.exit(1)
    patch_dir(sys.argv[1])
