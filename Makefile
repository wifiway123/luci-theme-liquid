include $(TOPDIR)/rules.mk

PKG_NAME:=luci-theme-liquid
PKG_VERSION:=1.0
PKG_RELEASE:=2

PKG_LICENSE:=Apache-2.0
PKG_MAINTAINER:=wifiway123

include $(INCLUDE_DIR)/package.mk

define Package/$(PKG_NAME)
  SECTION:=luci
  CATEGORY:=LuCI
  SUBMENU:=4. Themes
  TITLE:=Liquid Theme for LuCI (OpenWrt 21.02)
  PKGARCH:=all
endef

define Package/$(PKG_NAME)/description
  Liquid dark glassmorphism theme for LuCI on OpenWrt 21.02.
endef

define Build/Compile
endef

define Package/$(PKG_NAME)/install
	$(INSTALL_DIR) $(1)/www/luci-static/liquid
	$(CP) ./htdocs/luci-static/liquid/* $(1)/www/luci-static/liquid/
	$(INSTALL_DIR) $(1)/usr/lib/lua/luci/view/themes/liquid
	$(CP) ./luasrc/view/themes/liquid/* $(1)/usr/lib/lua/luci/view/themes/liquid/
endef

define Package/$(PKG_NAME)/postinst
#!/bin/sh
[ -n "$${IPKG_INSTROOT}" ] || {
	uci -q batch <<-EOF >/dev/null
		set luci.themes.Liquid='/luci-static/liquid'
		set luci.main.mediaurlbase='/luci-static/liquid'
		commit luci
	EOF
	rm -rf /tmp/luci-indexcache /tmp/luci-modulecache/*
}
exit 0
endef

define Package/$(PKG_NAME)/postrm
#!/bin/sh
[ -n "$${IPKG_INSTROOT}" ] || {
	uci -q delete luci.themes.Liquid
	if [ "$$(uci -q get luci.main.mediaurlbase)" = "/luci-static/liquid" ]; then
		uci set luci.main.mediaurlbase="/luci-static/bootstrap"
	fi
	uci commit luci
	rm -rf /tmp/luci-indexcache /tmp/luci-modulecache/*
}
exit 0
endef

$(eval $(call BuildPackage,$(PKG_NAME)))
