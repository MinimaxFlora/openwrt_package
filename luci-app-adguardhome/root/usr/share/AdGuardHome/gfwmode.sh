#!/bin/sh
# GFW 列表模式统一入口
#
# 用法: gfwmode.sh [none|upstream|ipset]
#   不带参数时读取 uci 的 AdGuardHome.AdGuardHome.gfwmode。
#
# 该脚本是幂等的：先清掉另一种模式的残留，再应用目标模式，最后只重启一次服务。
# 被 init.d 的 reload_service 以及 LuCI 的“立即同步”按钮调用。

PATH="/usr/sbin:/usr/bin:/sbin:/bin"

CONFIGURATION=AdGuardHome
mode="$1"
[ -n "$mode" ] || mode=$(uci get $CONFIGURATION.$CONFIGURATION.gfwmode 2>/dev/null)
[ -n "$mode" ] || mode=none

configpath=$(uci get $CONFIGURATION.$CONFIGURATION.configpath 2>/dev/null)
[ -n "$configpath" ] || configpath="/etc/AdGuardHome.yaml"

if [ ! -f "$configpath" ]; then
	echo "配置文件不存在: $configpath" >&2
	exit 1
fi

case "$mode" in
none|upstream|ipset) ;;
*)
	echo "未知的 GFW 模式: $mode" >&2
	exit 1
	;;
esac

# 先清掉两种模式的旧内容（noreload：避免多次重启）
sh /usr/share/AdGuardHome/gfw2adg.sh del noreload >/dev/null 2>&1
sh /usr/share/AdGuardHome/gfwipset2adg.sh del noreload >/dev/null 2>&1

[ "$mode" = "none" ] || {
	if [ "$mode" = "upstream" ]; then
		sh /usr/share/AdGuardHome/gfw2adg.sh "" noreload || exit 1
	elif [ "$mode" = "ipset" ]; then
		if ! command -v ipset >/dev/null 2>&1; then
			echo "未安装 ipset，无法使用 IPSET 模式（opkg install ipset / apk add ipset）" >&2
			exit 1
		fi
		sh /usr/share/AdGuardHome/gfwipset2adg.sh "" noreload || exit 1
	fi
}

# 只重启一次；由 init 的 sync_gfw_mode 调用时跳过（GFWMODE_NO_RELOAD=1），
# 避免在持有 procd 锁的后台进程里再次 reload。
if [ "${GFWMODE_NO_RELOAD:-0}" != "1" ]; then
	/etc/init.d/$CONFIGURATION reload >/dev/null 2>&1
fi
echo "GFW 模式已设置为: $mode"
exit 0
