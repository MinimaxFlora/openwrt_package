#!/bin/sh
# AdGuardHome 内核更新脚本
#
# 通道：core_version=beta 取最新 -b.N 预发布，否则取 latest 正式版。
# 下载：auto 先测 GitHub 直连，不通则测速选最快加速站；手动选择只用所选站点。
# 校验：下载后检查体积与 tar 结构，错误页不会被当成内核写入。

PATH="/usr/sbin:/usr/bin:/sbin:/bin"
update_mode=$1
binpath=$(uci get AdGuardHome.AdGuardHome.binpath)
if [ -z "$binpath" ]; then
	uci set AdGuardHome.AdGuardHome.binpath="/tmp/AdGuardHome/AdGuardHome"
	binpath="/tmp/AdGuardHome/AdGuardHome"
fi
[[ ! -d ${binpath%/*} ]] && mkdir -p ${binpath%/*}
upxflag=$(uci get AdGuardHome.AdGuardHome.upxflag 2>/dev/null)

[[ -z ${upxflag} ]] && upxflag=off
enabled=$(uci get AdGuardHome.AdGuardHome.enabled 2>/dev/null)
core_version=$(uci get AdGuardHome.AdGuardHome.core_version 2>/dev/null)
case "${core_version}" in
beta)
	core_api_url=https://api.github.com/repos/AdguardTeam/AdGuardHome/releases
;;
*)
	core_api_url=https://api.github.com/repos/AdguardTeam/AdGuardHome/releases/latest
;;
esac
core_release_url=https://github.com/AdguardTeam/AdGuardHome/releases/latest
core_download_url='https://github.com/AdguardTeam/AdGuardHome/releases/download/${Cloud_Version}/AdGuardHome_linux_${Arch}.tar.gz'

# 内置加速站（前缀形式，后接原始 GitHub URL）。只保留实测可用的。
MIRROR_LIST_DEFAULT="https://gh-proxy.com/ https://gh-proxy.tatalvpai.vip/ https://ghfast.top/"

# 调试/自检：AGH_DL_SKIP_DIRECT=1 时跳过直连，用来验证加速站回退链路。
skip_direct=${AGH_DL_SKIP_DIRECT:-0}

Get_Mirrors(){
	local mode m list
	mode=$(uci get AdGuardHome.AdGuardHome.mirror 2>/dev/null)
	case "$mode" in
	gh-proxy)	list="https://gh-proxy.com/" ;;
	ghfast)		list="https://ghfast.top/" ;;
	github.chenc.dev)	list="https://github.chenc.dev/" ;;
	g.z321.cc.cd)	list="https://g.z321.cc.cd/" ;;
	ghp.keleyaa.com)	list="https://ghp.keleyaa.com/" ;;
	xsadwsd.kdns.fr)	list="https://xsadwsd.kdns.fr/" ;;
	777.z321.cc.cd)	list="https://777.z321.cc.cd/" ;;
	git.yylx.win)	list="https://git.yylx.win/" ;;
	gh.acmsz.top)	list="https://gh.acmsz.top/" ;;
	gh.jjj.gv.uy)	list="https://gh.jjj.gv.uy/" ;;
	g.blfrp.cn)	list="https://g.blfrp.cn/" ;;
	tatalvpai)	list="https://gh-proxy.tatalvpai.vip/" ;;
	custom)
		m=$(uci get AdGuardHome.AdGuardHome.update_mirror 2>/dev/null)
		[ -n "$m" ] || m="$MIRROR_LIST_DEFAULT"
		list="$m"
	;;
	*)
		list="$MIRROR_LIST_DEFAULT"
	;;
	esac
	echo "$list" | tr ' ' '\n' | awk 'NF && !seen[$0]++' | tr '\n' ' '
}

# 下载通道只选一次：核心、UPX 等所有文件统一走同一个通道。
# auto：先测 GitHub 直连，不通再对加速站测速并选最快的一个；
# 手动选择：直接使用所选站点。
ACTIVE_MIRROR=""
MIRROR_MODE=""

Prepare_Mirror(){
	local mode rtts best
	mode=$(uci get AdGuardHome.AdGuardHome.mirror 2>/dev/null)
	[ -n "$mode" ] || mode=auto

	echo -e "\n[2/5] 选择下载通道"
	if [ "$mode" != "auto" ]; then
		ACTIVE_MIRROR=$(Get_Mirrors | awk '{print $1}')
		MIRROR_MODE="手动选择"
		echo -e "  模式: 手动选择"
		echo -e "  加速站: ${ACTIVE_MIRROR}"
		return 0
	fi

	if [ "${skip_direct}" != "1" ] && GitHub_Reachable; then
		ACTIVE_MIRROR=""
		MIRROR_MODE="GitHub 直连"
		echo -e "  GitHub 直连: 可用"
		echo -e "  下载通道: GitHub 直连"
		return 0
	fi

	echo -e "  GitHub 直连: 不可用"
	echo -e "  正在测速选择最快的加速站 ..."
	rtts=$(Mirror_RTT_List "https://github.com/AdguardTeam/AdGuardHome/releases/latest")
	if [ -n "$rtts" ]; then
		printf '%s\n' "$rtts" | sort -n | while read -r t m; do
			printf '    %-36s %ss\n' "$m" "$t"
		done
		best=$(printf '%s\n' "$rtts" | sort -n | awk 'NR==1{print $2}')
	fi
	[ -n "$best" ] || best=$(Get_Mirrors | awk '{print $1}')
	ACTIVE_MIRROR="$best"
	MIRROR_MODE="自动测速"
	echo -e "  已选择加速站: ${ACTIVE_MIRROR}"
}

PIDFILE=/var/run/update_core.pid

# 用 PID 文件判断/终止上一次更新。
Check_Task(){
	local pid
	pid=$(cat "$PIDFILE" 2>/dev/null)
	if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null && [ "$pid" != "$$" ]; then
		if [ "$1" = "force" ]; then
			echo -e "执行: 强制更新核心"
			echo -e "停止正在运行的更新任务 (PID $pid) ..."
			kill -9 "$pid" 2>/dev/null
			sleep 1
		else
			echo -e "已有更新任务在运行 (PID $pid), 请等待其结束或使用强制更新!"
			EXIT 2
		fi
	fi
	echo $$ > "$PIDFILE"
}

Check_Downloader(){
	which curl > /dev/null 2>&1 && PKG="curl" && return
	echo -e "\n未安装 curl"
	which wget > /dev/null 2>&1 && PKG="wget" && return
	echo "未安装 curl 和 wget, 无法检测更新!" && EXIT 1
}

# 返回形如 v1.0.1 / v1.1.0-b.1 的版本号，失败输出空串。
# 正式版走 /releases/latest，测试版走 releases.atom；都可能回退到加速站。
Get_Cloud_Version(){
	local ver="" m atom
	if [ "${core_version}" = "beta" ]; then
		for atom in $(Beta_Atom_URLs); do
			if [ "${PKG}" = "curl" ]; then
				ver="$(curl -sS -L --connect-timeout 8 --max-time 25 "$atom" 2>/dev/null \
					| grep -o 'releases/tag/v[0-9][0-9A-Za-z.+-]*' | sed 's#.*/##' \
					| grep -E 'b\.[0-9]+$' | head -n 1)"
			else
				ver="$(wget -q -T 25 -O - "$atom" 2>/dev/null \
					| grep -o 'releases/tag/v[0-9][0-9A-Za-z.+-]*' | sed 's#.*/##' \
					| grep -E 'b\.[0-9]+$' | head -n 1)"
			fi
			[ -n "${ver}" ] && { echo "${ver}"; return; }
		done
	fi
	case "${PKG}" in
	curl)
		if [ "${skip_direct}" != "1" ]; then
			ver="$(curl -sS --connect-timeout 10 --max-time 30 "${core_api_url}" 2>/dev/null \
				| grep -o '"tag_name"[^,]*' | head -n 1 | cut -d'"' -f4)"
			[ -n "${ver}" ] && { echo "${ver}"; return; }
			ver="$(curl -sS -o /dev/null -w '%{url_effective}' -L \
				--connect-timeout 10 --max-time 30 "${core_release_url}" 2>/dev/null \
				| sed -n 's#.*/tag/\(v[0-9][0-9.]*\).*#\1#p')"
			[ -n "${ver}" ] && { echo "${ver}"; return; }
		fi
		for m in $(All_Mirrors); do
			case "$m" in */) ;; *) m="$m/" ;; esac
			ver="$(curl -sS --connect-timeout 8 --max-time 20 "${m}${core_api_url}" 2>/dev/null \
				| grep -o '"tag_name"[^,]*' | head -n 1 | cut -d'"' -f4)"
			[ -n "${ver}" ] && { echo "${ver}"; return; }
			ver="$(curl -sS -o /dev/null -w '%{url_effective}' -L \
				--connect-timeout 8 --max-time 20 "${m}${core_release_url}" 2>/dev/null \
				| sed -n 's#.*/tag/\(v[0-9][0-9.]*\).*#\1#p')"
			[ -n "${ver}" ] && { echo "${ver}"; return; }
		done
	;;
	*)
		ver="$(wget -q -T 10 -O - "${core_api_url}" 2>/dev/null \
			| grep -o '"tag_name"[^,]*' | head -n 1 | cut -d'"' -f4)"
		[ -n "${ver}" ] && { echo "${ver}"; return; }
		ver="$(wget -q -T 15 -O - "${core_release_url}" 2>/dev/null \
			| grep -o '/releases/tag/v[0-9][0-9.]*' | head -n 1 | sed 's#.*/##')"
		[ -n "${ver}" ] && { echo "${ver}"; return; }
		for m in $(All_Mirrors); do
			case "$m" in */) ;; *) m="$m/" ;; esac
			ver="$(wget -q -T 10 -O - "${m}${core_api_url}" 2>/dev/null \
				| grep -o '"tag_name"[^,]*' | head -n 1 | cut -d'"' -f4)"
			[ -n "${ver}" ] && { echo "${ver}"; return; }
		done
	;;
	esac
	echo ""
}

