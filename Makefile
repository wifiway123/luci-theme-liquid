include $(TOPDIR)/rules.mk

PKG_NAME:=luci-theme-liquid
PKG_VERSION:=1.0
PKG_RELEASE:=33

PKG_MAINTAINER:=然后七年 <z@7ze.top>
PKG_LICENSE:=Apache-2.0

LUCI_TITLE:=Liquid glass theme for LuCI (OpenWrt 21.02 Lua port)
LUCI_PKGARCH:=all
LUCI_DEPENDS:=+luci-base +lua +luci-lib-nixio

CONFIG_LUCI_CSSTIDY:=

define Package/$(PKG_NAME)/postinst
#!/bin/sh
[ -n "$${IPKG_INSTROOT}" ] || {
	uci -q set luci.themes.Liquid='/luci-static/liquid'
	if [ "$$(uci -q get luci.main.mediaurlbase)" != "/luci-static/liquid" ]; then
		uci set luci.main.mediaurlbase='/luci-static/liquid'
	fi
	uci commit luci

	[ -f /etc/config/liquid ] || touch /etc/config/liquid

	rm -f /tmp/luci-indexcache.*
	rm -rf /tmp/luci-modulecache/
	/etc/init.d/rpcd reload 2>/dev/null
	exit 0
}
exit 0
endef

define Package/$(PKG_NAME)/prerm
#!/bin/sh
[ -n "$${IPKG_INSTROOT}" ] || {
	if [ "$$(uci -q get luci.main.mediaurlbase)" = "/luci-static/liquid" ]; then
		uci set luci.main.mediaurlbase='/luci-static/bootstrap'
		uci commit luci
	fi
	rm -f /tmp/luci-indexcache.*
	rm -rf /tmp/luci-modulecache/
}
exit 0
endef

define Package/$(PKG_NAME)/postrm
#!/bin/sh
[ -n "$${IPKG_INSTROOT}" ] || {
	uci -q delete luci.themes.Liquid
	if [ "$$(uci -q get luci.main.mediaurlbase)" = "/luci-static/liquid" ]; then
		uci set luci.main.mediaurlbase='/luci-static/bootstrap'
	fi
	uci commit luci
	rm -f /tmp/luci-indexcache.*
	rm -rf /tmp/luci-modulecache/
	/etc/init.d/rpcd reload 2>/dev/null
}
exit 0
endef

include $(TOPDIR)/feeds/luci/luci.mk
# call BuildPackage - OpenWrt buildroot signature
