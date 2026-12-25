#!/bin/sh
# Idempotent distfeeds cleanup
if [ -f /etc/apk/repositories.d/distfeeds.list.bak ]; then
    mv -f /etc/apk/repositories.d/distfeeds.list.bak /etc/apk/repositories.d/distfeeds.list 2>/dev/null || true
fi
if [ -f /etc/apk/repositories.d/distfeeds.list ]; then
    sed -i -E '/(downloads\.immortalwrt\.org|mirrors\.vsean\.net).*\/(luci_app_modemdata|modemdata|passwall2?|passwall_packages|video|nss_packages|sqm_scripts_nss|qmodem)\/packages\.adb([[:space:]]|$)/d' /etc/apk/repositories.d/distfeeds.list 2>/dev/null || true
fi
if [ -f /etc/opkg/distfeeds.conf ]; then
    sed -i -E '/(downloads\.immortalwrt\.org|mirrors\.vsean\.net).*\/(luci_app_modemdata|modemdata|passwall2?|passwall_packages|video|nss_packages|sqm_scripts_nss|qmodem)([[:space:]]|$)/d' /etc/opkg/distfeeds.conf 2>/dev/null || true
fi

# Increase uHTTPd/RPCD timeouts so apk / LuCI RPC calls do not prematurely time out
uci -q set uhttpd.main.network_timeout='120'
uci -q set uhttpd.main.script_timeout='180'
uci -q commit uhttpd
if uci -q get rpcd.@rpcd[0] >/dev/null 2>&1; then
    uci -q set rpcd.@rpcd[0].timeout='180'
    uci -q commit rpcd
fi

exit 0