# 版本探测用：内置加速站 + 自定义前缀。与“下载所选站点”无关，
# 只要有一个能通就能拿到版本号；下载阶段才按用户选择走 Get_Mirrors。
All_Mirrors(){
	local m
	echo "$MIRROR_LIST_DEFAULT"
	m=$(uci get AdGuardHome.AdGuardHome.update_mirror 2>/dev/null)
	[ -n "$m" ] && echo "$m"
}

# 测试版（beta）没有 /releases/latest，只能从 releases.atom 里找带 -b.N 的 tag。
Beta_Atom_URLs(){
	echo "https://github.com/AdguardTeam/AdGuardHome/releases.atom"
	local m
	for m in $(All_Mirrors); do
		[ -n "$m" ] || continue
		case "$m" in */) ;; *) m="$m/" ;; esac
		echo "${m}https://github.com/AdguardTeam/AdGuardHome/releases.atom"
	done
}

# 直连 GitHub 是否可用（5 秒内能建立连接即认为可用）。
GitHub_Reachable(){
	curl -sS -o /dev/null --connect-timeout 5 --max-time 8 -L https://github.com 2>/dev/null
}

# 测单个加速站到目标的耗时（只取前 32KB，避免真的下完整个内核）。
Mirror_RTT(){
	local m="$1" u="$2" t
	case "$m" in */) ;; *) m="$m/" ;; esac
	t=$(curl -sS -o /dev/null -L -r 0-32767 -w '%{time_total}' \
		--connect-timeout 4 --max-time 8 "${m}${u}" 2>/dev/null)
	[ -n "$t" ] && echo "$t $m"
}

