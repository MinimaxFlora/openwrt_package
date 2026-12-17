# This is free software, licensed under the Apache License, Version 2.0 .
#

include $(TOPDIR)/rules.mk

PKG_NAME:=luci-app-adguardhome
PKG_VERSION:=1.1.3
PKG_RELEASE:=1
PKG_LICENSE:=Apache-2.0
PKG_MAINTAINER:=MinimaxFlora <https://github.com/MinimaxFlora/luci-app-adguardhome>

# 让 luci-i18n-* 子包的版本与主包一致（默认取不到 git 信息时会变成 0）
PKG_PO_VERSION:=$(PKG_VERSION)-r$(PKG_RELEASE)

LUCI_TITLE:=LuCI app for AdGuardHome
LUCI_PKGARCH:=all
LUCI_DEPENDS:=+ca-bundle +curl
LUCI_DESCRIPTION:=LuCI support for AdGuardHome


define Package/$(PKG_NAME)/conffiles
/etc/config/AdGuardHome
/etc/AdGuardHome.yaml
endef

define Package/$(PKG_NAME)/preinst
#!/bin/sh
	uci -q batch <<-EOF >/dev/null 2>&1
		delete ucitrack.@AdGuardHome[-1]
		add ucitrack AdGuardHome
		set ucitrack.@AdGuardHome[-1].init=AdGuardHome
		commit ucitrack
	EOF
	rm -f /tmp/luci-indexcache
exit 0
endef

define Package/$(PKG_NAME)/postinst

#!/bin/sh
	chmod +x "$${IPKG_INSTROOT}/usr/share/AdGuardHome/"* 2>/dev/null
	chmod +x "$${IPKG_INSTROOT}/etc/init.d/AdGuardHome" "$${IPKG_INSTROOT}/etc/uci-defaults/40_luci-AdGuardHome"
	# 固件镜像构建阶段：只在镜像根目录里创建 rc.d 链接，不操作宿主机的服务
	if [ -n "$${IPKG_INSTROOT}" ]; then
		"$${IPKG_INSTROOT}/etc/init.d/AdGuardHome" enable >/dev/null 2>&1
		exit 0
	fi

	# 升级时补齐旧 conffile 缺失的新选项（update_url/core_version/waitonboot 等）
	[ -x /etc/uci-defaults/40_luci-AdGuardHome ] && /etc/uci-defaults/40_luci-AdGuardHome
	/etc/init.d/AdGuardHome enable >/dev/null 2>&1
	# restart = stop + start：enabled=1 时启动；enabled=0 时注册空服务，
	# 这样之后在 LuCI 里启用时 config.change 才能触发 reload_service
	/etc/init.d/AdGuardHome restart >/dev/null 2>&1
	rm -f /tmp/luci-indexcache
	rm -f /tmp/luci-modulecache/*
exit 0
endef

define Package/$(PKG_NAME)/prerm
#!/bin/sh
if [ -z "$${IPKG_INSTROOT}" ]; then
     /etc/init.d/AdGuardHome disable
     /etc/init.d/AdGuardHome stop
uci -q batch <<-EOF >/dev/null 2>&1
	delete ucitrack.@AdGuardHome[-1]
	commit ucitrack
EOF
fi
exit 0
endef

define Package/$(PKG_NAME)/postrm
#!/bin/sh
rm -rf /etc/AdGuardHome/
exit 0
endef
include $(TOPDIR)/feeds/luci/luci.mk

# call BuildPackage - OpenWrt buildroot signature
