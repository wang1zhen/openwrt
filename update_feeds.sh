#!/bin/bash
set -e

# Update all feeds and initially generate indexes
./scripts/feeds update -a

# Remove conflicting LuCI package
rm -rf feeds/luci/applications/luci-app-mosdns

# Remove packages that should be provided by kenzo/small
rm -rf \
    feeds/packages/net/alist \
    feeds/packages/net/adguardhome \
    feeds/packages/net/mosdns \
    feeds/packages/net/xray* \
    feeds/packages/net/v2ray* \
    feeds/packages/net/sing* \
    feeds/packages/net/smartdns \
    feeds/packages/utils/v2dat

# Xray-core 26.12+ and AdGuardHome 1.0.3+ require Go >= 1.27
sed -i 's|^PKG_BUILD_DEPENDS:=golang/host$|PKG_BUILD_DEPENDS:=golang1.27/host|' \
    feeds/small/xray-core/Makefile \
    feeds/kenzo/adguardhome/Makefile

# IMPORTANT: regenerate indexes after modifying feed contents
./scripts/feeds update -i packages luci kenzo small

# Clean old feed symlinks and reinstall
rm -rf package/feeds
./scripts/feeds install -a
