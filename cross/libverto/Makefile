PKG_NAME = libverto
PKG_VERS = 0.3.2
PKG_EXT = tar.gz

PKG_DIST_NAME = $(PKG_NAME)-$(PKG_VERS).$(PKG_EXT)
PKG_DIST_SITE = https://github.com/latchset/libverto/releases/download/$(PKG_VERS)

PKG_DIR = $(PKG_NAME)-$(PKG_VERS)

HOMEPAGE = https://github.com/latchset/libverto
COMMENT = Main event loop abstraction library
LICENSE = MIT

DEPENDS += cross/libevent

GNU_CONFIGURE = 1

CONFIGURE_ARGS += --enable-shared
CONFIGURE_ARGS += --disable-static

include ../../mk/spksrc.cross-cc.mk