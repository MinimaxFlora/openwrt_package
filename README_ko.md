<div align="center">

# OpenWrt Package

**일상적인 LuCI 플러그인과 테마. SDK 타깃 6개. 서명된 피드 하나——모두 소스에서 다시 빌드되며, 수작업으로 업로드한 바이너리는 없습니다.**

[![Build Packages](https://github.com/MinimaxFlora/openwrt_package/actions/workflows/build-packages.yml/badge.svg?branch=master)](https://github.com/MinimaxFlora/openwrt_package/actions/workflows/build-packages.yml)
![OpenWrt](https://img.shields.io/badge/OpenWrt-24.10%20%7C%2025.12-00A0E9?style=flat-square)
![Arch](https://img.shields.io/badge/arch-x86__64%20%7C%20aarch64-4B8BBE?style=flat-square)
![Feed](https://img.shields.io/badge/feed-usign%20%2B%20apk%20signed-success?style=flat-square)

[소프트웨어 소스](https://package.tatalvpai.vip/)

[简体中文](README.md) · [繁體中文](README_zh_TW.md) · [English](README_en.md) · [日本語](README_ja.md) · 한국어

</div>

---

## 📦 이 피드가 존재하는 이유

`openwrt_package`는 OpenWrt와 ImmortalWrt를 위한 패키지 피드로, 라우터에 실제로 설치하는 플러그인들을
모았습니다: DNS 및 파일 서비스(`mosdns`, `openlist2`, `quickfile`), 그 LuCI 프런트엔드, 디스크 및 네트워크
유틸리티, 그리고 현대적인 LuCI 테마 모음입니다. 완전히 자급자족합니다: 카탈로그에 있는 모든 패키지의
의존성——`luci-app-mosdns`가 필요로 하는 `v2ray-geoip` / `v2ray-geosite` 데이터 패키지를 포함해——은
이 피드 자체가 빌드하고 게시합니다.

이 피드에는 수작업으로 빌드한 바이너리가 전혀 없습니다. 아래의 모든 `.ipk`와 `.apk`는 이 저장소의 공개
워크플로가 생성하며, 대상 libc, 커널, 패키지 관리자 세대에 정확히 맞는 공식 OpenWrt SDK 컨테이너 안에서
컴파일된 뒤 runner에서 서명되어 HTTPS로 게시됩니다.

- **모든 타깃에서 전체 카탈로그**——아래 구성 요소에 각 패널용으로 생성되는 LuCI 번역 패키지를 더해——
  **아키텍처 3종 × OpenWrt 릴리스 2종**을 지원합니다.
- **구조적으로 재현 가능**——워크플로가 유일한 빌드 시스템입니다. 읽고, fork하고, 다시 실행할 수 있습니다.
- **서명된 인덱스**——24.10은 `usign`, 25.12는 `apk` adb 서명을 사용하며, 이 피드 전용 키를 씁니다.
  라우터에서 `--allow-untrusted`가 필요 없습니다.

## 🗂️ 패키지 카탈로그

### 🛠️ 서비스

| 패키지 | 설명 |
| :--- | :--- |
| `mosdns` | MosDNS v5——플러그인 기반 DNS 포워더 |
| `openlist2` | OpenList——여러 스토리지를 지원하는 파일 목록 프로그램 |
| `quickfile` | QuickFile——가벼운 웹 파일 관리자(Rust + Vue 3) |
| `airconnect` | AirConnect——AirPlay로 UPnP/Sonos/Chromecast 플레이어에 스트리밍 |
| `bandix-plus` | Bandix Plus——네트워크 트래픽 모니터링 데몬 |
| `mentohust` | MentoHUST——Ruijie 캠퍼스 네트워크 인증 클라이언트 |
| `autocore-arm` · `autocore-x86` | AutoCore CPU 정보 / 벤치마크 도우미 |
| `rtp2httpd` | 멀티캐스트 RTP/RTSP를 유니캐스트 HTTP 스트림으로 변환(중국 IPTV) |
| `vlmcsd` | KMS 에뮬레이터 |
| `geo2txt` | v2ray geo 데이터 파일을 일반 텍스트 목록으로 변환 |
| `v2ray-geoip` · `v2ray-geosite` | GeoIP / Geosite 데이터 파일(`luci-app-mosdns`의 의존성) |

### 🧩 LuCI 애플리케이션

| 패키지 | 패널 |
| :--- | :--- |
| `luci-app-adguardhome` | AdGuard Home |
| `luci-app-mosdns` | MosDNS |
| `luci-app-openlist2` | OpenList |
| `luci-app-ota` | OTA 펌웨어 업데이트 |
| `luci-app-quickfile` | QuickFile 파일 관리자 |
| `luci-app-diskman` | 디스크 관리자 |
| `luci-app-eqos` | Easy QoS(IP별 속도 제한) |
| `luci-app-netspeedtest` | 네트워크 속도 테스트(iperf3 + Ookla speedtest-cli) |
| `speedtest-cli` | Ookla Speedtest CLI |
| `kmod-tcp-bbr3` | BBRv3 TCP 혼잡 제어(커널 버전 고정) |
| `luci-app-bandix-plus` | Bandix Plus 트래픽 모니터링 |
| `luci-app-airconnect` | AirConnect |
| `luci-app-mentohust` | MentoHUST |
| `luci-app-socat` | Socat 포트 포워딩 |
| `luci-app-ap-modem` | AP / 모뎀 간편 접근 |
| `luci-app-rtp2httpd` | rtp2httpd |
| `luci-app-webdav` | WebDAV |
| `luci-app-vlmcsd` | vlmcsd(KMS) |
| `luci-app-ramfree` | RAM 해제 |
| `luci-app-aurora-config` | Aurora 테마 설정 UI |
| `luci-app-argon-config` | Argon 테마 설정 UI(호환) |
| `luci-app-vantage`(`-aps`, `-tailscale`, `-traffic` 포함) | Vantage 대시보드와 애드온 |
| `luci-mod-fluentdashboard` | Fluent 대시보드 모듈 |

각 패널은 `luci-i18n-*` 번역 패키지(`zh-cn`, `zh-tw`, `ru`, `fa` 등)도 게시하며, `luci.mk`가 각 앱의
`.po` 파일에서 직접 빌드합니다.

### 🎨 LuCI 테마

`luci-theme-argon` · `luci-theme-aurora` · `luci-theme-carbon` · `luci-theme-design` ·
`luci-theme-fluent` · `luci-theme-fluent-lite` · `luci-theme-shadcn` · `luci-theme-vantage`

## 📥 설치

> [!IMPORTANT]
> 피드 URL은 **펌웨어 릴리스와 아키텍처**에 맞게 선택하세요: **24.10은 opkg 피드, 25.12는 apk 피드를
> 사용하며, 섞어 쓰지 마세요**. 피드를 추가하기 전에 먼저 아래 1단계로 이 피드의 **서명 공개 키**를
> 가져오세요. 인덱스와 패키지가 서명되어 있어 `--allow-untrusted`는 필요 없습니다.

### OpenWrt 24.10 — opkg

```sh
# 1. 피드 키를 신뢰하기
wget -O /tmp/key-build.pub https://package.tatalvpai.vip/key-build.pub
opkg-key add /tmp/key-build.pub

# 2. 자기 아키텍처용 피드 추가하기
echo "src/gz package https://package.tatalvpai.vip/openwrt-24.10/$(. /etc/openwrt_release ; echo $DISTRIB_ARCH)" \
  >> /etc/opkg/customfeeds.conf

# 3. 새로고침
opkg update
opkg install luci-app-mosdns luci-theme-argon
```

### OpenWrt 25.12 — apk

```sh
# 1. 피드 키를 신뢰하기
wget -O /etc/apk/keys/key-build.pem https://package.tatalvpai.vip/key-build.pem

# 2. 자기 아키텍처용 피드 추가하기
echo "https://package.tatalvpai.vip/openwrt-25.12/$(cat /etc/apk/arch)/packages.adb" \
  >> /etc/apk/repositories.d/customfeeds.list

# 3. 새로고침
apk update
apk add luci-app-mosdns luci-theme-argon
```

두 피드 모두 `.github/keys/`에 있는 이 피드 전용 키로 서명됩니다. `luci-app-mosdns`가 의존하는
`v2ray-geoip` / `v2ray-geosite`는 이 피드 자체가 게시하므로 다른 피드는 필요 없습니다. LuCI 패키지를
설치한 뒤에는 새 메뉴 항목이 로드되도록 **재부팅**을 권장합니다.

## 🔨 자기 펌웨어에 빌드하기

```sh
# 이 저장소를 패키지 피드로 추가하기
git clone https://github.com/MinimaxFlora/openwrt_package package/openwrt_package
```

그런 다음 `make menuconfig`에서 원하는 패키지를 선택하면 됩니다. `mosdns`와 `openlist2`는 SDK의 **Go
툴체인**으로, `quickfile`은 **Rust 툴체인**으로 빌드됩니다. `luci-app-mosdns`의 `v2ray-geoip` /
`v2ray-geosite` 의존성은 이 저장소의 `v2ray-geodata` 패키지가 제공합니다.

## 🏭 피드가 생성되는 방식

```
Actions → Build Packages → Run workflow
```

매 실행마다 두 개의 job이 돕니다:

**`build`**——6가지 조합: `x86_64`, `aarch64_generic`, `aarch64_cortex-a53` × `openwrt-24.10`,
`openwrt-25.12`. 각 job은 이 피드만 클론하고 `ARCH=<arch>-<release>`를 지정해
`sbwml/openwrt-gh-action-sdk`를 실행합니다. 그런 다음 job은 `mosdns`, `openlist2`, `quickfile`,
`luci-app-mosdns`, `luci-app-openlist2`, `luci-theme-argon`이 실제로 패키지를 생성했는지 **단언**합니다——
핵심 패키지가 조용히 건너뛰어지면 불완전한 피드를 내보내는 대신 실행 자체가 실패합니다.

**`publish`**——모든 인덱스를 다시 만들고 서명한 뒤, 새 단일 커밋을 `opkg` 브랜치에 강제 푸시합니다:

- 24.10: `ipkg-make-index.sh` → `Packages` → `gzip` → `usign -S` → `Packages.sig`
- 25.12: 모든 `.apk`에 `apk adbsign` 실행(CI 키는 임시 키이므로 패키지는 피드 키로 다시 서명됩니다)
  → `apk mkndx --sign-key`로 `packages.adb`를 만들고, 도구용 `index.json`도 생성

### 🌳 게시 트리(`opkg` 브랜치 = 사이트 루트)

```
opkg
├── openwrt-24.10/
│   ├── aarch64_cortex-a53/    # *.ipk + Packages / Packages.gz / Packages.sig
│   ├── aarch64_generic/
│   └── x86_64/
├── openwrt-25.12/
│   └── <arch>/                # *.apk + packages.adb / index.json
├── key-build.pub              # usign 공개 키(24.10)
├── key-build.pem              # EC P-256 공개 키(25.12)
├── CNAME · .nojekyll
└── index.html                 # Caddy 스타일 디렉터리 목록
```

## 🔐 저장소 Secrets와 Pages

| Secret | 용도 |
| :--- | :--- |
| `OPKG_PRIVATE_KEY` | usign 개인 키(`key-build.sec`)——24.10 인덱스에 서명 |
| `APK_PRIVATE_KEY` | EC P-256 개인 키(PEM)——25.12 패키지와 인덱스에 서명 |

이들은 이 피드 전용 개인 키이며, 대응하는 공개 키는 `.github/keys/`에 있습니다.
Pages: 소스 브랜치는 `opkg`, 디렉터리는 `/`, 사용자 지정 도메인은 `package.tatalvpai.vip`입니다.
DNS는 `minimaxflora.github.io`를 가리키는 CNAME이며 **Cloudflare 프록시를 비활성화(회색 구름)**해야 합니다.
그렇지 않으면 GitHub가 인증서를 발급할 수 없습니다. GitHub Pages에는 디렉터리 탐색이 없으므로 `publish`는
`.github/pages/make_index.py`로 루트와 각 `release/arch` 디렉터리의 `index.html`을 다시 생성합니다.

> [!WARNING]
> `package.tatalvpai.vip`의 DNS CNAME는 **Cloudflare 프록시 비활성화(회색 구름)** 상태를 유지해야 합니다.
> 그렇지 않으면 GitHub Pages가 인증서를 발급할 수 없습니다.

## 🙏 크레딧

여기 있는 모든 패키지는 업스트림 프로젝트의 작업입니다——OpenWrt, ImmortalWrt, kenzok8, sbwml, MosDNS,
OpenList, QuickFile의 저자들, 테마 디자이너, 그리고 많은 다른 기여자들입니다. 이 저장소가 기여하는 것은
패키징과 배포 파이프라인입니다. 각 패키지는 업스트림 라이선스를 유지하고, 피드 메타데이터 자체는 MIT입니다
([LICENSE](LICENSE) 참조).
