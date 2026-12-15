#!/bin/sh
# LuCI 后端助手
#
# 目的：让前端不再通过 `sh -c` 执行任意命令（ACL 里不再需要 /bin/sh exec），
# 只暴露下面几个固定动作，路径参数全部由 UCI 配置提供并逐个加引号。
#
# 用法：
#   luci-helper.sh version [binpath]
#   luci-helper.sh check-config <binpath> <configfile>
#   luci-helper.sh log-size  <file>
#   luci-helper.sh log-tail  <file> [maxbytes]
#   luci-helper.sh log-since <file> <offset>
#   luci-helper.sh gfw-state [configpath]
#   luci-helper.sh update-start [force]
#   luci-helper.sh gfw-sync
#   luci-helper.sh syslog-start
#   luci-helper.sh config-apply <tmp> [dest]

PATH="/usr/sbin:/usr/bin:/sbin:/bin"

CONFIG=AdGuardHome
UPDATE_LOG="/tmp/AdGuardHome_update.log"
GFW_LOG="/tmp/AdGuardHome_gfw.log"

uci_get() {
	uci -q get "$CONFIG.$CONFIG.$1" 2>/dev/null
}

case "$1" in
version)
	bin="$2"
	[ -n "$bin" ] || bin=$(uci_get binpath)
	[ -x "$bin" ] || exit 1
	exec "$bin" --version 2>&1
	;;

check-config)
	bin="$2"
	file="$3"
	[ -x "$bin" ] || { echo "binary not executable: $bin" >&2; exit 2; }
	[ -f "$file" ] || { echo "config not found: $file" >&2; exit 2; }
	exec "$bin" -c "$file" --check-config 2>&1
	;;

log-size)
	[ -f "$2" ] || { echo 0; exit 0; }
	wc -c < "$2"
	;;

log-tail)
	[ -f "$2" ] || exit 0
	max="${3:-200000}"
	size=$(wc -c < "$2")
	if [ "$size" -gt "$max" ]; then
		tail -c "$max" "$2"
	else
		cat "$2"
	fi
	;;

log-since)
	[ -f "$2" ] || exit 0
	off="${3:-0}"
	tail -c +$((off + 1)) "$2"
	;;

gfw-state)
	cfg="$2"
	[ -n "$cfg" ] || cfg=$(uci_get configpath)
	if grep -q 'programaddstart' "$cfg" 2>/dev/null; then
		rules=$(awk '/programaddstart/{f=1;next} /programaddend/{f=0} f' "$cfg" 2>/dev/null | grep -c .)
		echo "upstream $rules"
	elif grep -qE 'ipset_file:[[:space:]]*"?/etc/AdGuardHome/ipset\.txt' "$cfg" 2>/dev/null; then
		rules=$(wc -l < /etc/AdGuardHome/ipset.txt 2>/dev/null || echo 0)
		echo "ipset $rules"
	else
		echo "none 0"
	fi
	;;

update-start)
	force=""
	[ "$2" = "force" ] && force="force"
	(
		/usr/share/AdGuardHome/update_core.sh $force </dev/null >"$UPDATE_LOG" 2>&1 &
	)
	echo "started"
	;;

gfw-sync)
	(
		/usr/share/AdGuardHome/gfwmode.sh </dev/null >"$GFW_LOG" 2>&1 &
	)
	echo "started"
	;;

syslog-start)
	(
		/usr/share/AdGuardHome/getsyslog.sh </dev/null >/dev/null 2>&1 &
	)
	sleep 1
	echo "started"
	;;

config-apply)
	tmp="$2"
	dst="$3"
	[ -s "$tmp" ] || exit 1
	[ -n "$dst" ] || dst=$(uci_get configpath)
	mv -f "$tmp" "$dst" || exit 1
	/etc/init.d/$CONFIG reload >/dev/null 2>&1
	echo "applied"
	;;

*)
	echo "usage: $0 {version|check-config|log-size|log-tail|log-since|gfw-state|update-start|gfw-sync|syslog-start|config-apply}" >&2
	exit 1
	;;
esac