Mirror_RTT_List(){
	local u="$1" m r
	for m in $(Get_Mirrors); do
		r=$(Mirror_RTT "$m" "$u")
		[ -n "$r" ] && echo "$r"
	done
}

# 按实测耗时给加速站排序（最快在前）；全部失败时退回原顺序。
Order_Mirrors(){
	local u="$1" list
	list=$(Mirror_RTT_List "$u" | sort -n | awk '{print $2}')
	[ -n "$list" ] && echo "$list" || Get_Mirrors
}

# 按已选通道下载；成功返回 0，实际使用的 URL 写入 $3。
Try_Download(){
	local out="$1" url="$2" srcfile="$3" minsize="${4:-1000000}" m u size rest
	rm -f "$out"
	echo -e "\n[3/5] 下载文件"
	echo -e "  文件: ${url##*/}"

	if [ -z "${ACTIVE_MIRROR}" ] && [ "${skip_direct}" != "1" ]; then
		echo -e "  通道: GitHub 直连"
		if ${Downloader} "$out" "$url" >/dev/null 2>&1; then
			size=$(wc -c < "$out" 2>/dev/null || echo 0)
			if [ "${size:-0}" -ge "${minsize}" ]; then
				echo "$url" > "$srcfile"
				echo -e "  结果: 成功 (${size} 字节)"
				return 0
			fi
		fi
		rm -f "$out"
		echo -e "  直连失败，切换加速站"
	fi

	rest=$(Get_Mirrors | tr ' ' '\n' | awk -v a="${ACTIVE_MIRROR}" 'NF && $0!=a')
	for m in ${ACTIVE_MIRROR} ${rest}; do
		[ -n "$m" ] || continue
		case "$m" in */) ;; *) m="$m/" ;; esac
		u="${m}${url}"
		echo -e "  加速站: ${m}"
		if ${Downloader} "$out" "$u" >/dev/null 2>&1; then
			size=$(wc -c < "$out" 2>/dev/null || echo 0)
			if [ "${size:-0}" -ge "${minsize}" ]; then
				echo "$u" > "$srcfile"
				echo -e "  结果: 成功 (${size} 字节)"
				return 0
			fi
		fi
		rm -f "$out"
		echo -e "  该站点不可用，尝试下一个"
	done
	return 1
}

