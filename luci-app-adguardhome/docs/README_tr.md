<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/adguard_home_darkmode.svg">
  <img alt="AdGuard Home" src="assets/adguard_home_lightmode.svg" width="300">
</picture>

# luci-app-adguardhome

**AdGuard Home için LuCI web arayüzü**

</div>

<sub>[English](../README.md) · [简体中文](README_zh.md) · [繁體中文](README_zh-TW.md) · [日本語](README_ja.md) · [한국어](README_ko.md) · [العربية](README_ar.md) · [Български](README_bg.md) · [বাংলা](README_bn.md) · [Deutsch](README_de.md) · [Ελληνικά](README_el.md) · [Español](README_es.md) · [فارسی](README_fa.md) · [Français](README_fr.md) · [हिन्दी](README_hi.md) · [Bahasa Indonesia](README_id.md) · [Italiano](README_it.md) · [മലയാളം](README_ml.md) · [Nederlands](README_nl.md) · [Polski](README_pl.md) · [Português (BR)](README_pt-BR.md) · [Română](README_ro.md) · [Русский](README_ru.md) · [ไทย](README_th.md) · [Türkçe](README_tr.md) · [Українська](README_uk.md) · [اردو](README_ur-Latn.md) · [Tiếng Việt](README_vi.md)</sub>

---

AdGuard Home için modern istemci tarafı JavaScript çatısıyla yeniden yazılmış eksiksiz LuCI web arayüzü. Tüm mimarilerde OpenWrt 23.05+ / ImmortalWrt 24.10+ destekler.

## Özellikler

- Durum özeti ve ayna otomatik geri dönüşüyle tek tıkla çekirdek güncelleme
- Yapılandırma doğrulamalı YAML düzenleyici
- DNS yönlendirme ve GFW liste modları
- Ayrı i18n paketlerinde 16 dil

## Kurulum

```bash
opkg install luci-app-adguardhome_*.ipk luci-i18n-adguardhome-zh-cn_*.ipk

apk add --allow-untrusted ./luci-app-adguardhome-*.apk ./luci-i18n-adguardhome-zh-cn-*.apk
```

## Belgeler

Tam belgeler İngilizce README'de bulunur. [English README](../README.md)

## Lisans

[Apache License 2.0](../LICENSE)
