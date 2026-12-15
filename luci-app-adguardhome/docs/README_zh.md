<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/adguard_home_darkmode.svg">
  <img alt="AdGuard Home" src="assets/adguard_home_lightmode.svg" width="300">
</picture>

# luci-app-adguardhome

<sub>AdGuard Home · OpenWrt · LuCI</sub>

**在 OpenWrt 上跑 AdGuard Home，不用碰命令行。**

装内核、改 DNS、更新规则、编辑 YAML——全部在路由器网页里完成，
同时保留你对系统状态的掌控感。

[![Release](https://img.shields.io/github/v/release/MinimaxFlora/luci-app-adguardhome?style=flat-square&logo=github&color=2f81f7)](https://github.com/MinimaxFlora/luci-app-adguardhome/releases) [![Build](https://img.shields.io/github/actions/workflow/status/MinimaxFlora/luci-app-adguardhome/build.yml?style=flat-square&label=build&color=3fb950)](https://github.com/MinimaxFlora/luci-app-adguardhome/actions) [![License](https://img.shields.io/badge/license-Apache--2.0-8957e5?style=flat-square)](../LICENSE) [![Architecture](https://img.shields.io/badge/architecture-all-3fb950?style=flat-square)](#)

<sub>[English](../README.md) · **简体中文** · [繁體中文](README_zh-TW.md) · [日本語](README_ja.md) · [한국어](README_ko.md) · [Deutsch](README_de.md) · [Español](README_es.md) · [Français](README_fr.md) · [Italiano](README_it.md) · [Português (Brasil)](README_pt-BR.md) · [Nederlands](README_nl.md) · [Polski](README_pl.md) · [Română](README_ro.md) · [Русский](README_ru.md) · [Українська](README_uk.md) · [Български](README_bg.md) · [Ελληνικά](README_el.md) · [Türkçe](README_tr.md) · [العربية](README_ar.md) · [فارسی](README_fa.md) · [हिन्दी](README_hi.md) · [বাংলা](README_bn.md) · [മലയാളം](README_ml.md) · [ไทย](README_th.md) · [Tiếng Việt](README_vi.md) · [Bahasa Indonesia](README_id.md) · [Roman Urdu](README_ur-Latn.md)</sub>

</div>

---

## ✨ 为什么用它

> AdGuard Home 本身很好，但在路由器上管理它通常意味着 SSH、配置文件和服务脚本。
> 这个包把整套生命周期放进一个干净的 LuCI 页面，同时让路由器的状态保持可推理。

本项目由 [sirpdboy/luci-app-adguardhome](https://github.com/sirpdboy/luci-app-adguardhome) 重写而来：
Lua 控制器、CBI 模型与模板替换为现代 LuCI 客户端 JS 框架，服务脚本、更新器与 Shell 工具保留并加固。

## 🚀 快速开始

**1 · 安装** —— 从 [Releases](https://github.com/MinimaxFlora/luci-app-adguardhome/releases) 下载对应固件的包：

```bash
# opkg / ipk
opkg install luci-app-adguardhome_*.ipk luci-i18n-adguardhome-zh-cn_*.ipk

# apk
apk add --allow-untrusted ./luci-app-adguardhome-*.apk ./luci-i18n-adguardhome-zh-cn-*.apk
```

**2 · 启用** —— 打开 **服务 → AdGuard Home**，在 *主要设置* 中开启服务。

**3 · 安装内核** —— 如果还没有内核，点 **更新核心版本**。GitHub 不可达时会走加速站，
校验通过后由 procd 启动。

**4 · 打开界面** —— 默认地址是 `http://<路由器IP>:3000`。

<details>
<summary><b>从源码编译</b></summary>

```bash
./scripts/feeds update -a
./scripts/feeds install -a
make menuconfig        # LuCI -> Applications -> luci-app-adguardhome
make package/luci-app-adguardhome/compile V=s
```

</details>

## 🌟 功能特性

| | |
| :-- | :-- |
| **内核管理** | 安装、更新或强制更新 AdGuard Home，实时输出日志；归档校验通过后才替换二进制。 |
| **加速站回退** | 直连 GitHub 失败后依次尝试 `gh-proxy.com`、`gh-proxy.tatalvpai.vip`、`ghfast.top`、`gh-proxy.net` 界面上可选择首选站点。 |
| **DNS 重定向** | 无 / dnsmasq 上游 / 53 端口 DNAT / 53 端口替换，保存并应用即可切换。 |
| **GFW 列表模式** | 无 / 上游 DNS 分流 / IPSET 分流，带状态显示与一键同步；每次写入都执行 `--check-config`。 |
| **YAML 编辑器** | CodeMirror + 保存前校验，非法配置不会写入磁盘。 |
| **日志查看** | 正序/逆序、UTC/本地时间、下载与清空；大日志只读末尾。 |
| **密码工具** | 在浏览器里计算管理员 bcrypt 密码。 |
| **多语言** | 16 种语言，分别打包为 `luci-i18n-adguardhome-<lang>`。 |

## 🧠 工作原理

```text
LuCI 表单 ──► UCI ──► init 脚本 ──► procd ──► AdGuard Home
   │                    │
   │                    ├── DNS 重定向（dnsmasq / 防火墙）
   │                    ├── 定时同步 GFW 列表
   │                    └── 内核更新（加速站 + 校验）
   └── rpcd 文件接口 + 固定 helper 子命令
```

1. init 脚本读取 `/etc/config/AdGuardHome` 并准备工作目录。
2. 更新器解析版本号，通过加速站下载并校验归档，然后替换二进制。
3. procd 按配置里的 YAML 路径与工作目录启动内核。
4. 重定向模式在启动与重载时生效，DNS 无需命令行即可转给 AdGuard Home。
5. 前端通过 rpcd 与路由器交互：配置与日志走文件接口，特权操作走固定 helper 子命令。

## ⚙️ 配置项

主要选项位于 `/etc/config/AdGuardHome`：

| 选项 | 默认值 | 说明 |
| :-- | :-- | :-- |
| `enabled` | `0` | 开机启动服务 |
| `binpath` | `/usr/bin/AdGuardHome` | 存放内核二进制的目录 |
| `configpath` | `/etc/AdGuardHome.yaml` | AdGuard Home 配置文件 |
| `workdir` | `/etc/AdGuardHome` | 数据文件工作目录 |
| `httpport` | `3000` | Web 界面端口，同步到 `http.address` |
| `redirect` | `dnsmasq-upstream` | DNS 重定向模式 |
| `core_version` | `latest` | 内核通道：`latest` 或 `beta` |
| `gfwmode` | `none` | GFW 列表模式 |

## 🧰 还有这些

- **加速链路自检** —— `AGH_DL_SKIP_DIRECT=1 sh /usr/share/AdGuardHome/update_core.sh force`
  跳过直连，只验证加速站。
- **升级迁移** —— `uci-defaults` 与安装后脚本会自动补齐旧 conffile 缺少的选项。
- **最小权限** —— 前端不执行 shell 命令，也不申请 `/bin/sh` 的 `exec`；
  特权操作走固定 helper 子命令和受限的 rpcd ACL。

## ❓ 常见问题

<details>
<summary><b>界面仍是英文</b></summary>

安装对应语言的 `luci-i18n-adguardhome-<lang>` 包，然后刷新页面。
</details>

<details>
<summary><b>更新内核时提示“无法获取版本号”</b></summary>

GitHub API 被限流或其 DNS 被污染。脚本会回退到加速站，也可以在 *内核设置* 里换一个站点。
</details>

<details>
<summary><b>升级后界面还是旧样子</b></summary>

LuCI 静态资源带主题版本号，浏览器可能仍在用旧 JS。按一次
<kbd>Ctrl</kbd> + <kbd>F5</kbd> 即可。
</details>

## 📚 文档

| | |
| :-- | :-- |
| [README.md](../README.md) | Full English documentation |
| [CONTRIBUTING.md](../CONTRIBUTING.md) | 开发环境、检查项与 PR 规范 |
| [SECURITY.md](../SECURITY.md) | 私密报告安全问题 |
| [CODE_OF_CONDUCT.md](../CODE_OF_CONDUCT.md) | 社区行为准则 |

## 🌐 社区

- **[Issues](https://github.com/MinimaxFlora/luci-app-adguardhome/issues)** —— 问题反馈与功能建议
- **[Pull requests](https://github.com/MinimaxFlora/luci-app-adguardhome/pulls)** —— 代码、文档与翻译
- **[Releases](https://github.com/MinimaxFlora/luci-app-adguardhome/releases)** —— 每个 tag 的 ipk 与 apk

## 🤝 参与贡献

欢迎提交 Issue 和 PR。提交前请按 [CONTRIBUTING.md](../CONTRIBUTING.md) 跑一遍检查：
Shell 语法、JS 语法、JSON 合法性。翻译文件位于 `po/<语言>/adguardhome.po`。

## 📄 许可

[Apache License 2.0](../LICENSE)。

本项目基于 [sirpdboy/luci-app-adguardhome](https://github.com/sirpdboy/luci-app-adguardhome)，
感谢 AdGuard Home 团队与 OpenWrt/LuCI 社区。

<div align="center">

<sub>为值得更好界面的路由器而做。</sub>

</div>
