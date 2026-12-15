<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/adguard_home_darkmode.svg">
  <img alt="AdGuard Home" src="assets/adguard_home_lightmode.svg" width="300">
</picture>

# luci-app-adguardhome

**AdGuard Home-നുള്ള LuCI വെബ് ഇന്റർഫേസ്**

</div>

<sub>[English](../README.md) · [简体中文](README_zh.md) · [繁體中文](README_zh-TW.md) · [日本語](README_ja.md) · [한국어](README_ko.md) · [العربية](README_ar.md) · [Български](README_bg.md) · [বাংলা](README_bn.md) · [Deutsch](README_de.md) · [Ελληνικά](README_el.md) · [Español](README_es.md) · [فارسی](README_fa.md) · [Français](README_fr.md) · [हिन्दी](README_hi.md) · [Bahasa Indonesia](README_id.md) · [Italiano](README_it.md) · [മലയാളം](README_ml.md) · [Nederlands](README_nl.md) · [Polski](README_pl.md) · [Português (BR)](README_pt-BR.md) · [Română](README_ro.md) · [Русский](README_ru.md) · [ไทย](README_th.md) · [Türkçe](README_tr.md) · [Українська](README_uk.md) · [اردو](README_ur-Latn.md) · [Tiếng Việt](README_vi.md)</sub>

---

AdGuard Home-നുള്ള പൂർണ്ണ LuCI വെബ് ഇന്റർഫേസ്, ആധുനിക ക്ലയന്റ്-സൈഡ് JavaScript ഫ്രെയിംവർക്കിൽ വീണ്ടും എഴുതിയത്. OpenWrt 23.05+ / ImmortalWrt 24.10+ എല്ലാ ആർക്കിടെക്ചറുകളിലും പ്രവർത്തിക്കുന്നു.

## സവിശേഷതകൾ

- സ്റ്റാറ്റസ് അവലോകനവും മിറർ ഫാൾബാക്കോടെ ഒറ്റ ക്ലിക്ക് കോർ അപ്ഡേറ്റും
- കോൺഫിഗറേഷൻ പരിശോധനയുള്ള YAML എഡിറ്റർ
- DNS റീഡയറക്ഷനും GFW ലിസ്റ്റ് മോഡുകളും
- വെവ്വേറെ i18n പാക്കേജുകളിൽ 16 ഭാഷകൾ

## ഇൻസ്റ്റലേഷൻ

```bash
opkg install luci-app-adguardhome_*.ipk luci-i18n-adguardhome-zh-cn_*.ipk

apk add --allow-untrusted ./luci-app-adguardhome-*.apk ./luci-i18n-adguardhome-zh-cn-*.apk
```

## ഡോക്യുമെന്റേഷൻ

പൂർണ്ണ ഡോക്യുമെന്റേഷൻ ഇംഗ്ലീഷ് README-യിൽ ഉണ്ട്. [English README](../README.md)

## ലൈസൻസ്

[Apache License 2.0](../LICENSE)
