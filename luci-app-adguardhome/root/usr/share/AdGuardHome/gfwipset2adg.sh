#!/bin/sh
PATH="/usr/sbin:/usr/bin:/sbin:/bin"

GFW_URL="https://cdn.jsdelivr.net/gh/gfwlist/gfwlist/gfwlist.txt"

# 同 gfw2adg.sh：wget-ssl 包只提供 `wget` 命令；base64 可能未编译进 BusyBox。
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

mkdir -p "/etc/AdGuardHome"
checkmd5(){
local nowmd5=$(md5sum /tmp/adguard.list 2>/dev/null)
nowmd5=${nowmd5%% *}
local lastmd5=$(uci get AdGuardHome.AdGuardHome.ipsetlistmd5 2>/dev/null)
if [ "$nowmd5" != "$lastmd5" ]; then
	uci set AdGuardHome.AdGuardHome.ipsetlistmd5="$nowmd5"
	uci commit AdGuardHome
	[ "$1" == "noreload" ] || /etc/init.d/AdGuardHome reload
fi
}
ipstok=1
configpath=$(uci get AdGuardHome.AdGuardHome.configpath 2>/dev/null)
if [ "$1" == "del" ]; then
	#sed -i -r 's/upstream_dns_file:\s*['\"]?.*['\"]?/upstream_dns_file: ""/' $configpath
	sed -i -r 's/ipset_file:\s*['\"]?.*['\"]?/ipset_file: ""/' $configpath
	checkmd5 "$2"
	exit 0
fi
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
    {print("    - '\''[/"fin"/]"upst"'\''");}
else{
    print("    - '\''[/"fin"/]#'\''");}
}END{print("    - '\''[/programaddend/]#'\''")}' > /tmp/adguard.list
cat /tmp/adguard.list 2>/dev/null |sed -r -e "s/\s+\-\s+'//" -e "s/'//" -e "/programaddend/d" > /etc/AdGuardHome/gfw.txt
cat /etc/AdGuardHome/gfw.txt 2>/dev/null |sed -e 's:\[\/::' -e 's:\/\].*:\/gfwlist:' -e "/#/d" |sort -u > /etc/AdGuardHome/ipset.txt
#sed -i -r 's/upstream_dns_file:\s*['\"].*['\"]/upstream_dns_file: \/etc\/AdGuardHome\/gfw.txt/' $configpath
which ipset >/dev/null || ipstok=0
if [ -s /etc/AdGuardHome/ipset.txt -a $ipstok -eq 1 ];then
	ipset list gfwlist >/dev/null 2>&1 || ipset create gfwlist hash:ip 2>/dev/null
	sed -i -r 's/ipset_file:\s*['\"].*['\"]/ipset_file: \/etc\/AdGuardHome\/ipset.txt/' $configpath
fi
checkmd5 "$2"
rm -f /tmp/gfwlist.txt /tmp/adguard.list