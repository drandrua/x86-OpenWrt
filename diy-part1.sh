#!/bin/bash
#==============================================================
# diy-part1.sh - feeds 更新前执行
# 作用: 追加 podkop feed、clone 第三方包
# 源码: 官方 OpenWrt v25.12.5（x86/64）
#==============================================================

# ---------- 1. 追加 podkop feed（基于 sing-box 的分流）----------
echo "src-git podkop https://github.com/itdoginfo/podkop.git" >> feeds.conf.default

# ---------- 2. luci-app-mosdns (sbwml v5, 支持 apk) ----------
if [ ! -d "package/luci-app-mosdns" ]; then
    rm -rf feeds/packages/net/v2ray-geodata 2>/dev/null
    git clone --depth=1 https://github.com/sbwml/luci-app-mosdns -b v5 package/luci-app-mosdns
    git clone --depth=1 https://github.com/sbwml/v2ray-geodata package/v2ray-geodata
fi

# ---------- 3. golang 24.x（mosdns / sing-box 需要新版 go）----------
rm -rf feeds/packages/lang/golang
git clone --depth=1 https://github.com/sbwml/packages_lang_golang -b 24.x feeds/packages/lang/golang

# ---------- 4. AWG 3.1 三件套（源码集成，kmod 与固件内核同源）----------
# 必须分别放到 package/ 根目录，不能套一层子目录
git clone --depth=1 https://github.com/Slava-Shchipunov/awg-openwrt.git /tmp/awg-src
cp -r /tmp/awg-src/kmod-amneziawg       package/kmod-amneziawg
cp -r /tmp/awg-src/amneziawg-tools      package/amneziawg-tools
cp -r /tmp/awg-src/luci-proto-amneziawg package/luci-proto-amneziawg
rm -rf /tmp/awg-src

echo "==> diy-part1.sh 完成"
