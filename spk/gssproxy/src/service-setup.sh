DEFAULT_ROOT="${SYNOPKG_PKGDEST}/share/gssproxy/defaults"

ACTIVE_ROOT="/var/packages/${SYNOPKG_PKGNAME}/etc/gssproxy"
ACTIVE_CONF_DIR="${ACTIVE_ROOT}/conf.d"

INTEGRATION="${SYNOPKG_PKGDEST}/sbin/gssproxy-system-integration"


install_default()
{
    source_file="$1"
    target_file="$2"

    if \
        [ \
          ! -e "${target_file}" \
        ]
    then
        install \
          -o root \
          -g root \
          -m 0644 \
          "${source_file}" \
          "${target_file}"

        return
    fi

    if \
        ! cmp \
          -s \
          "${source_file}" \
          "${target_file}"
    then
        install \
          -o root \
          -g root \
          -m 0644 \
          "${source_file}" \
          "${target_file}.new"
    fi
}


prepare_configuration()
{
    install \
      -d \
      -o root \
      -g root \
      -m 0755 \
      "${ACTIVE_ROOT}" \
      "${ACTIVE_CONF_DIR}"

    install_default \
      "${DEFAULT_ROOT}/gssproxy.conf" \
      "${ACTIVE_ROOT}/gssproxy.conf"

    install_default \
      "${DEFAULT_ROOT}/24-nfs-server.conf" \
      "${ACTIVE_CONF_DIR}/24-nfs-server.conf"
}


service_postinst()
{
    prepare_configuration
}


service_postupgrade()
{
    prepare_configuration
}


service_preuninst()
{
    if \
        [ \
          "${SYNOPKG_PKG_STATUS:-}" = 'UNINSTALL' \
        ] \
        && \
        [ \
          -x "${INTEGRATION}" \
        ]
    then
        "${INTEGRATION}" \
          remove \
          || true
    fi
}
