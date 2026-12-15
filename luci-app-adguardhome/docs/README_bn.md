<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/adguard_home_darkmode.svg">
  <img alt="AdGuard Home" src="assets/adguard_home_lightmode.svg" width="300">
</picture>

# luci-app-adguardhome

**AdGuard Home-এর জন্য LuCI ওয়েব ইন্টারফেস**

</div>

<sub>[English](../README.md) · [简体中文](README_zh.md) · [繁體中文](README_zh-TW.md) · [日本語](README_ja.md) · [한국어](README_ko.md) · [العربية](README_ar.md) · [Български](README_bg.md) · [বাংলা](README_bn.md) · [Deutsch](README_de.md) · [Ελληνικά](README_el.md) · [Español](README_es.md) · [فارسی](README_fa.md) · [Français](README_fr.md) · [हिन्दी](README_hi.md) · [Bahasa Indonesia](README_id.md) · [Italiano](README_it.md) · [മലയാളം](README_ml.md) · [Nederlands](README_nl.md) · [Polski](README_pl.md) · [Português (BR)](README_pt-BR.md) · [Română](README_ro.md) · [Русский](README_ru.md) · [ไทย](README_th.md) · [Türkçe](README_tr.md) · [Українська](README_uk.md) · [اردو](README_ur-Latn.md) · [Tiếng Việt](README_vi.md)</sub>

---

AdGuard Home-এর জন্য সম্পূর্ণ LuCI ওয়েব ইন্টারফেস, আধুনিক ক্লায়েন্ট-সাইড JavaScript ফ্রেমওয়ার্কে পুনর্লিখিত। OpenWrt 23.05+ / ImmortalWrt 24.10+ এবং সব আর্কিটেকচার সমর্থন করে।

## বৈশিষ্ট্য

- স্ট্যাটাস ওভারভিউ এবং মিরর ফলব্যাকসহ এক ক্লিকে কোর আপডেট
- কনফিগারেশন যাচাইসহ YAML এডিটর
- DNS রিডাইরেকশন এবং GFW তালিকা মোড
- আলাদা i18n প্যাকেজে ১৬টি ভাষা

## ইনস্টলেশন

```bash
opkg install luci-app-adguardhome_*.ipk luci-i18n-adguardhome-zh-cn_*.ipk

apk add --allow-untrusted ./luci-app-adguardhome-*.apk ./luci-i18n-adguardhome-zh-cn-*.apk
```

## ডকুমেন্টেশন

সম্পূর্ণ ডকুমেন্টেশন ইংরেজি README-তে আছে। [English README](../README.md)

## লাইসেন্স

[Apache License 2.0](../LICENSE)
