#!/bin/bash

(
	set -euo pipefail

	# 1. Add RouteLink router plugin (routelinkd + luci-app-routelink)
	TMP_RL="$(mktemp -d)"
	TMP_OC="$(mktemp -d)"
	trap 'rm -rf "$TMP_RL" "$TMP_OC"' EXIT

	git clone --depth=1 https://github.com/tsix2019/RouteLink.git "$TMP_RL"
	rm -rf ./package/routelinkd ./package/luci-app-routelink
	cp -a "$TMP_RL/openwrt/routelinkd" ./package/
	cp -a "$TMP_RL/openwrt/luci-app-routelink" ./package/

	# 2. Pre-install OpenClash Meta arm64 core
	mkdir -p ./files/etc/openclash/core
	curl -fsSL --retry 3 --retry-delay 5 \
		https://raw.githubusercontent.com/vernesong/OpenClash/core/master/meta/clash-linux-arm64.tar.gz \
		| tar -xz -C "$TMP_OC"
	CLASH_BIN="$(find "$TMP_OC" -maxdepth 2 -type f -name 'clash*' ! -name '*.tar.gz' | head -n 1)"
	test -s "$CLASH_BIN"
	install -m 0755 "$CLASH_BIN" ./files/etc/openclash/core/clash_meta
)
