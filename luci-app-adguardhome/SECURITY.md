# Security Policy

## Supported versions

Only the latest release of `luci-app-adguardhome` receives security fixes.

| Version | Supported |
| --- | --- |
| latest release | ✅ |
| older releases | ❌ |

## Reporting a vulnerability

Please **do not** open a public issue for security problems.

Report them privately through GitHub's
[private vulnerability reporting](https://github.com/MinimaxFlora/luci-app-adguardhome/security/advisories/new)
or by contacting the maintainer via <https://github.com/MinimaxFlora>.

Please include:

- the affected version (`apk info -v luci-app-adguardhome` or `opkg list-installed`);
- firmware and LuCI version (`cat /etc/openwrt_release`);
- a description of the issue and, if possible, reproduction steps;
- any proof-of-concept or log output.

You can expect an initial response within a few days. Once the issue is
confirmed, a fix will be prepared and released, and the reporter will be
credited unless they prefer to stay anonymous.

## Scope

The LuCI application, its helper scripts under `root/usr/share/AdGuardHome`
and the rpcd ACL shipped with the package are in scope. Vulnerabilities in
AdGuard Home itself should be reported to the
[AdGuard Home project](https://github.com/AdguardTeam/AdGuardHome/security).