Check_Updates(){
	Check_Downloader
	case "${PKG}" in
	curl)
		Downloader="curl -L -k -f -sS --retry 2 --retry-delay 2 --connect-timeout 15 --max-time 900 -o"
	;;
	*)
		Downloader="wget --no-check-certificate -T 60 -O"
	;;
	esac

	echo -e "======================================================="
	echo -e " AdGuard Home 核心更新"
	echo -e "======================================================="
	echo -e "下载工具: ${PKG}"
	echo -e "执行文件: ${binpath}"

	echo -e "\n[1/5] 检查版本"
	Cloud_Version="$(Get_Cloud_Version)"
	if [[ -z ${Cloud_Version} ]]; then
		echo -e "  结果: 失败"
		echo -e "  无法从 GitHub 或加速站获取最新版本号。"
		echo -e "  可能原因: GitHub API 限流、DNS 污染、加速站不可用。"
		echo -e "  处理建议: 在「内核设置」更换加速站，或手动设置 update_url 后重试。"
		EXIT 1
	fi
	if [[ -f ${binpath} ]]; then
		Current_Version="$(${binpath} --version 2>/dev/null | grep -Eo "v[0-9].+[0-9]" | sed -r 's/(.*), c(.*)/\1/')"
	else
		Current_Version="未知"
	fi
	[[ -z ${Current_Version} ]] && Current_Version="未知"
	echo -e "  当前版本: ${Current_Version}"
	echo -e "  最新版本: ${Cloud_Version}"

	if [[ "${Cloud_Version}" == "${Current_Version}" && "$1" != force ]]; then
		echo -e "\n已是最新版本，无需更新。"
		EXIT 0
	fi

	Prepare_Mirror
	Update_Core
	EXIT 0
}

UPX_Compress(){
	Arch_upx=$(GET_Arch )
	# 取 UPX 最新 tag：直连解析跳转地址，失败再走加速站
	upx_latest_ver="$(curl -sS -o /dev/null -w '%{url_effective}' -L \
		--connect-timeout 10 --max-time 30 https://github.com/upx/upx/releases/latest 2>/dev/null \
		| sed -n 's#.*/tag/v\([0-9][0-9.]*\).*#\1#p')"
	if [[ -z "${upx_latest_ver}" ]]; then
		local m
		for m in $(All_Mirrors); do
			[ -n "$m" ] || continue
			case "$m" in */) ;; *) m="$m/" ;; esac
			upx_latest_ver="$(curl -sS -o /dev/null -w '%{url_effective}' -L \
				--connect-timeout 8 --max-time 20 "${m}https://github.com/upx/upx/releases/latest" 2>/dev/null \
				| sed -n 's#.*/tag/v\([0-9][0-9.]*\).*#\1#p')"
			[ -n "${upx_latest_ver}" ] && break
		done
	fi
	[[ -z "${upx_latest_ver}" ]] && echo -e "\n无法获取 UPX 版本, 跳过压缩" && return 0
	upx_name="upx-${upx_latest_ver}-${Arch_upx}_linux.tar.xz"
	echo -e "\n  下载 UPX 工具: ${upx_name}"
	if ! Try_Download "/tmp/${upx_name}" "https://github.com/upx/upx/releases/download/v${upx_latest_ver}/${upx_name}" /tmp/upx_src 100000; then
		echo -e "  UPX 下载失败，更新终止。"
		EXIT 1
	else
		echo -e "  UPX 下载完成"
	fi
	if ! which xz > /dev/null 2>&1; then
		if command -v opkg >/dev/null 2>&1; then
			opkg list 2>/dev/null | grep -q '^xz' || { opkg update >/dev/null 2>&1 && opkg install xz --force-depends; }
		elif command -v apk >/dev/null 2>&1; then
			apk add xz >/dev/null 2>&1
		else
			echo "软件包 xz 安装失败!" && EXIT 1
		fi
		which xz >/dev/null 2>&1 || { echo "软件包 xz 安装失败!" && EXIT 1; }
	fi
	mkdir -p /tmp/upx-${upx_latest_ver}-${Arch_upx}_linux
	echo -e "  正在解压 UPX ..."
	xz -d -c "/tmp/${upx_name}" | tar -x -C "/tmp"
	[[ ! -f /tmp/upx-${upx_latest_ver}-${Arch_upx}_linux/upx ]] && echo -e "\n${upx_name} 解压失败!" && EXIT 1
}

