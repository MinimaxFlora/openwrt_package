<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/adguard_home_darkmode.svg">
  <img alt="AdGuard Home" src="assets/adguard_home_lightmode.svg" width="300">
</picture>

# luci-app-adguardhome

**AdGuard Home용 LuCI 웹 인터페이스**

</div>

<sub>[English](../README.md) · [简体中文](README_zh.md) · [繁體中文](README_zh-TW.md) · [日本語](README_ja.md) · [한국어](README_ko.md) · [العربية](README_ar.md) · [Български](README_bg.md) · [বাংলা](README_bn.md) · [Deutsch](README_de.md) · [Ελληνικά](README_el.md) · [Español](README_es.md) · [فارسی](README_fa.md) · [Français](README_fr.md) · [हिन्दी](README_hi.md) · [Bahasa Indonesia](README_id.md) · [Italiano](README_it.md) · [മലയാളം](README_ml.md) · [Nederlands](README_nl.md) · [Polski](README_pl.md) · [Português (BR)](README_pt-BR.md) · [Română](README_ro.md) · [Русский](README_ru.md) · [ไทย](README_th.md) · [Türkçe](README_tr.md) · [Українська](README_uk.md) · [اردو](README_ur-Latn.md) · [Tiếng Việt](README_vi.md)</sub>

---

AdGuard Home를 위한 완전한 LuCI 웹 인터페이스로, 최신 클라이언트 사이드 JavaScript 프레임워크로 다시 작성되었습니다. OpenWrt 23.05+ / ImmortalWrt 24.10+ 및 모든 아키텍처를 지원합니다.

## 기능

- 상태 개요 및 미러 자동 대체 기능이 있는 코어 업데이트
- 구성 검사 기능이 있는 YAML 편집기
- DNS 리디렉션 및 GFW 목록 모드
- 별도 i18n 패키지로 제공되는 16개 언어

## 설치

```bash
opkg install luci-app-adguardhome_*.ipk luci-i18n-adguardhome-zh-cn_*.ipk

apk add --allow-untrusted ./luci-app-adguardhome-*.apk ./luci-i18n-adguardhome-zh-cn-*.apk
```

## 문서

전체 문서는 영문 README에서 확인할 수 있습니다. [English README](../README.md)

## 라이선스

[Apache License 2.0](../LICENSE)
