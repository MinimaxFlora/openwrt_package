<div align="center">

# OpenWrt Package

**Everyday LuCI plugins and themes. Six SDK targets. One signed feed — rebuilt from source, not uploaded by hand.**

[![Build Packages](https://github.com/MinimaxFlora/openwrt_package/actions/workflows/build-packages.yml/badge.svg?branch=master)](https://github.com/MinimaxFlora/openwrt_package/actions/workflows/build-packages.yml)
![OpenWrt](https://img.shields.io/badge/OpenWrt-24.10%20%7C%2025.12-00A0E9?style=flat-square)
![Arch](https://img.shields.io/badge/arch-x86__64%20%7C%20aarch64-4B8BBE?style=flat-square)
![Feed](https://img.shields.io/badge/feed-usign%20%2B%20apk%20signed-success?style=flat-square)

[Software Source](https://package.tatalvpai.vip/)

[简体中文](README.md) · [繁體中文](README_zh_TW.md) · English · [日本語](README_ja.md) · [한국어](README_ko.md)

</div>

---

## 📦 Why this feed exists

`openwrt_package` is a curated package feed for OpenWrt and ImmortalWrt collecting the plugins people
actually install on a router: DNS and file services (`mosdns`, `openlist2`, `quickfile`), their LuCI
front-ends, disk and network utilities, and a set of modern LuCI themes. It is fully self-contained:
every dependency of every package in the catalogue — including the `v2ray-geoip` / `v2ray-geosite` data
packages `luci-app-mosdns` needs — is built and published by this feed itself.

There is no hand-built binary anywhere in this feed. Every `.ipk` and `.apk` below is produced by the public
workflow in this repository, compiled inside the official OpenWrt SDK container for the exact libc, kernel and
package-manager generation it targets, then signed on the runner and published over HTTPS.

- **The entire catalogue, on every target** — the components below plus the LuCI translation packages
  generated for each panel — across **3 architectures × 2 OpenWrt releases**.
- **Reproducible by construction** — the workflow is the only build system; read it, fork it, re-run it.
- **Signed indexes** — `usign` for 24.10, `apk` adb signing for 25.12, with this feed's own dedicated
  keys. No `--allow-untrusted` on your router.

## 🗂️ Package catalogue

### 🛠️ Services

| Package | What it is |
| :--- | :--- |
| `mosdns` | MosDNS v5 — a plugin-based DNS forwarder |
| `openlist2` | OpenList — a file list program that supports multiple storage |
| `quickfile` | QuickFile — a lightweight web file manager (Rust + Vue 3) |
| `airconnect` | AirConnect — use AirPlay to stream to UPnP/Sonos/Chromecast players |
| `bandix-plus` | Bandix Plus — network traffic monitoring daemon |
| `mentohust` | MentoHUST — Ruijie campus network authentication client |
| `autocore-arm` · `autocore-x86` | AutoCore CPU info / benchmark helpers |
| `rtp2httpd` | Multicast RTP/RTSP to unicast HTTP stream converter (China IPTV) |
| `vlmcsd` | KMS emulator |
| `geo2txt` | Converts v2ray geo data files to plain text lists |
| `v2ray-geoip` · `v2ray-geosite` | GeoIP / Geosite data files (dependency of `luci-app-mosdns`) |

### 🧩 LuCI applications

| Package | Panel |
| :--- | :--- |
| `luci-app-adguardhome` | AdGuard Home |
| `luci-app-mosdns` | MosDNS |
| `luci-app-openlist2` | OpenList |
| `luci-app-ota` | OTA firmware update |
| `luci-app-quickfile` | QuickFile file manager |
| `luci-app-diskman` | Disk Manager |
| `luci-app-eqos` | Easy QoS (per-IP speed limit) |
| `luci-app-netspeedtest` | Network speed test (iperf3 + Ookla speedtest-cli) |
| `speedtest-cli` | Ookla Speedtest CLI |
| `kmod-tcp-bbr3` | BBRv3 TCP congestion control (kernel-version locked) |
| `luci-app-bandix-plus` | Bandix Plus traffic monitoring |
| `luci-app-airconnect` | AirConnect |
| `luci-app-mentohust` | MentoHUST |
| `luci-app-socat` | Socat port forwarding |
| `luci-app-ap-modem` | Easy Access AP / Modem |
| `luci-app-rtp2httpd` | rtp2httpd |
| `luci-app-webdav` | WebDAV |
| `luci-app-vlmcsd` | vlmcsd (KMS) |
| `luci-app-ramfree` | Release RAM |
| `luci-app-aurora-config` | Configuration UI for the Aurora theme |
| `luci-app-argon-config` | Configuration UI for the Argon theme (compat) |
| `luci-app-vantage` (+ `-aps`, `-tailscale`, `-traffic`) | Vantage dashboard and add-ons |
| `luci-mod-fluentdashboard` | Fluent dashboard module |

Every panel also publishes its `luci-i18n-*` translation packages (`zh-cn`, `zh-tw`, `ru`, `fa`, …), built
straight from each app's `.po` files by `luci.mk`.

### 🎨 LuCI themes

`luci-theme-argon` · `luci-theme-aurora` · `luci-theme-carbon` · `luci-theme-design` ·
`luci-theme-fluent` · `luci-theme-fluent-lite` · `luci-theme-shadcn` · `luci-theme-vantage`

## 📥 Install

> [!IMPORTANT]
> Pick the feed URL for your **firmware release and architecture**: **24.10 uses the opkg feed, 25.12 uses
> the apk feed — do not mix them**. Import this feed's **signing public key** first (step 1 below); the
> indexes and packages are signed, so no `--allow-untrusted` is needed.

### OpenWrt 24.10 — opkg

```sh
# 1. trust the feed key
wget -O /tmp/key-build.pub https://package.tatalvpai.vip/key-build.pub
opkg-key add /tmp/key-build.pub

# 2. add the feed for your architecture
echo "src/gz package https://package.tatalvpai.vip/openwrt-24.10/$(. /etc/openwrt_release ; echo $DISTRIB_ARCH)" \
  >> /etc/opkg/customfeeds.conf

# 3. refresh
opkg update
opkg install luci-app-mosdns luci-theme-argon
```

### OpenWrt 25.12 — apk

```sh
# 1. trust the feed key
wget -O /etc/apk/keys/key-build.pem https://package.tatalvpai.vip/key-build.pem

# 2. add the feed for your architecture
echo "https://package.tatalvpai.vip/openwrt-25.12/$(cat /etc/apk/arch)/packages.adb" \
  >> /etc/apk/repositories.d/customfeeds.list

# 3. refresh
apk update
apk add luci-app-mosdns luci-theme-argon
```

Both feeds are signed with this feed's own keys in `.github/keys/`. `luci-app-mosdns` depends on
`v2ray-geoip` / `v2ray-geosite`, which this feed publishes itself — no other feed is needed. A **reboot**
after installing a LuCI package is recommended so the new menu entries load.

## 🔨 Build into your own firmware

```sh
# add this repository as a package feed
git clone https://github.com/MinimaxFlora/openwrt_package package/openwrt_package
```

Then `make menuconfig` and pick your packages. `mosdns` and `openlist2` build with the SDK's **Go
toolchain** and `quickfile` with its **Rust toolchain**; `luci-app-mosdns`'s `v2ray-geoip` / `v2ray-geosite`
dependencies are provided by the `v2ray-geodata` package in this repository.

## 🏭 How the feed is produced

```
Actions → Build Packages → Run workflow
```

Two jobs, every run:

**`build`** — 6 combinations: `x86_64`, `aarch64_generic`, `aarch64_cortex-a53` × `openwrt-24.10`,
`openwrt-25.12`. Each job clones only this feed and drives `sbwml/openwrt-gh-action-sdk` with
`ARCH=<arch>-<release>`. The job then
**asserts** that `mosdns`, `openlist2`, `quickfile`, `luci-app-mosdns`, `luci-app-openlist2` and
`luci-theme-argon` actually produced a package — a silently skipped core package fails the run instead of
shipping an incomplete feed.

**`publish`** — rebuilds every index, signs it, and force-pushes a single fresh commit to the `opkg` branch:

- 24.10: `ipkg-make-index.sh` → `Packages` → `gzip` → `usign -S` → `Packages.sig`
- 25.12: `apk adbsign` over every `.apk` (CI keys are ephemeral, so packages are re-signed with the feed key)
  → `apk mkndx --sign-key` → `packages.adb`, plus an `index.json` for tooling

### 🌳 Published tree (`opkg` branch = site root)

```
opkg
├── openwrt-24.10/
│   ├── aarch64_cortex-a53/    # *.ipk + Packages / Packages.gz / Packages.sig
│   ├── aarch64_generic/
│   └── x86_64/
├── openwrt-25.12/
│   └── <arch>/                # *.apk + packages.adb / index.json
├── key-build.pub              # usign public key (24.10)
├── key-build.pem              # EC P-256 public key (25.12)
├── CNAME · .nojekyll
└── index.html                 # Caddy-style directory listings
```

## 🔐 Repository secrets and Pages

| Secret | Used for |
| :--- | :--- |
| `OPKG_PRIVATE_KEY` | usign private key (`key-build.sec`) — signs 24.10 indexes |
| `APK_PRIVATE_KEY` | EC P-256 private key (PEM) — signs 25.12 packages and index |

These are this feed's own dedicated private keys; the matching public keys live in `.github/keys/`.
Pages: source branch `opkg`, directory `/`; custom domain `package.tatalvpai.vip`; DNS is a CNAME to
`minimaxflora.github.io` **with the Cloudflare proxy disabled (grey cloud)**, otherwise GitHub cannot issue
the certificate. GitHub Pages has no directory browsing, so `publish` regenerates `index.html` for the root
and for every `release/arch` directory via `.github/pages/make_index.py`.

> [!WARNING]
> The DNS CNAME for `package.tatalvpai.vip` must keep the **Cloudflare proxy disabled (grey cloud)**,
> otherwise GitHub Pages cannot issue the certificate.

## 🙏 Credits

Every package here is the work of its upstream project — OpenWrt, ImmortalWrt, kenzok8, sbwml, the MosDNS,
OpenList and QuickFile authors, the theme designers and many others. This repository contributes the
packaging and the delivery pipeline. Each package keeps its upstream license; the feed metadata itself is
MIT (see [LICENSE](LICENSE)).
