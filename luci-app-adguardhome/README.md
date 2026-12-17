<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/adguard_home_darkmode.svg">
  <img alt="AdGuard Home" src="docs/assets/adguard_home_lightmode.svg" width="300">
</picture>

# luci-app-adguardhome

<sub>AdGuard Home · OpenWrt · LuCI</sub>

**Run AdGuard Home on OpenWrt without touching a terminal.**

Install the core, route DNS, refresh blocklists and edit the YAML — all from the
router's web UI, with the same care you would put into a shell session.

[![Release](https://img.shields.io/github/v/release/MinimaxFlora/luci-app-adguardhome?style=flat-square&logo=github&color=2f81f7)](https://github.com/MinimaxFlora/luci-app-adguardhome/releases) [![Build](https://img.shields.io/github/actions/workflow/status/MinimaxFlora/luci-app-adguardhome/build.yml?style=flat-square&label=build&color=3fb950)](https://github.com/MinimaxFlora/luci-app-adguardhome/actions) [![License](https://img.shields.io/badge/license-Apache--2.0-8957e5?style=flat-square)](LICENSE) [![Architecture](https://img.shields.io/badge/architecture-all-3fb950?style=flat-square)](#)

<sub>**English** · [简体中文](docs/README_zh.md) · [繁體中文](docs/README_zh-TW.md) · [日本語](docs/README_ja.md) · [한국어](docs/README_ko.md) · [Deutsch](docs/README_de.md) · [Español](docs/README_es.md) · [Français](docs/README_fr.md) · [Italiano](docs/README_it.md) · [Português (Brasil)](docs/README_pt-BR.md) · [Nederlands](docs/README_nl.md) · [Polski](docs/README_pl.md) · [Română](docs/README_ro.md) · [Русский](docs/README_ru.md) · [Українська](docs/README_uk.md) · [Български](docs/README_bg.md) · [Ελληνικά](docs/README_el.md) · [Türkçe](docs/README_tr.md) · [العربية](docs/README_ar.md) · [فارسی](docs/README_fa.md) · [हिन्दी](docs/README_hi.md) · [বাংলা](docs/README_bn.md) · [മലയാളം](docs/README_ml.md) · [ไทย](docs/README_th.md) · [Tiếng Việt](docs/README_vi.md) · [Bahasa Indonesia](docs/README_id.md) · [Roman Urdu](docs/README_ur-Latn.md)</sub>

</div>

---

## ✨ Why this package

> AdGuard Home is excellent. Managing it on a router usually means SSH, config
> files and a service script. This package puts the whole lifecycle behind a
> clean LuCI page, and leaves the router in a state that is easy to reason about.

It is a rewrite of [sirpdboy/luci-app-adguardhome](https://github.com/sirpdboy/luci-app-adguardhome):
the Lua controller, CBI models and templates were replaced with the modern LuCI
client-side JS framework, while the service script, updater and shell tooling
were kept and hardened.

## 🚀 Quick start

**1 · Install** — grab the package for your firmware from
[Releases](https://github.com/MinimaxFlora/luci-app-adguardhome/releases):

```bash
# opkg / ipk
opkg install luci-app-adguardhome_*.ipk luci-i18n-adguardhome-zh-cn_*.ipk

# apk
apk add --allow-untrusted ./luci-app-adguardhome-*.apk ./luci-i18n-adguardhome-zh-cn-*.apk
```

**2 · Enable** — open **Services → AdGuard Home** and switch the service on in
*Basic settings*.

**3 · Get the core** — if no core is installed yet, click **Update core**. The
download walks the mirror chain when GitHub is unreachable, then starts under
procd.

**4 · Open the UI** — the AdGuard Home page is available at
`http://<router-ip>:3000` by default.

<details>
<summary><b>Build from source</b></summary>

```bash
./scripts/feeds update -a
./scripts/feeds install -a
make menuconfig        # LuCI -> Applications -> luci-app-adguardhome
make package/luci-app-adguardhome/compile V=s
```

</details>

## 🌟 Features

| | |
| :-- | :-- |
| **Core management** | Install, update or force-update AdGuard Home with live log output. Archives are validated before the binary is replaced. |
| **Mirror fallback** | Direct GitHub first, then `gh-proxy.com`, `gh-proxy.tatalvpai.vip`, `ghfast.top`; more mirrors (from OpenClash) can be picked in the UI. |
| **DNS redirection** | None, dnsmasq upstream, port 53 DNAT or port 53 exchange — switched with Save & Apply. |
| **GFW list modes** | None, upstream DNS split or IPSET split, with live status and one-click sync. Every write is checked with `--check-config`. |
| **YAML editor** | CodeMirror with validation before saving; an invalid configuration is never written to disk. |
| **Log viewer** | Ascending or descending, UTC or local time, download and clear. Large logs are read from the tail. |
| **Password tool** | Compute the administrator bcrypt hash directly in the browser. |
| **Translations** | 16 languages, each shipped as a separate `luci-i18n-adguardhome-<lang>` package. |

## 🧠 How it works

```text
LuCI form ──► UCI ──► init script ──► procd ──► AdGuard Home
   │                    │
   │                    ├── DNS redirect (dnsmasq / firewall)
   │                    ├── cron sync (GFW lists)
   │                    └── core updater (mirrors + validation)
   └── rpcd file APIs + fixed helper subcommands
```

1. The init script reads `/etc/config/AdGuardHome` and prepares the workdir.
2. The updater resolves the version, downloads through the mirror chain and
   verifies the archive before replacing the binary.
3. procd starts the core with the configured YAML path and workdir.
4. The redirect mode is applied at start and on reload, so DNS reaches AdGuard
   Home without touching the command line.
5. The UI talks to rpcd: file APIs for config and logs, fixed helper
   subcommands for privileged actions.

## ⚙️ Configuration

The main options live in `/etc/config/AdGuardHome`:

| Option | Default | Description |
| :-- | :-- | :-- |
| `enabled` | `0` | Start the service at boot |
| `binpath` | `/usr/bin/AdGuardHome` | Directory containing the core binary |
| `configpath` | `/etc/AdGuardHome.yaml` | AdGuard Home configuration file |
| `workdir` | `/etc/AdGuardHome` | Working directory for data files |
| `httpport` | `3000` | Web UI port, synchronized into `http.address` |
| `redirect` | `dnsmasq-upstream` | DNS redirection mode |
| `core_version` | `latest` | Core channel: `latest` or `beta` |
| `gfwmode` | `none` | GFW list mode |

## 🧰 Also in the box

- **Mirror self-test** — `AGH_DL_SKIP_DIRECT=1 sh /usr/share/AdGuardHome/update_core.sh force`
  skips direct access and exercises the mirror chain only.
- **Upgrade migration** — `uci-defaults` and the post-install script add options
  that older conffiles do not have.
- **Least privilege** — the frontend never executes shell commands and does not
  request `exec` on `/bin/sh`; privileged actions go through fixed helper
  subcommands and a scoped rpcd ACL.

## ❓ FAQ

<details>
<summary><b>The UI is still in English</b></summary>

Install the matching `luci-i18n-adguardhome-<lang>` package and refresh the page.
</details>

<details>
<summary><b>“Cannot get version” when updating the core</b></summary>

The GitHub API is rate limited or its DNS is poisoned. The updater falls back to
the mirror chain; you can also pick another mirror in *Core settings*.
</details>

<details>
<summary><b>The UI looks old after an upgrade</b></summary>

LuCI resource URLs carry the theme version, so the browser may keep old JS.
Press <kbd>Ctrl</kbd> + <kbd>F5</kbd> once.
</details>

## 📚 Documentation

| | |
| :-- | :-- |
| [README_zh.md](docs/README_zh.md) | 完整中文说明 |
| [CONTRIBUTING.md](CONTRIBUTING.md) | Development setup, checks and PR rules |
| [SECURITY.md](SECURITY.md) | Private vulnerability reporting |
| [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) | Community expectations |

## 🌐 Community

- **[Issues](https://github.com/MinimaxFlora/luci-app-adguardhome/issues)** — bugs and feature requests
- **[Pull requests](https://github.com/MinimaxFlora/luci-app-adguardhome/pulls)** — code, docs and translations
- **[Releases](https://github.com/MinimaxFlora/luci-app-adguardhome/releases)** — ipk and apk builds for every tag

## 🤝 Contributing

Issues and pull requests are welcome. Before submitting, run the checks in
[CONTRIBUTING.md](CONTRIBUTING.md): shell syntax, JS syntax and JSON validity.
Translations live in `po/<language>/adguardhome.po`.

## 📄 License

[Apache License 2.0](LICENSE).

Based on [sirpdboy/luci-app-adguardhome](https://github.com/sirpdboy/luci-app-adguardhome).
Thanks to the AdGuard Home team and the OpenWrt/LuCI community.

<div align="center">

<sub>Made for routers that deserve a better UI.</sub>

</div>
