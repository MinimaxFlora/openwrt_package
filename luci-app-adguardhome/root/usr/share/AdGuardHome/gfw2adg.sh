#!/bin/sh

PATH="/usr/sbin:/usr/bin:/sbin:/bin"

GFW_URL="https://cdn.jsdelivr.net/gh/gfwlist/gfwlist/gfwlist.txt"

# 下载并解码 gfwlist。
# OpenWrt 的 wget-ssl 包提供的命令是 /usr/bin/wget，并不存在 `wget-ssl` 命令；
# base64 也不一定被 BusyBox 编译进去，这里逐级回退并给出明确报错。
fetch_gfwlist(){
	if command -v wget >/dev/null 2>&1; then
		wget -q --no-check-certificate -O /tmp/gfwlist.b64 "$GFW_URL" || return 1
	elif command -v curl >/dev/null 2>&1; then
		curl -sSL --connect-timeout 10 -o /tmp/gfwlist.b64 "$GFW_URL" || return 1
	else
		echo "未安装 wget 或 curl, 无法下载 gfwlist" >&2
		return 1
	fi
	if command -v base64 >/dev/null 2>&1; then
		base64 -d /tmp/gfwlist.b64 > /tmp/gfwlist.txt || return 1
	elif command -v openssl >/dev/null 2>&1; then
		openssl base64 -d -A -in /tmp/gfwlist.b64 -out /tmp/gfwlist.txt || return 1
	else
		echo "缺少 base64/openssl, 无法解码 gfwlist, 请安装 coreutils-base64" >&2
		return 1
	fi
	[ -s /tmp/gfwlist.txt ] || { echo "gfwlist 下载或解码失败" >&2; return 1; }
}

checkmd5(){
local nowmd5=$(md5sum /tmp/adguard.list 2>/dev/null)
nowmd5=${nowmd5%% *}
local lastmd5=$(uci get AdGuardHome.AdGuardHome.gfwlistmd5 2>/dev/null)
if [ "$nowmd5" != "$lastmd5" ]; then
	uci set AdGuardHome.AdGuardHome.gfwlistmd5="$nowmd5"
	uci commit AdGuardHome
	[ "$1" == "noreload" ] || /etc/init.d/AdGuardHome reload
fi
}

configpath=$(uci get AdGuardHome.AdGuardHome.configpath 2>/dev/null)
[ "$1" == "del" ] && sed -i '/programaddstart/,/programaddend/d' $configpath && checkmd5 "$2" && exit 0
gfwupstream=$(uci get AdGuardHome.AdGuardHome.gfwupstream 2>/dev/null)
if [ -z $gfwupstream ]; then
gfwupstream="tcp://208.67.220.220:5353"
fi
if [ ! -f "$configpath" ]; then
	echo "please make a config first"
	exit 1
fi
fetch_gfwlist || exit 1
cat /tmp/gfwlist.txt | awk -v upst="$gfwupstream" 'BEGIN{getline;}{
s1=substr($0,1,1);
if (s1=="!")
{next;}
if (s1=="@"){
    $0=substr($0,3);
    s1=substr($0,1,1);
    white=1;}
else{
    white=0;
}

if (s1=="|")
    {s2=substr($0,2,1);
    if (s2=="|")
    {
        $0=substr($0,3);
        split($0,d,"/");
        $0=d[1];
    }else{
        split($0,d,"/");
        $0=d[3];
    }}
else{
    split($0,d,"/");
    $0=d[1];
}
star=index($0,"*");
if (star!=0)
{
    $0=substr($0,star+1);
    dot=index($0,".");
    if (dot!=0)
        $0=substr($0,dot+1);
    else
        next;
    s1=substr($0,1,1);
}
if (s1==".")
{fin=substr($0,2);}
else{fin=$0;}
if (index(fin,".")==0) next;
if (index(fin,"%")!=0) next;
if (index(fin,":")!=0) next;
match(fin,"^[0-9\.]+")
if (RSTART==1 && RLENGTH==length(fin)) {print "ipset add gfwlist "fin>"/tmp/doipset.sh";next;}
if (fin=="" || finl==fin) next;
finl=fin;
if (white==0)
    {print("  - '\''[/"fin"/]"upst"'\''");}
else{
    print("  - '\''[/"fin"/]#'\''");}
}END{print("  - '\''[/programaddend/]#'\''")}' > /tmp/adguard.list

# 开始标记必须存在，否则下一次 del 找不到范围，会不断叠加新块
{ echo "  - '[/programaddstart/]#'"; cat /tmp/adguard.list; } > /tmp/adguard.list.new
mv -f /tmp/adguard.list.new /tmp/adguard.list

cp -f "$configpath" /tmp/AdGuardHome.yaml.gfwbak

# 统一缩进：AdGuardHome 0.107+ 的 upstream_dns 列表项是 4 空格，老脚本写死 2 空格，
# 插入后块序列缩进不一致，YAML 会直接解析失败并把服务写挂。
indent=$(awk '/^[[:space:]]*upstream_dns:/{f=1;next} f&&/^[[:space:]]*-/{match($0,/^[[:space:]]*/);print RLENGTH;exit}' "$configpath")
[ -z "$indent" ] && indent=4
if [ "$indent" -gt 2 ]; then
	sed -i "s/^/$(printf "%$((indent - 2))s" "")/" /tmp/adguard.list
fi

# 先删旧块，再插到 upstream_dns: 之后
sed -i '/programaddstart/,/programaddend/d' "$configpath"
sed -i "/^[[:space:]]*upstream_dns:[[:space:]]*$/r /tmp/adguard.list" "$configpath"

# 写完必须校验；失败就回滚，避免把正在运行的服务配置写坏
binpath=$(uci get AdGuardHome.AdGuardHome.binpath 2>/dev/null)
[ -z "$binpath" ] && binpath="/usr/bin/AdGuardHome"
if [ -x "$binpath" ] && ! "$binpath" -c "$configpath" --check-config >/tmp/AdGuardHome_gfwcheck.log 2>&1; then
	cp -f /tmp/AdGuardHome.yaml.gfwbak "$configpath"
	echo "gfwlist 写入后配置校验失败, 已回滚:"
	tail -n 5 /tmp/AdGuardHome_gfwcheck.log
	rm -f /tmp/AdGuardHome_gfwcheck.log
	exit 1
fi

checkmd5 "$2"
rm -f /tmp/gfwlist.txt /tmp/adguard.list /tmp/AdGuardHome_gfwcheck.log
