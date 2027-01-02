<div align="center">

# OpenWrt Package

**常用 LuCI 外掛與主題，6 個 SDK 目標，一個帶簽名的軟體源——全部由原始碼重新編譯，沒有一個是手工上傳的二進位檔。**

[![Build Packages](https://github.com/MinimaxFlora/openwrt_package/actions/workflows/build-packages.yml/badge.svg?branch=master)](https://github.com/MinimaxFlora/openwrt_package/actions/workflows/build-packages.yml)
![OpenWrt](https://img.shields.io/badge/OpenWrt-24.10%20%7C%2025.12-00A0E9?style=flat-square)
![Arch](https://img.shields.io/badge/arch-x86__64%20%7C%20aarch64-4B8BBE?style=flat-square)
![Feed](https://img.shields.io/badge/feed-usign%20%2B%20apk%20signed-success?style=flat-square)

[軟體源](https://package.tatalvpai.vip/)

[简体中文](README.md) · 繁體中文 · [English](README_en.md) · [日本語](README_ja.md) · [한국어](README_ko.md)

</div>

---

## 📦 這個源是什麼

`openwrt_package` 是一個為 OpenWrt / ImmortalWrt 維護的軟體源，收錄路由器上真正會安裝的外掛：DNS 與檔案
服務（`mosdns`、`openlist2`、`quickfile`）、它們的 LuCI 前端、磁碟與網路工具，以及一套現代 LuCI 主題。
它完全自給自足：清單裡每個套件的相依性——包括 `luci-app-mosdns` 需要的 `v2ray-geoip` / `v2ray-geosite`
資料套件——都由本源自己建置發布。

這個源裡沒有任何一個二進位檔是手工打包上傳的。每一個 `.ipk` / `.apk` 都由倉庫裡這份公開的 GitHub Actions
工作流程產出：在官方 OpenWrt SDK 容器裡按目標架構、目標發行版編譯，在 runner 上簽名，再透過 HTTPS 分發。

- **每個目標都是整份清單**——下面目錄裡的元件，加上各外掛自帶語言的 LuCI 翻譯套件——涵蓋 **3 種架構 × 2 個
  OpenWrt 版本**。
- **建置過程全程可見**——工作流程就是唯一的建置系統，可以讀、可以 fork、可以自己重跑。
- **索引與套件均簽名**——24.10 用 `usign`，25.12 用 `apk` adb 簽名，使用本源專屬金鑰。
  路由器上不需要 `--allow-untrusted`。

## 🗂️ 軟體包清單

### 🛠️ 服務程式

| 軟體包 | 說明 |
| :--- | :--- |
| `mosdns` | MosDNS v5——外掛式 DNS 轉發器 |
| `openlist2` | OpenList——支援多種儲存的檔案列表程式 |
| `quickfile` | QuickFile——輕量 Web 檔案管理器（Rust + Vue 3） |
| `airconnect` | AirConnect——用 AirPlay 串流到 UPnP/Sonos/Chromecast |
| `bandix-plus` | Bandix Plus——網路流量監控守護程序 |
| `mentohust` | MentoHUST——銳捷校園網路認證用戶端 |
| `autocore-arm` · `autocore-x86` | AutoCore CPU 資訊 / 跑分工具 |
| `rtp2httpd` | 多播 RTP/RTSP 轉單播 HTTP 串流（中國 IPTV） |
| `vlmcsd` | KMS 模擬器 |
| `geo2txt` | 把 v2ray geo 資料檔案轉成純文字列表 |
| `v2ray-geoip` · `v2ray-geosite` | GeoIP / Geosite 資料檔案（`luci-app-mosdns` 的相依套件） |

### 🧩 LuCI 外掛

| 軟體包 | 面板 |
| :--- | :--- |
| `luci-app-adguardhome` | AdGuard Home |
| `luci-app-mosdns` | MosDNS |
| `luci-app-openlist2` | OpenList |
| `luci-app-ota` | OTA 韌體線上升級 |
| `luci-app-quickfile` | QuickFile 檔案管理器 |
| `luci-app-diskman` | 磁碟管理 |
| `luci-app-eqos` | Easy QoS（依 IP 限速） |
| `luci-app-netspeedtest` | 網路測速（iperf3 + Ookla speedtest-cli） |
| `speedtest-cli` | Ookla Speedtest 命令列 |
| `kmod-tcp-bbr3` | BBRv3 TCP 壅塞控制（鎖定核心版本） |
| `luci-app-bandix-plus` | Bandix Plus 流量監控 |
| `luci-app-airconnect` | AirConnect |
| `luci-app-mentohust` | MentoHUST |
| `luci-app-socat` | Socat 連接埠轉發 |
| `luci-app-ap-modem` | AP / 光貓便捷存取 |
| `luci-app-rtp2httpd` | rtp2httpd |
| `luci-app-webdav` | WebDAV |
| `luci-app-vlmcsd` | vlmcsd（KMS） |
| `luci-app-ramfree` | 釋放記憶體 |
| `luci-app-aurora-config` | Aurora 主題設定介面 |
| `luci-app-argon-config` | Argon 主題設定介面（相容套件） |
| `luci-app-vantage`（含 `-aps`、`-tailscale`、`-traffic`） | Vantage 面板與擴充 |
| `luci-mod-fluentdashboard` | Fluent 儀表板模組 |

每個面板還會產出各自的 `luci-i18n-*` 翻譯套件（`zh-cn`、`zh-tw`、`ru`、`fa` 等），由 `luci.mk` 從各應用程式的
`.po` 檔案直接產生。

### 🎨 LuCI 主題

`luci-theme-argon` · `luci-theme-aurora` · `luci-theme-carbon` · `luci-theme-design` ·
`luci-theme-fluent` · `luci-theme-fluent-lite` · `luci-theme-shadcn` · `luci-theme-vantage`

## 📥 安裝

> [!IMPORTANT]
> 源地址必須依**韌體版本與架構**選對：**24.10 用 opkg 源，25.12 用 apk 源，不要混用**。新增源之前先依下面
> 第 1 步匯入本源的**簽名公鑰**；索引與套件均已簽名，不需要 `--allow-untrusted`。

### OpenWrt 24.10 — opkg

```sh
# 1. 匯入源公鑰
wget -O /tmp/key-build.pub https://package.tatalvpai.vip/key-build.pub
opkg-key add /tmp/key-build.pub

# 2. 依目前架構新增源
echo "src/gz package https://package.tatalvpai.vip/openwrt-24.10/$(. /etc/openwrt_release ; echo $DISTRIB_ARCH)" \
  >> /etc/opkg/customfeeds.conf

# 3. 重新整理並安裝
opkg update
opkg install luci-app-mosdns luci-theme-argon
```

### OpenWrt 25.12 — apk

```sh
# 1. 匯入源公鑰
wget -O /etc/apk/keys/key-build.pem https://package.tatalvpai.vip/key-build.pem

# 2. 依目前架構新增源
echo "https://package.tatalvpai.vip/openwrt-25.12/$(cat /etc/apk/arch)/packages.adb" \
  >> /etc/apk/repositories.d/customfeeds.list

# 3. 重新整理並安裝
apk update
apk add luci-app-mosdns luci-theme-argon
```

兩套源分別用 `.github/keys/` 裡本源專屬的金鑰簽名。`luci-app-mosdns` 相依的 `v2ray-geoip` /
`v2ray-geosite` 由本源自己發布，不需要新增其他源。裝完 LuCI 外掛建議**重新開機一次**，讓新選單項目載入出來。

## 🔨 編譯進自己的韌體

```sh
# 把本倉庫作為套件目錄加入
git clone https://github.com/MinimaxFlora/openwrt_package package/openwrt_package
```

然後 `make menuconfig` 勾選需要的套件即可。`mosdns`、`openlist2` 用 SDK 的 **Go 工具鏈**編譯，`quickfile`
用 SDK 的 **Rust 工具鏈**；`luci-app-mosdns` 相依的 `v2ray-geoip` / `v2ray-geosite` 由本倉庫的
`v2ray-geodata` 套件提供。

## 🏭 這個源是怎麼產出的

```
Actions → Build Packages → Run workflow
```

每次執行兩個 job：

**`build`**——6 個組合：`x86_64`、`aarch64_generic`、`aarch64_cortex-a53` × `openwrt-24.10`、
`openwrt-25.12`。每個 job 只複製本倉庫，以 `ARCH=<架構>-<版本>` 呼叫
`sbwml/openwrt-gh-action-sdk`，最後**強制斷言** `mosdns`、
`openlist2`、`quickfile`、`luci-app-mosdns`、`luci-app-openlist2`、`luci-theme-argon` 確實產出了套件——
核心套件被靜默跳過會直接讓這次執行失敗，而不是發布一個缺件的源。

**`publish`**——重建並簽名全部索引，然後把一個全新的單次提交強制推送到 `opkg` 分支：

- 24.10：`ipkg-make-index.sh` → `Packages` → `gzip` → `usign -S` → `Packages.sig`
- 25.12：對每個 `.apk` 執行 `apk adbsign`（CI 建置金鑰是一次性的，必須用源私鑰重簽）→
  `apk mkndx --sign-key` 產生 `packages.adb`，同時產生 `index.json`

### 🌳 發布後的目錄結構（`opkg` 分支 = 站點根目錄）

```
opkg
├── openwrt-24.10/
│   ├── aarch64_cortex-a53/    # *.ipk + Packages / Packages.gz / Packages.sig
│   ├── aarch64_generic/
│   └── x86_64/
├── openwrt-25.12/
│   └── <arch>/                # *.apk + packages.adb / index.json
├── key-build.pub              # usign 公鑰（24.10）
├── key-build.pem              # EC P-256 公鑰（25.12）
├── CNAME · .nojekyll
└── index.html                 # Caddy 風格的目錄瀏覽頁
```

## 🔐 倉庫 Secrets 與 Pages 設定

| Secret | 用途 |
| :--- | :--- |
| `OPKG_PRIVATE_KEY` | usign 私鑰（`key-build.sec`），簽 24.10 索引 |
| `APK_PRIVATE_KEY` | EC P-256 私鑰（PEM），簽 25.12 的套件與索引 |

這兩個私鑰是本源專屬的，對應公鑰在 `.github/keys/`。Pages：源分支 `opkg`、目錄 `/`；
自訂網域 `package.tatalvpai.vip`；DNS 是到 `minimaxflora.github.io` 的 CNAME，**必須關閉 Cloudflare
代理（灰雲）**，否則 GitHub 無法簽發憑證。GitHub Pages 沒有目錄瀏覽，所以 `publish` 發布時用
`.github/pages/make_index.py` 為根目錄和每個 `版本/架構` 目錄重新產生 `index.html`。

> [!WARNING]
> `package.tatalvpai.vip` 的 DNS CNAME 必須保持 **Cloudflare 代理關閉（灰雲）**，否則 GitHub Pages
> 無法簽發憑證。

## 🙏 致謝

這裡的每個套件都來自上游專案：OpenWrt、ImmortalWrt、kenzok8、sbwml、MosDNS、OpenList、QuickFile 的作者、
各主題設計者以及許多其他貢獻者。本倉庫提供的是打包方式與分發管線。每個套件保留其上游授權，源中繼資料
本身為 MIT（見 [LICENSE](LICENSE)）。
