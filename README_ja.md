<div align="center">

# OpenWrt Package

**定番の LuCI プラグインとテーマ。6 つの SDK ターゲット。署名付きフィード 1 つ——すべてソースから再ビルドされ、手作業でアップロードされたバイナリはありません。**

[![Build Packages](https://github.com/MinimaxFlora/openwrt_package/actions/workflows/build-packages.yml/badge.svg?branch=master)](https://github.com/MinimaxFlora/openwrt_package/actions/workflows/build-packages.yml)
![OpenWrt](https://img.shields.io/badge/OpenWrt-24.10%20%7C%2025.12-00A0E9?style=flat-square)
![Arch](https://img.shields.io/badge/arch-x86__64%20%7C%20aarch64-4B8BBE?style=flat-square)
![Feed](https://img.shields.io/badge/feed-usign%20%2B%20apk%20signed-success?style=flat-square)

[ソフトウェアソース](https://package.tatalvpai.vip/)

[简体中文](README.md) · [繁體中文](README_zh_TW.md) · [English](README_en.md) · 日本語 · [한국어](README_ko.md)

</div>

---

## 📦 このフィードの目的

`openwrt_package` は OpenWrt / ImmortalWrt 向けのパッケージフィードで、ルーターに実際にインストールされる
プラグインを集めています：DNS とファイルサービス（`mosdns`、`openlist2`、`quickfile`）、それらの LuCI
フロントエンド、ディスクとネットワークのユーティリティ、そしてモダンな LuCI テーマ一式です。完全に
自己完結しており、カタログ内のすべてのパッケージの依存関係——`luci-app-mosdns` が必要とする
`v2ray-geoip` / `v2ray-geosite` データパッケージを含め——はこのフィード自体がビルドして公開しています。

このフィードに手作業でビルドされたバイナリは一切ありません。以下のすべての `.ipk` と `.apk` は、この
リポジトリの公開ワークフローによって生成され、対象の libc、カーネル、パッケージマネージャーの世代に
正確に合わせた公式 OpenWrt SDK コンテナ内でコンパイルされ、runner 上で署名されて HTTPS で公開されます。

- **すべてのターゲットでカタログ全体**——以下のコンポーネントに加え、各パネル向けに生成される LuCI
  翻訳パッケージ——**3 アーキテクチャ × 2 つの OpenWrt リリース**に対応。
- **構造的に再現可能**——ワークフローが唯一のビルドシステムです。読んで、fork して、再実行できます。
- **署名付きインデックス**——24.10 は `usign`、25.12 は `apk` adb 署名で、このフィード専用の鍵を使用。
  ルーターで `--allow-untrusted` は不要です。

## 🗂️ パッケージカタログ

### 🛠️ サービス

| パッケージ | 説明 |
| :--- | :--- |
| `mosdns` | MosDNS v5——プラグインベースの DNS フォワーダー |
| `openlist2` | OpenList——複数のストレージに対応するファイルリストプログラム |
| `quickfile` | QuickFile——軽量な Web ファイルマネージャー（Rust + Vue 3） |
| `airconnect` | AirConnect——AirPlay で UPnP/Sonos/Chromecast プレーヤーへストリーミング |
| `bandix-plus` | Bandix Plus——ネットワークトラフィック監視デーモン |
| `mentohust` | MentoHUST——Ruijie キャンパスネットワーク認証クライアント |
| `autocore-arm` · `autocore-x86` | AutoCore CPU 情報 / ベンチマークヘルパー |
| `rtp2httpd` | マルチキャスト RTP/RTSP からユニキャスト HTTP へのストリーム変換（中国 IPTV） |
| `vlmcsd` | KMS エミュレーター |
| `geo2txt` | v2ray geo データファイルをプレーンテキストリストに変換 |
| `v2ray-geoip` · `v2ray-geosite` | GeoIP / Geosite データファイル（`luci-app-mosdns` の依存関係） |

### 🧩 LuCI アプリケーション

| パッケージ | パネル |
| :--- | :--- |
| `luci-app-adguardhome` | AdGuard Home |
| `luci-app-mosdns` | MosDNS |
| `luci-app-openlist2` | OpenList |
| `luci-app-ota` | OTA ファームウェアアップデート |
| `luci-app-quickfile` | QuickFile ファイルマネージャー |
| `luci-app-diskman` | ディスクマネージャー |
| `luci-app-eqos` | Easy QoS（IP ごとの速度制限） |
| `luci-app-netspeedtest` | ネットワーク速度テスト（iperf3 + Ookla speedtest-cli） |
| `speedtest-cli` | Ookla Speedtest CLI |
| `kmod-tcp-bbr3` | BBRv3 TCP 輻輳制御（カーネルバージョン固定） |
| `luci-app-bandix-plus` | Bandix Plus トラフィック監視 |
| `luci-app-airconnect` | AirConnect |
| `luci-app-mentohust` | MentoHUST |
| `luci-app-socat` | Socat ポートフォワーディング |
| `luci-app-ap-modem` | AP / モデムへの簡単アクセス |
| `luci-app-rtp2httpd` | rtp2httpd |
| `luci-app-webdav` | WebDAV |
| `luci-app-vlmcsd` | vlmcsd（KMS） |
| `luci-app-ramfree` | RAM の解放 |
| `luci-app-aurora-config` | Aurora テーマの設定 UI |
| `luci-app-argon-config` | Argon テーマの設定 UI（互換） |
| `luci-app-vantage`（`-aps`、`-tailscale`、`-traffic` を含む） | Vantage ダッシュボードとアドオン |
| `luci-mod-fluentdashboard` | Fluent ダッシュボードモジュール |

各パネルは `luci-i18n-*` 翻訳パッケージ（`zh-cn`、`zh-tw`、`ru`、`fa` など）も公開しており、`luci.mk` が
各アプリの `.po` ファイルから直接ビルドします。

### 🎨 LuCI テーマ

`luci-theme-argon` · `luci-theme-aurora` · `luci-theme-carbon` · `luci-theme-design` ·
`luci-theme-fluent` · `luci-theme-fluent-lite` · `luci-theme-shadcn` · `luci-theme-vantage`

## 📥 インストール

> [!IMPORTANT]
> フィード URL は**ファームウェアのリリースとアーキテクチャ**に合わせて選んでください：**24.10 は opkg
> フィード、25.12 は apk フィードを使い、混用しないでください**。フィードを追加する前に、まず下の手順 1 で
> このフィードの**署名用公開鍵**を取り込んでください。インデックスとパッケージは署名済みのため、
> `--allow-untrusted` は不要です。

### OpenWrt 24.10 — opkg

```sh
# 1. フィードの鍵を信頼する
wget -O /tmp/key-build.pub https://package.tatalvpai.vip/key-build.pub
opkg-key add /tmp/key-build.pub

# 2. 自分のアーキテクチャ用フィードを追加する
echo "src/gz package https://package.tatalvpai.vip/openwrt-24.10/$(. /etc/openwrt_release ; echo $DISTRIB_ARCH)" \
  >> /etc/opkg/customfeeds.conf

# 3. 更新する
opkg update
opkg install luci-app-mosdns luci-theme-argon
```

### OpenWrt 25.12 — apk

```sh
# 1. フィードの鍵を信頼する
wget -O /etc/apk/keys/key-build.pem https://package.tatalvpai.vip/key-build.pem

# 2. 自分のアーキテクチャ用フィードを追加する
echo "https://package.tatalvpai.vip/openwrt-25.12/$(cat /etc/apk/arch)/packages.adb" \
  >> /etc/apk/repositories.d/customfeeds.list

# 3. 更新する
apk update
apk add luci-app-mosdns luci-theme-argon
```

両フィードとも `.github/keys/` にあるこのフィード専用の鍵で署名されています。`luci-app-mosdns` が依存する
`v2ray-geoip` / `v2ray-geosite` はこのフィード自体が公開しているため、他のフィードは不要です。LuCI
パッケージのインストール後は、新しいメニュー項目を読み込むために**再起動**をおすすめします。

## 🔨 自分のファームウェアに組み込む

```sh
# このリポジトリをパッケージフィードとして追加する
git clone https://github.com/MinimaxFlora/openwrt_package package/openwrt_package
```

あとは `make menuconfig` で必要なパッケージを選ぶだけです。`mosdns` と `openlist2` は SDK の **Go
ツールチェーン**で、`quickfile` は **Rust ツールチェーン**でビルドされます。`luci-app-mosdns` の
`v2ray-geoip` / `v2ray-geosite` 依存関係は、このリポジトリの `v2ray-geodata` パッケージが提供します。

## 🏭 フィードの生成方法

```
Actions → Build Packages → Run workflow
```

毎回 2 つのジョブが実行されます：

**`build`**——6 つの組み合わせ：`x86_64`、`aarch64_generic`、`aarch64_cortex-a53` × `openwrt-24.10`、
`openwrt-25.12`。各ジョブはこのフィードだけをクローンし、`ARCH=<arch>-<release>` を指定して
`sbwml/openwrt-gh-action-sdk` を実行します。その後、ジョブは `mosdns`、`openlist2`、`quickfile`、
`luci-app-mosdns`、`luci-app-openlist2`、`luci-theme-argon` が実際にパッケージを生成したことを
**アサート**します——コアパッケージが静かにスキップされた場合、不完全なフィードを公開するのではなく
実行自体が失敗します。

**`publish`**——すべてのインデックスを再構築して署名し、新しい単一コミットを `opkg` ブランチへ強制プッシュします：

- 24.10：`ipkg-make-index.sh` → `Packages` → `gzip` → `usign -S` → `Packages.sig`
- 25.12：すべての `.apk` に対して `apk adbsign`（CI の鍵は一時的なため、パッケージはフィードの鍵で
  再署名されます）→ `apk mkndx --sign-key` で `packages.adb` を生成し、ツール用の `index.json` も生成

### 🌳 公開ツリー（`opkg` ブランチ = サイトのルート）

```
opkg
├── openwrt-24.10/
│   ├── aarch64_cortex-a53/    # *.ipk + Packages / Packages.gz / Packages.sig
│   ├── aarch64_generic/
│   └── x86_64/
├── openwrt-25.12/
│   └── <arch>/                # *.apk + packages.adb / index.json
├── key-build.pub              # usign 公開鍵（24.10）
├── key-build.pem              # EC P-256 公開鍵（25.12）
├── CNAME · .nojekyll
└── index.html                 # Caddy スタイルのディレクトリ一覧
```

## 🔐 リポジトリの Secrets と Pages

| Secret | 用途 |
| :--- | :--- |
| `OPKG_PRIVATE_KEY` | usign 秘密鍵（`key-build.sec`）——24.10 のインデックスに署名 |
| `APK_PRIVATE_KEY` | EC P-256 秘密鍵（PEM）——25.12 のパッケージとインデックスに署名 |

これらはこのフィード専用の秘密鍵で、対応する公開鍵は `.github/keys/` にあります。
Pages：ソースブランチは `opkg`、ディレクトリは `/`、カスタムドメインは `package.tatalvpai.vip` です。
DNS は `minimaxflora.github.io` への CNAME で、**Cloudflare プロキシは無効（グレークラウド）**でなければ
なりません。そうでないと GitHub が証明書を発行できません。GitHub Pages にはディレクトリブラウジングが
ないため、`publish` は `.github/pages/make_index.py` を使ってルートと各 `release/arch` ディレクトリの
`index.html` を再生成します。

> [!WARNING]
> `package.tatalvpai.vip` の DNS CNAME は **Cloudflare プロキシ無効（グレークラウド）**のままにしてください。
> そうでないと GitHub Pages が証明書を発行できません。

## 🙏 クレジット

ここにあるすべてのパッケージは上流プロジェクトの成果です——OpenWrt、ImmortalWrt、kenzok8、sbwml、MosDNS、
OpenList、QuickFile の作者、テーマのデザイナー、そして多くの貢献者の皆さんです。このリポジトリが提供するのは
パッケージングと配信パイプラインです。各パッケージは上流のライセンスを保持し、フィードのメタデータ自体は
MIT です（[LICENSE](LICENSE) を参照）。
