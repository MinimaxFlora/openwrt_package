<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/adguard_home_darkmode.svg">
  <img alt="AdGuard Home" src="assets/adguard_home_lightmode.svg" width="300">
</picture>

# luci-app-adguardhome

**Διεπαφή ιστού LuCI για το AdGuard Home**

</div>

<sub>[English](../README.md) · [简体中文](README_zh.md) · [繁體中文](README_zh-TW.md) · [日本語](README_ja.md) · [한국어](README_ko.md) · [العربية](README_ar.md) · [Български](README_bg.md) · [বাংলা](README_bn.md) · [Deutsch](README_de.md) · [Ελληνικά](README_el.md) · [Español](README_es.md) · [فارسی](README_fa.md) · [Français](README_fr.md) · [हिन्दी](README_hi.md) · [Bahasa Indonesia](README_id.md) · [Italiano](README_it.md) · [മലയാളം](README_ml.md) · [Nederlands](README_nl.md) · [Polski](README_pl.md) · [Português (BR)](README_pt-BR.md) · [Română](README_ro.md) · [Русский](README_ru.md) · [ไทย](README_th.md) · [Türkçe](README_tr.md) · [Українська](README_uk.md) · [اردو](README_ur-Latn.md) · [Tiếng Việt](README_vi.md)</sub>

---

Πλήρης διεπαφή ιστού LuCI για το AdGuard Home, ξαναγραμμένη με το σύγχρονο πλαίσιο JavaScript στην πλευρά του πελάτη. Υποστηρίζει OpenWrt 23.05+ / ImmortalWrt 24.10+ σε όλες τις αρχιτεκτονικές.

## Χαρακτηριστικά

- Επισκόπηση κατάστασης και ενημέρωση πυρήνα με ένα κλικ και εναλλαγή mirror
- Επεξεργαστής YAML με έλεγχο ρυθμίσεων
- Ανακατεύθυνση DNS και λειτουργίες λίστας GFW
- 16 γλώσσες σε ξεχωριστά πακέτα i18n

## Εγκατάσταση

```bash
opkg install luci-app-adguardhome_*.ipk luci-i18n-adguardhome-zh-cn_*.ipk

apk add --allow-untrusted ./luci-app-adguardhome-*.apk ./luci-i18n-adguardhome-zh-cn-*.apk
```

## Τεκμηρίωση

Η πλήρης τεκμηρίωση βρίσκεται στο αγγλικό README. [English README](../README.md)

## Άδεια

[Apache License 2.0](../LICENSE)
