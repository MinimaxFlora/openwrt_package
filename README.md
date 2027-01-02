<div align="center">

# OpenWrt Package

**常用 LuCI 插件与主题，6 个 SDK 目标，一个带签名的软件源——全部由源码重新编译，没有一个是手工上传的二进制。**

[![Build Packages](https://github.com/MinimaxFlora/openwrt_package/actions/workflows/build-packages.yml/badge.svg?branch=master)](https://github.com/MinimaxFlora/openwrt_package/actions/workflows/build-packages.yml)
![OpenWrt](https://img.shields.io/badge/OpenWrt-24.10%20%7C%2025.12-00A0E9?style=flat-square)
![Arch](https://img.shields.io/badge/arch-x86__64%20%7C%20aarch64-4B8BBE?style=flat-square)
![Feed](https://img.shields.io/badge/feed-usign%20%2B%20apk%20signed-success?style=flat-square)

[软件源](https://package.tatalvpai.vip/)

简体中文 · [繁體中文](README_zh_TW.md) · [English](README_en.md) · [日本語](README_ja.md) · [한국어](README_ko.md)

</div>

---

## 📦 这个源是什么

`openwrt_package` 是一个为 OpenWrt / ImmortalWrt 维护的软件源，收录路由器上真正会装的插件：DNS 与文件
服务（`mosdns`、`openlist2`、`quickfile`）、它们的 LuCI 前端、磁盘与网络工具，以及一套现代 LuCI 主题。
它完全自给自足：清单里每个包的依赖——包括 `luci-app-mosdns` 需要的 `v2ray-geoip` / `v2ray-geosite`
数据包——都由本源自己构建发布。

这个源里没有任何一个二进制是手工打包上传的。每一个 `.ipk` / `.apk` 都由仓库里这份公开的 GitHub Actions
工作流产出：在官方 OpenWrt SDK 容器里按目标架构、目标发行版编译，在 runner 上签名，再通过 HTTPS 分发。

- **每个目标都是整份清单**——下面目录里的组件，加上各插件自带语言的 LuCI 翻译包——覆盖 **3 种架构 × 2 个
  OpenWrt 版本**。
- **构建过程全程可见**——工作流就是唯一的构建系统，可以读、可以 fork、可以自己重跑。
- **索引与包均签名**——24.10 用 `usign`，25.12 用 `apk` adb 签名，使用本源专属密钥。
  路由器上不需要 `--allow-untrusted`。

## 🗂️ 软件包清单

### 🛠️ 服务程序

| 软件包 | 说明 |
| :--- | :--- |
| `mosdns` | MosDNS v5——插件式 DNS 转发器 |
| `openlist2` | OpenList——支持多种存储的文件列表程序 |
| `quickfile` | QuickFile——轻量 Web 文件管理器（Rust + Vue 3） |
| `airconnect` | AirConnect——用 AirPlay 推流到 UPnP/Sonos/Chromecast |
| `bandix-plus` | Bandix Plus——网络流量监控守护进程 |
| `mentohust` | MentoHUST——锐捷校园网认证客户端 |
| `autocore-arm` · `autocore-x86` | AutoCore CPU 信息 / 跑分工具 |
| `rtp2httpd` | 组播 RTP/RTSP 转单播 HTTP 流（中国 IPTV） |
| `vlmcsd` | KMS 模拟器 |
| `geo2txt` | 把 v2ray geo 数据文件转成纯文本列表 |
| `v2ray-geoip` · `v2ray-geosite` | GeoIP / Geosite 数据文件（`luci-app-mosdns` 的依赖） |

### 🧩 LuCI 插件

| 软件包 | 面板 |
| :--- | :--- |
| `luci-app-adguardhome` | AdGuard Home |
| `luci-app-mosdns` | MosDNS |
| `luci-app-openlist2` | OpenList |
| `luci-app-ota` | OTA 固件在线升级 |
| `luci-app-quickfile` | QuickFile 文件管理器 |
| `luci-app-diskman` | 磁盘管理 |
| `luci-app-eqos` | Easy QoS（按 IP 限速） |
| `luci-app-netspeedtest` | 网络测速（iperf3 + Ookla speedtest-cli） |
| `speedtest-cli` | Ookla Speedtest 命令行 |
| `kmod-tcp-bbr3` | BBRv3 TCP 拥塞控制（锁定内核版本） |
| `luci-app-bandix-plus` | Bandix Plus 流量监控 |
| `luci-app-airconnect` | AirConnect |
| `luci-app-mentohust` | MentoHUST |
| `luci-app-socat` | Socat 端口转发 |
| `luci-app-ap-modem` | AP / 光猫便捷访问 |
| `luci-app-rtp2httpd` | rtp2httpd |
| `luci-app-webdav` | WebDAV |
| `luci-app-vlmcsd` | vlmcsd（KMS） |
| `luci-app-ramfree` | 释放内存 |
| `luci-app-aurora-config` | Aurora 主题配置界面 |
| `luci-app-argon-config` | Argon 主题配置界面（兼容包） |
| `luci-app-vantage`（含 `-aps`、`-tailscale`、`-traffic`） | Vantage 面板与扩展 |
| `luci-mod-fluentdashboard` | Fluent 仪表盘模块 |

每个面板还会产出各自的 `luci-i18n-*` 翻译包（`zh-cn`、`zh-tw`、`ru`、`fa` 等），由 `luci.mk` 从各应用的
`.po` 文件直接生成。

### 🎨 LuCI 主题

`luci-theme-argon` · `luci-theme-aurora` · `luci-theme-carbon` · `luci-theme-design` ·
`luci-theme-fluent` · `luci-theme-fluent-lite` · `luci-theme-shadcn` · `luci-theme-vantage`

## 📥 安装

> [!IMPORTANT]
> 源地址必须按**固件版本与架构**选对：**24.10 用 opkg 源，25.12 用 apk 源，不要混用**。添加源前先按下面
> 第 1 步导入本源的**签名公钥**；索引与包均已签名，不需要 `--allow-untrusted`。

### OpenWrt 24.10 — opkg

```sh
# 1. 导入源公钥
wget -O /tmp/key-build.pub https://package.tatalvpai.vip/key-build.pub
opkg-key add /tmp/key-build.pub

# 2. 按当前架构添加源
echo "src/gz package https://package.tatalvpai.vip/openwrt-24.10/$(. /etc/openwrt_release ; echo $DISTRIB_ARCH)" \
  >> /etc/opkg/customfeeds.conf

# 3. 刷新并安装
opkg update
opkg install luci-app-mosdns luci-theme-argon
```

### OpenWrt 25.12 — apk

```sh
# 1. 导入源公钥
wget -O /etc/apk/keys/key-build.pem https://package.tatalvpai.vip/key-build.pem

# 2. 按当前架构添加源
echo "https://package.tatalvpai.vip/openwrt-25.12/$(cat /etc/apk/arch)/packages.adb" \
  >> /etc/apk/repositories.d/customfeeds.list

# 3. 刷新并安装
apk update
apk add luci-app-mosdns luci-theme-argon
```

两套源分别用 `.github/keys/` 里本源专属的密钥签名。`luci-app-mosdns` 依赖的 `v2ray-geoip` /
`v2ray-geosite` 由本源自己发布，不需要添加其他源。装完 LuCI 插件建议**重启一次**，让新菜单项加载出来。

## 🔨 编译进自己的固件

```sh
# 把本仓库作为包目录加入
git clone https://github.com/MinimaxFlora/openwrt_package package/openwrt_package
```

然后 `make menuconfig` 勾选需要的包即可。`mosdns`、`openlist2` 用 SDK 的 **Go 工具链**编译，`quickfile`
用 SDK 的 **Rust 工具链**；`luci-app-mosdns` 依赖的 `v2ray-geoip` / `v2ray-geosite` 由本仓库的
`v2ray-geodata` 包提供。

## 🏭 这个源是怎么产出的

```
Actions → Build Packages → Run workflow
```

每次运行两个 job：

**`build`**——6 个组合：`x86_64`、`aarch64_generic`、`aarch64_cortex-a53` × `openwrt-24.10`、
`openwrt-25.12`。每个 job 只克隆本仓库，以 `ARCH=<架构>-<版本>` 调用
`sbwml/openwrt-gh-action-sdk`，最后**强制断言** `mosdns`、
`openlist2`、`quickfile`、`luci-app-mosdns`、`luci-app-openlist2`、`luci-theme-argon` 确实产出了包——
核心包被静默跳过会直接让这次运行失败，而不是发布一个缺件的源。

**`publish`**——重建并签名全部索引，然后把一个全新的单次提交强推到 `opkg` 分支：

- 24.10：`ipkg-make-index.sh` → `Packages` → `gzip` → `usign -S` → `Packages.sig`
- 25.12：对每个 `.apk` 执行 `apk adbsign`（CI 构建密钥是一次性的，必须用源私钥重签）→
  `apk mkndx --sign-key` 生成 `packages.adb`，同时生成 `index.json`

### 🌳 发布后的目录结构（`opkg` 分支 = 站点根目录）

```
opkg
├── openwrt-24.10/
│   ├── aarch64_cortex-a53/    # *.ipk + Packages / Packages.gz / Packages.sig
│   ├── aarch64_generic/
│   └── x86_64/
├── openwrt-25.12/
│   └── <arch>/                # *.apk + packages.adb / index.json
├── key-build.pub              # usign 公钥（24.10）
├── key-build.pem              # EC P-256 公钥（25.12）
├── CNAME · .nojekyll
└── index.html                 # Caddy 风格的目录浏览页
```

## 🔐 仓库 Secrets 与 Pages 配置

| Secret | 用途 |
| :--- | :--- |
| `OPKG_PRIVATE_KEY` | usign 私钥（`key-build.sec`），签 24.10 索引 |
| `APK_PRIVATE_KEY` | EC P-256 私钥（PEM），签 25.12 的包与索引 |

这两个私钥是本源专属的，对应公钥在 `.github/keys/`。Pages：源分支 `opkg`、目录 `/`；
自定义域名 `package.tatalvpai.vip`；DNS 是到 `minimaxflora.github.io` 的 CNAME，**必须关闭 Cloudflare
代理（灰云）**，否则 GitHub 无法签发证书。GitHub Pages 没有目录浏览，所以 `publish` 发布时用
`.github/pages/make_index.py` 为根目录和每个 `版本/架构` 目录重新生成 `index.html`。

> [!WARNING]
> `package.tatalvpai.vip` 的 DNS CNAME 必须保持 **Cloudflare 代理关闭（灰云）**，否则 GitHub Pages
> 无法签发证书。

## 🙏 致谢

这里的每个包都来自上游项目：OpenWrt、ImmortalWrt、kenzok8、sbwml、MosDNS、OpenList、QuickFile 的作者、
各主题设计者以及许多其他贡献者。本仓库提供的是打包方式与分发管线。每个包保留其上游许可证，源元数据
本身为 MIT（见 [LICENSE](LICENSE)）。
