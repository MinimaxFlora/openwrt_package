# Contributing to luci-app-adguardhome

Thanks for taking the time to contribute! This document explains how to report
issues, propose changes and get your pull request merged quickly.

## Code of conduct

By participating in this project you agree to follow our
[Code of Conduct](CODE_OF_CONDUCT.md).

## Reporting issues

- Search the [existing issues](https://github.com/MinimaxFlora/luci-app-adguardhome/issues)
  first — your problem may already be reported.
- Use the issue templates (bug report or feature request) and fill in every field.
- Attach the **LuCI version**, **firmware version** (`cat /etc/openwrt_release`),
  **package version** (`apk info -v luci-app-adguardhome` or `opkg list-installed`)
  and any relevant log lines.
- For UI problems, a screenshot and the browser console output help a lot.

## Development setup

The repository is the package directory itself:

```text
.
├── Makefile
├── docs/
├── htdocs/luci-static/resources/view/AdGuardHome/
├── po/
└── root/
```

To build it you need an OpenWrt/ImmortalWrt SDK or a full buildroot:

```bash
./scripts/feeds update -a
./scripts/feeds install -a
make menuconfig        # LuCI -> Applications -> luci-app-adguardhome
make package/luci-app-adguardhome/compile V=s
```

## Before opening a pull request

Run the checks below and make sure they pass:

```bash
# Shell syntax
for f in root/etc/init.d/AdGuardHome root/etc/uci-defaults/* root/usr/share/AdGuardHome/*.sh; do
    sh -n "$f"
done

# JavaScript syntax
node --check htdocs/luci-static/resources/view/AdGuardHome/*.js

# JSON validity
python3 -m json.tool root/usr/share/luci/menu.d/luci-app-adguardhome.json >/dev/null
python3 -m json.tool root/usr/share/rpcd/acl.d/luci-app-adguardhome.json >/dev/null
```

Please also:

- keep the LuCI JS coding style (tabs, `_('...')` for every user-visible string);
- add or update the matching entries in `po/templates/adguardhome.pot` and
  `po/<lang>/adguardhome.po` when you touch user-visible text;
- keep commits focused and write a clear commit message.

## Pull requests

- Describe **what** changed and **why**, and reference the related issue.
- Mention how you tested it (firmware version, steps, screenshots).
- Keep the change set small; unrelated refactors should go into their own PR.

## Translations

Translation files live in `po/<language>/adguardhome.po`. New languages are
welcome — copy `po/templates/adguardhome.pot`, translate the `msgstr` entries and
add the language directory. The build system creates a separate
`luci-i18n-adguardhome-<lang>` package for every directory.

## License

By contributing you agree that your contributions are licensed under the
[Apache License 2.0](LICENSE).
