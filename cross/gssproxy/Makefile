PKG_NAME = gssproxy
PKG_VERS = 0.9.2
PKG_EXT = tar.gz

PKG_DIST_NAME = $(PKG_NAME)-$(PKG_VERS).$(PKG_EXT)
PKG_DIST_SITE = https://github.com/gssapi/gssproxy/releases/download/v$(PKG_VERS)

PKG_DIR = $(PKG_NAME)-$(PKG_VERS)

HOMEPAGE = https://github.com/gssapi/gssproxy
COMMENT = GSSAPI proxy daemon
LICENSE = MIT

DEPENDS += cross/libverto

REQUIRE_TOOLKIT = 1

GNU_CONFIGURE = 1

CONFIGURE_ARGS += --disable-static
CONFIGURE_ARGS += --enable-shared

# DSM/SPK supplies the systemd service and controls its lifecycle.
CONFIGURE_ARGS += --with-initscript=none

# Build the operational manpages.
CONFIGURE_ARGS += --with-manpages

# SELinux integration is not applicable to DSM.
CONFIGURE_ARGS += --without-selinux

# Use upstream-compatible runtime paths.
#
# The PID file is informational when running with Type=simple, but setting
# the canonical path prevents the daemon trying to write beneath
# localstatedir.
CONFIGURE_ARGS += --with-pid-file=/run/gssproxy.pid

# Default userspace socket. The NFSD service socket remains explicitly
# configured as /run/gssproxy.sock in 24-nfs-server.conf.
CONFIGURE_ARGS += --with-socket-name=/run/gssproxy-default.sock

# Canonical upstream state root. Persistent child paths are redirected into
# DSM package-managed storage by package-owned compatibility symlinks.
CONFIGURE_ARGS += --with-gpstate-path=/var/lib/gssproxy

# DSM development headers are supplied by the Synology toolkit.
ADDITIONAL_CFLAGS += -I$(TK_SYSROOT)/usr/include
ADDITIONAL_CPPFLAGS += -I$(TK_SYSROOT)/usr/include
ADDITIONAL_CXXFLAGS += -I$(TK_SYSROOT)/usr/include

# Link against DSM-native libraries supplied by the Synology toolkit.
ADDITIONAL_LDFLAGS += -L$(TK_SYSROOT)/usr/lib
ADDITIONAL_LDFLAGS += -Wl,-rpath-link,$(TK_SYSROOT)/usr/lib
ADDITIONAL_LDFLAGS += -Wl,-rpath-link,$(TK_SYSROOT)/lib

# Upstream Git-format patches contain a/ and b/ path prefixes.
PATCHES_LEVEL = 1

# Regenerate configure after applying the upstream cross-compilation backport.
PRE_CONFIGURE_TARGET = gssproxy_autoreconf

# Scope the toolkit pkg-config sysroot to gssproxy configure only.
# This prevents it leaking into libverto/libevent dependency builds.
CONFIGURE_TARGET = gssproxy_configure

# Normalise runtime paths after staged installation.
POST_INSTALL_TARGET = gssproxy_post_install

include ../../mk/spksrc.cross-cc.mk


.PHONY: gssproxy_autoreconf

gssproxy_autoreconf:
	$(RUN) autoreconf -fiv


.PHONY: gssproxy_configure

gssproxy_configure:
	@test -z "$(BUILD_DIR)" || mkdir -p "$(BUILD_DIR)"
	$(BUILD_RUN) \
	  PKG_CONFIG_PATH="" \
	  PKG_CONFIG_LIBDIR="$(TK_SYSROOT)/usr/lib/pkgconfig" \
	  PKG_CONFIG_SYSROOT_DIR="$(TK_WORK_DIR)" \
	  VERTO_CFLAGS="-I$(STAGING_INSTALL_PREFIX)/include" \
	  VERTO_LIBS="-L$(STAGING_INSTALL_PREFIX)/lib -lverto" \
	  $(CONFIGURE_SCRIPT) \
	  $(REAL_CONFIGURE_ARGS)


.PHONY: gssproxy_post_install

gssproxy_post_install:
	@$(MSG) "Normalising gssproxy runtime library paths"
	@set -eu; \
	if ! command -v patchelf >/dev/null 2>&1; then \
	  printf '%s\n' \
	    "ERROR: patchelf is required to normalise gssproxy RUNPATHs." \
	    >&2; \
	  exit 1; \
	fi; \
	runtime_rpath="$(INSTALL_PREFIX)/lib"; \
	for elf in \
	  "$(STAGING_INSTALL_PREFIX)/sbin/gssproxy" \
	  "$(STAGING_INSTALL_PREFIX)/lib/gssproxy/proxymech.so"; \
	do \
	  if [ ! -f "$${elf}" ]; then \
	    continue; \
	  fi; \
	  patchelf \
	    --set-rpath "$${runtime_rpath}" \
	    "$${elf}"; \
	  actual="$$( \
	    patchelf \
	      --print-rpath \
	      "$${elf}" \
	  )"; \
	  printf '%s\n  RUNPATH=%s\n' \
	    "$${elf}" \
	    "$${actual}"; \
	  if [ "$${actual}" != "$${runtime_rpath}" ]; then \
	    printf 'ERROR: unexpected RUNPATH in %s: %s\n' \
	      "$${elf}" \
	      "$${actual}" \
	      >&2; \
	    exit 1; \
	  fi; \
	done; \
	build_root="$(abspath $(BASEDIR))"; \
	work_root="$(abspath $(WORK_DIR))"; \
	install_root="$(abspath $(INSTALL_DIR))"; \
	for elf in $$( \
	  find \
	    "$(STAGING_INSTALL_PREFIX)" \
	    -type f \
	    -print \
	); \
	do \
	  actual="$$( \
	    patchelf \
	      --print-rpath \
	      "$${elf}" \
	      2>/dev/null \
	    || true \
	  )"; \
	  case "$${actual}" in \
	    *"$${build_root}"*|*"$${work_root}"*|*"$${install_root}"*) \
	      printf 'ERROR: build path embedded in %s: %s\n' \
	        "$${elf}" \
	        "$${actual}" \
	        >&2; \
	      exit 1; \
	      ;; \
	  esac; \
	done