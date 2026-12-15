<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/adguard_home_darkmode.svg">
  <img alt="AdGuard Home" src="assets/adguard_home_lightmode.svg" width="300">
</picture>

# luci-app-adguardhome

**AdGuard Home के लिए LuCI वेब इंटरफ़ेस**

</div>

<sub>[English](../README.md) · [简体中文](README_zh.md) · [繁體中文](README_zh-TW.md) · [日本語](README_ja.md) · [한국어](README_ko.md) · [العربية](README_ar.md) · [Български](README_bg.md) · [বাংলা](README_bn.md) · [Deutsch](README_de.md) · [Ελληνικά](README_el.md) · [Español](README_es.md) · [فارسی](README_fa.md) · [Français](README_fr.md) · [हिन्दी](README_hi.md) · [Bahasa Indonesia](README_id.md) · [Italiano](README_it.md) · [മലയാളം](README_ml.md) · [Nederlands](README_nl.md) · [Polski](README_pl.md) · [Português (BR)](README_pt-BR.md) · [Română](README_ro.md) · [Русский](README_ru.md) · [ไทย](README_th.md) · [Türkçe](README_tr.md) · [Українська](README_uk.md) · [اردو](README_ur-Latn.md) · [Tiếng Việt](README_vi.md)</sub>

---

AdGuard Home के लिए पूर्ण LuCI वेब इंटरफ़ेस, जिसे आधुनिक क्लाइंट-साइड JavaScript फ़्रेमवर्क में फिर से लिखा गया है। OpenWrt 23.05+ / ImmortalWrt 24.10+ और सभी आर्किटेक्चर पर काम करता है।

## विशेषताएँ

- स्थिति अवलोकन और मिरर फ़ॉलबैक के साथ एक-क्लिक कोर अपडेट
- कॉन्फ़िगरेशन सत्यापन के साथ YAML एडिटर
- DNS रीडायरेक्शन और GFW सूची मोड
- अलग i18n पैकेजों में 16 भाषाएँ

## इंस्टॉलेशन

```bash
opkg install luci-app-adguardhome_*.ipk luci-i18n-adguardhome-zh-cn_*.ipk

apk add --allow-untrusted ./luci-app-adguardhome-*.apk ./luci-i18n-adguardhome-zh-cn-*.apk
```

## दस्तावेज़

पूरा दस्तावेज़ अंग्रेज़ी README में है। [English README](../README.md)

## लाइसेंस

[Apache License 2.0](../LICENSE)
