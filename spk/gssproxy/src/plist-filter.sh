#!/bin/sh

set -eu

while \
  IFS=: \
  read \
    -r \
    type \
    path
do
  case "${path}" in
    sbin/gssproxy)
      ;;

    lib/libverto.so.1)
      ;;

    lib/libverto.so.1.0.0)
      ;;

    lib/libverto-libevent.so.1)
      ;;

    lib/libverto-libevent.so.1.0.0)
      ;;

    lib/libevent-2.1.so.7)
      ;;

    lib/libevent-2.1.so.7.0.1)
      ;;

    lib/libevent_core-2.1.so.7)
      ;;

    lib/libevent_core-2.1.so.7.0.1)
      ;;

    share/man/man5/gssproxy.conf.5)
      ;;

    share/man/man8/gssproxy.8)
      ;;

    share/man/man8/gssproxy-mech.8)
      ;;

    *)
      continue
      ;;
  esac

  printf '%s:%s\n' \
    "${type}" \
    "${path}"
done
