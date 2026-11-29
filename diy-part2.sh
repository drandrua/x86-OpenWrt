#!/bin/bash
#==============================================================
# diy-part2.sh - feeds 更新后、加载 config 后执行
# 作用: 改默认 IP/密码、打 fullcone 补丁、追加 podkop/mosdns 包
# 源码: 官方 OpenWrt v25.12.5（x86/64）
#==============================================================

# ---------- 1. 默认 LAN IP = 192.168.10.188 ----------
default_ip="192.168.10.188"
ip_regex="^((25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)$"
if [[ "${1}" =~ ${ip_regex} ]]; then
    default_ip="${1}"
fi
echo "==> 设置默认 IP: ${default_ip}"
sed -i "/lan) ipad=\${ipaddr:-/s/\${ipaddr:-\"[^\"]*\"}/\${ipaddr:-\"${default_ip}\"}/" package/base-files/*/bin/config_generate

# ---------- 2. root 默认密码 = password ----------
sed -i 's/root:::0:99999:7:::/root:$1$V4UetPzk$CYXluq4wUazHjmCDBCqXF.::0:99999:7:::/g' package/base-files/files/etc/shadow

# ---------- 3. 关闭 DHCP + IPv6：由 files/etc/uci-defaults/99-default-config 实现 ----------

# ---------- 4. 追加源码信息 ----------
echo "DISTRIB_SOURCEREPO='github.com/openwrt/openwrt'" >> package/base-files/files/etc/openwrt_release
echo "DISTRIB_SOURCEBRANCH='v25.12.5'" >> package/base-files/files/etc/openwrt_release

# ---------- 5. fullcone 补丁（openwrt-sonic-fullcone，支持 25.12 / 内核 6.12）----------
echo "==> 应用 sonic fullcone 补丁"
./scripts/feeds update -a
./scripts/feeds install -a
curl -sSL https://raw.githubusercontent.com/mufeng05/openwrt-sonic-fullcone/master/add_sonic_fullcone.sh | bash

# ---------- 6. 追加包配置 ----------
cat >> .config <<'EOF'
CONFIG_PACKAGE_podkop=y
CONFIG_PACKAGE_luci-app-podkop=y
CONFIG_PACKAGE_luci-app-mosdns=y
EOF

echo "==> diy-part2.sh 完成"
