#!/bin/sh
set -e -u -x
# Bind only to the walled network, named walled0 via the compose driver_opts.
walled_ip=$(ip -o -4 addr show walled0 | awk '{print $4; exit}' | cut -d/ -f1)
{ echo "Listen $walled_ip"; cat /etc/tinyproxy/tinyproxy.conf; } >/tmp/tinyproxy.conf
if [ -n "${UPSTREAM_SOCKET:-}" ]; then
    socat TCP-LISTEN:1080,bind=127.0.0.1,reuseaddr,fork "UNIX-CONNECT:$UPSTREAM_SOCKET" &
    echo "Upstream socks5 127.0.0.1:1080" >>/tmp/tinyproxy.conf
fi
exec tinyproxy -c /tmp/tinyproxy.conf -d
