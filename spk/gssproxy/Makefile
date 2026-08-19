SPK_NAME = gssproxy
SPK_VERS = 0.9.2
SPK_REV = 2

SPK_ICON = src/gssproxy.png

DEPENDS = cross/gssproxy

REQUIRE_64BIT = 1

MAINTAINER = a-t-eight
MAINTAINER_URL = https://github.com/a-t-eight
DISABLE_GITHUB_MAINTAINER = 1

DISTRIBUTOR = Private
DISTRIBUTOR_URL =

DESCRIPTION = GSSAPI proxy daemon integrated with Synology NFSD to support large Kerberos RPCSEC_GSS credentials, including FreeIPA PAC-bearing service tickets.
DISPLAY_NAME = GSSProxy for NFS
CHANGELOG = "Add DSM ID Mapping synchronisation, generated MIT Kerberos auth_to_local profile, multi-file KRB5_CONFIG support and automatic resynchronisation when /etc/idmapd.conf changes."

HOMEPAGE = https://github.com/gssapi/gssproxy
LICENSE = MIT

OS_MIN_VER = 7.4-90075

BETA = 1

#STARTABLE = yes
#SERVICE_USER = auto

#SSS_SCRIPT = src/start-stop-status
#SERVICE_SETUP = src/service-setup.sh

# Package Center installs and upgrades the payload.
# Privileged NFS integration is performed explicitly by gssproxy-rootctl.
STARTABLE = no
SERVICE_USER = auto

NO_SERVICE_SHORTCUT = yes

# Optional command-line convenience link:
#
# /usr/local/bin/gssproxy
#   -> /var/packages/gssproxy/target/sbin/gssproxy
SPK_COMMANDS = sbin/gssproxy sbin/gssproxy-rootctl

# Keep only the daemon, its required private event-loop libraries and manpages.
PLIST_TRANSFORM = $(CURDIR)/src/plist-filter.sh

POST_STRIP_TARGET = gssproxy_extra_install

# The generic DSM 7 service framework generates conf/privilege and conf/resource.
# Replace privilege with our system-package policy and add the nested systemd
# unit after generic service generation.
#POST_SERVICE_TARGET = gssproxy_service_files

include ../../mk/spksrc.spk.mk


.PHONY: gssproxy_extra_install

gssproxy_extra_install:
	@$(MSG) "Installing gssproxy payload and integration templates"

	install -d -m 0755 \
	  $(STAGING_DIR)/sbin \
	  $(STAGING_DIR)/share/gssproxy/defaults \
	  $(STAGING_DIR)/share/gssproxy/systemd \
	  $(STAGING_DIR)/share/gssproxy/systemd/nfs-server.service.d \
	  $(STAGING_DIR)/share/gssproxy/systemd/rpc-svcgssd.service.d

	install -m 0755 \
	  src/sbin/gssproxy-prepare-state \
	  src/sbin/gssproxy-rootctl \
	  src/sbin/gssproxy-sync-idmap \
	  src/sbin/wait-for-kernel-gssproxy \
	  $(STAGING_DIR)/sbin/

	install -m 0644 \
	  src/defaults/gssproxy.conf \
	  src/defaults/24-nfs-server.conf \
	  $(STAGING_DIR)/share/gssproxy/defaults/

	install -m 0644 \
	  src/systemd/pkg-gssproxy.service \
	  src/systemd/pkg-gssproxy-idmap.path \
	  src/systemd/pkg-gssproxy-idmap-sync.service \
	  $(STAGING_DIR)/share/gssproxy/systemd/

	install -m 0644 \
	  src/systemd/nfs-server.service.d/90-gssproxy.conf \
	  $(STAGING_DIR)/share/gssproxy/systemd/nfs-server.service.d/90-gssproxy.conf

	install -m 0644 \
	  src/systemd/rpc-svcgssd.service.d/90-gssproxy.conf \
	  $(STAGING_DIR)/share/gssproxy/systemd/rpc-svcgssd.service.d/90-gssproxy.conf

	printf '%s\n' \
	  '$(SPK_VERS)-$(SPK_REV)' \
	  > $(STAGING_DIR)/share/gssproxy/PACKAGE_VERSION

#.PHONY: gssproxy_service_files
#
#gssproxy_service_files:
#	@$(MSG) "Installing custom DSM privilege and systemd definitions"
#	install -d -m 0755 \
#	  $(DSM_CONF_DIR)/systemd
#
#	install -m 0644 \
#	  src/conf/privilege \
#	  $(DSM_CONF_DIR)/privilege
#
#	install -m 0644 \
#	  src/conf/systemd/pkg-gssproxy.service \
#	  $(DSM_CONF_DIR)/systemd/pkg-gssproxy.service