Update_Core(){
	rm -r /tmp/AdGuardHome_Update > /dev/null 2>&1
	mkdir -p "/tmp/AdGuardHome_Update"
	
	Arch=$(GET_Arch )
	[ -z "${Arch}" ] && echo -e "\n无法识别设备架构，更新终止。" && EXIT 1
	# 不使用 eval: 只替换两个已知占位符, 避免 update_url 里的 shell 元字符被执行
	link=$(uci get AdGuardHome.AdGuardHome.update_url 2>/dev/null)
	[ -z "${link}" ] && link="${core_download_url}"
	link=$(echo "${link}" | sed "s#\${Cloud_Version}#${Cloud_Version}#g; s#\${Arch}#${Arch}#g")

	rm -f /tmp/AdGuardHome_dl_src
	if ! Try_Download "/tmp/AdGuardHome_Update/${link##*/}" "${link}" /tmp/AdGuardHome_dl_src; then
		echo -e "\n[错误] 核心下载失败：直连与加速站均不可用。"
		rm -rf /tmp/AdGuardHome_Update
		EXIT 1
	fi
	echo -e "  实际来源: $(cat /tmp/AdGuardHome_dl_src 2>/dev/null)"
	if [[ ${link##*.} == gz ]]; then
	echo -e "\n[4/5] 校验与解压"
		if ! tar -zxf "/tmp/AdGuardHome_Update/${link##*/}" -C "/tmp/AdGuardHome_Update/" 2>/dev/null \
			|| [[ ! -e /tmp/AdGuardHome_Update/AdGuardHome ]]; then
			echo -e "  结果: 失败\n  下载内容不是合法的 tar.gz 包。"
			rm -rf "/tmp/AdGuardHome_Update" > /dev/null 2>&1
			EXIT 1
		fi
		downloadbin="/tmp/AdGuardHome_Update/AdGuardHome/AdGuardHome"
	else
		downloadbin="/tmp/AdGuardHome_Update/${link##*/}"
	fi
	chmod +x ${downloadbin}
	echo -e "  解压完成，核心大小: $(awk 'BEGIN{printf "%.2fMB\n",'$((`ls -l $downloadbin | awk '{print $5}'`))'/1000000}')"
	if [[ ${upxflag} != off ]]; then
		cp -f "$downloadbin" "${downloadbin}.orig" 2>/dev/null
		UPX_Compress
		echo -e "\n  使用 UPX 压缩，可能需要较长时间 ..."
		/tmp/upx-${upx_latest_ver}-${Arch_upx}_linux/upx $upxflag $downloadbin > /dev/null 2>&1
		if "$downloadbin" --version >/dev/null 2>&1; then
			rm -f "${downloadbin}.orig"
			echo -e "  压缩完成，核心大小: $(awk 'BEGIN{printf "%.2fMB\n",'$((`ls -l $downloadbin | awk '{print $5}'`))'/1000000}')"
		else
			mv -f "${downloadbin}.orig" "$downloadbin"
			echo -e "  UPX 压缩后无法运行，已回退为未压缩版本"
		fi
	else
		echo -e "  未启用 UPX 压缩，跳过。"
	fi
	/etc/init.d/AdGuardHome stop > /dev/null 2>&1
	echo -e "\n[5/5] 安装"
	rm -rf ${binpath}
	mv -f ${downloadbin} ${binpath} > /dev/null 2>&1
	if [[ ! -s ${binpath} ]]; then
		echo -e "  结果: 失败\n  可能是设备空间不足。可开启 UPX 压缩，或把「执行文件路径」改为 /tmp/AdGuardHome。"
		EXIT 1
	fi
	# 只删本次用到的 upx 文件，避免误删 /tmp 下其它 upx* 文件
	rm -f "/tmp/${upx_name}" 2>/dev/null
	rm -rf "/tmp/upx-${upx_latest_ver}-${Arch_upx}_linux" 2>/dev/null
	rm -rf /tmp/AdGuardHome_Update
	chmod +x ${binpath}
	echo -e "  已安装: ${binpath}"
	# 与 sirpdboy 原版一致：安装完无条件 restart。
	# restart = stop + start，既清掉 procd 里可能残留的“空实例”状态，
	# 又能在 enabled=0 时重新注册服务、enabled=1 时直接启动
	/etc/init.d/AdGuardHome enable >/dev/null 2>&1
	/etc/init.d/AdGuardHome restart >/dev/null 2>&1
	if [[ ${enabled} == 1 ]]; then
		echo -e "  服务: 已重启"
	fi
	echo -e "\n更新完成。"
}

GET_Arch() {
	local Archt=""
	# 兼容 opkg(OpenWrt<24.10) 与 apk(OpenWrt>=24.10) 两种包管理器, 并兜底读取系统架构
	if command -v opkg >/dev/null 2>&1; then
		Archt="$(opkg info kernel 2>/dev/null | grep Architecture | awk -F "[ _]" '{print($2)}')"
	elif [ -f /etc/apk/arch ]; then
		Archt="$(head -n1 /etc/apk/arch 2>/dev/null | awk -F "_" '{print $1}')"
	fi
	if [ -z "${Archt}" ]; then
		Archt="$(cat /etc/openwrt_release /etc/os-release /usr/lib/os-release 2>/dev/null | grep -m1 -E '^(DISTRIB_ARCH|OPENWRT_ARCH)=' | cut -d= -f2 | tr -d "'\"" | cut -d_ -f1)"
	fi
	[ -z "${Archt}" ] && Archt="$(uname -m | cut -d_ -f1)"
	# 与 AdGuardHome 官方 release 资源名保持一致:
	#   amd64 / 386 / arm64 / armv5|6|7 / mips_softfloat / mipsle_softfloat
	#   / mips64_softfloat / mips64le_softfloat / ppc64le / riscv64
	case "${Archt}" in
	"i386"|"i686")
		Arch="386"
	;;
	"x86"|"x86_64"|"amd64")
		Arch="amd64"
	;;
	"aarch64"|"arm64")
		Arch="arm64"
	;;
	"arm"|"armv7"|"armv7l")
		Arch="armv7"
	;;
	"armv6"|"armv6l")
		Arch="armv6"
	;;
	"armv5"|"armv5l")
		Arch="armv5"
	;;
	"mipsel"|"mipsle")
		Arch="mipsle_softfloat"
	;;
	"mips64el"|"mips64le")
		Arch="mips64le_softfloat"
	;;
	"mips")
		Arch="mips_softfloat"
	;;
	"mips64")
		Arch="mips64_softfloat"
	;;
	"ppc64le")
		Arch="ppc64le"
	;;
	"riscv64")
		Arch="riscv64"
	;;
	"powerpc"|"powerpc64"|"ppc")
		echo -e "不支持的架构: ${Archt} (AdGuardHome 只发布 ppc64le)" >&2
		EXIT 1
	;;
	*)
		echo -e "不支持的架构: ${Archt}, 若官方有对应版本请提交 issue" >&2
		EXIT 1
	;;
	esac
	echo "$Arch"
}

EXIT(){
	rm -rf /var/run/update_core $LOCKU 2>/dev/null
	[ "$(cat $PIDFILE 2>/dev/null)" = "$$" ] && rm -f "$PIDFILE"
	[[ $1 != 0 ]] && touch /var/run/update_core_error
	exit $1
}

main(){
	Check_Task ${update_mode}
	Check_Updates ${update_mode}
}

trap "EXIT 1" SIGTERM SIGINT
touch /var/run/update_core
rm -rf /var/run/update_core_error 2>/dev/null

main
