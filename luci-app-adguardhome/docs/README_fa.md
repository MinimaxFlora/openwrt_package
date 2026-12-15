<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/adguard_home_darkmode.svg">
  <img alt="AdGuard Home" src="assets/adguard_home_lightmode.svg" width="300">
</picture>

# luci-app-adguardhome

**رابط وب LuCI برای AdGuard Home**

</div>

<sub>[English](../README.md) · [简体中文](README_zh.md) · [繁體中文](README_zh-TW.md) · [日本語](README_ja.md) · [한국어](README_ko.md) · [العربية](README_ar.md) · [Български](README_bg.md) · [বাংলা](README_bn.md) · [Deutsch](README_de.md) · [Ελληνικά](README_el.md) · [Español](README_es.md) · [فارسی](README_fa.md) · [Français](README_fr.md) · [हिन्दी](README_hi.md) · [Bahasa Indonesia](README_id.md) · [Italiano](README_it.md) · [മലയാളം](README_ml.md) · [Nederlands](README_nl.md) · [Polski](README_pl.md) · [Português (BR)](README_pt-BR.md) · [Română](README_ro.md) · [Русский](README_ru.md) · [ไทย](README_th.md) · [Türkçe](README_tr.md) · [Українська](README_uk.md) · [اردو](README_ur-Latn.md) · [Tiếng Việt](README_vi.md)</sub>

---

رابط وب کامل LuCI برای AdGuard Home که با چارچوب مدرن JavaScript سمت کلاینت بازنویسی شده است. از OpenWrt 23.05+ و ImmortalWrt 24.10+ روی همه معماری‌ها پشتیبانی می‌کند.

## ویژگی‌ها

- نمای کلی وضعیت و به‌روزرسانی هسته با یک کلیک و بازگشت خودکار به آینه
- ویرایشگر YAML با اعتبارسنجی پیکربندی
- تغییر مسیر DNS و حالت‌های فهرست GFW
- ۱۶ زبان در بسته‌های i18n جداگانه

## نصب

```bash
opkg install luci-app-adguardhome_*.ipk luci-i18n-adguardhome-zh-cn_*.ipk

apk add --allow-untrusted ./luci-app-adguardhome-*.apk ./luci-i18n-adguardhome-zh-cn-*.apk
```

## مستندات

مستندات کامل در README انگلیسی موجود است. [English README](../README.md)

## مجوز

[Apache License 2.0](../LICENSE)
