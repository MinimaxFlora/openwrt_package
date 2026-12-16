#!/usr/bin/env python3
"""Generate Caddy-style directory listing pages for the static feed site.

GitHub Pages has no directory browse, so every directory gets an index.html that
reproduces the markup/CSS of Caddy's file server browser
(caddyserver/caddy: modules/caddyhttp/fileserver/browse.html), minus the parts
that need a server (sort/limit/offset query handling).

Usage: python3 make_index.py <site-root>
"""
import html
import os
import sys
import urllib.parse
from datetime import datetime, timezone

HERE = os.path.dirname(os.path.abspath(__file__))
with open(os.path.join(HERE, "browse.css"), encoding="utf-8") as f:
    CSS = f.read()
with open(os.path.join(HERE, "browse.js"), encoding="utf-8") as f:
    JS = f.read()

FOLDER = (
    '<svg xmlns="http://www.w3.org/2000/svg" class="icon icon-tabler icon-tabler-folder-filled" '
    'width="24" height="24" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" fill="none" '
    'stroke-linecap="round" stroke-linejoin="round"><path stroke="none" d="M0 0h24v24H0z" fill="none"/>'
    '<path d="M9 3a1 1 0 0 1 .608 .206l.1 .087l2.706 2.707h6.586a3 3 0 0 1 2.995 2.824l.005 .176v8a3 3 0 0 1 '
    '-2.824 2.995l-.176 .005h-14a3 3 0 0 1 -2.995 -2.824l-.005 -.176v-11a3 3 0 0 1 2.824 -2.995l.176 -.005h4z" '
    'stroke-width="0" fill="currentColor"/></svg>'
)
FILE = (
    '<svg xmlns="http://www.w3.org/2000/svg" class="icon icon-tabler icon-tabler-file" width="24" '
    'height="24" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" fill="none" '
    'stroke-linecap="round" stroke-linejoin="round"><path stroke="none" d="M0 0h24v24H0z" fill="none"/>'
    '<path d="M14 3v4a1 1 0 0 0 1 1h4"/><path d="M17 21h-10a2 2 0 0 1 -2 -2v-14a2 2 0 0 1 2 -2h7l5 5v11a2 2 0 0 1 -2 2z"/></svg>'
)
ARCHIVE = (
    '<svg xmlns="http://www.w3.org/2000/svg" class="icon icon-tabler icon-tabler-file-zip" width="24" '
    'height="24" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" fill="none" '
    'stroke-linecap="round" stroke-linejoin="round"><path stroke="none" d="M0 0h24v24H0z" fill="none"/>'
    '<path d="M6 20.735a2 2 0 0 1 -1 -1.735v-14a2 2 0 0 1 2 -2h7l5 5v11a2 2 0 0 1 -2 2h-1"/>'
    '<path d="M11 17a2 2 0 0 1 2 2v2a1 1 0 0 1 -1 1h-2a1 1 0 0 1 -1 -1v-2a2 2 0 0 1 2 -2z"/>'
    '<path d="M11 5l-1 0"/><path d="M13 7l-1 0"/><path d="M11 9l-1 0"/><path d="M13 11l-1 0"/>'
    '<path d="M11 13l-1 0"/><path d="M13 15l-1 0"/></svg>'
)
PACKAGE = (
    '<svg xmlns="http://www.w3.org/2000/svg" class="icon icon-tabler icon-tabler-package" width="24" '
    'height="24" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" fill="none" '
    'stroke-linecap="round" stroke-linejoin="round"><path stroke="none" d="M0 0h24v24H0z" fill="none"/>'
    '<path d="M12 3l8 4.5l0 9l-8 4.5l-8 -4.5l0 -9l8 -4.5"/><path d="M12 12l8 -4.5"/><path d="M12 12l0 9"/>'
    '<path d="M12 12l-8 -4.5"/><path d="M16 5.25l-8 4.5"/></svg>'
)
JSON = (
    '<svg xmlns="http://www.w3.org/2000/svg" class="icon icon-tabler icon-tabler-json" width="24" '
    'height="24" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" fill="none" '
    'stroke-linecap="round" stroke-linejoin="round"><path stroke="none" d="M0 0h24v24H0z" fill="none"/>'
    '<path d="M20 16v-8l3 8v-8"/><path d="M15 8a2 2 0 0 1 2 2v4a2 2 0 1 1 -4 0v-4a2 2 0 0 1 2 -2z"/>'
    '<path d="M1 8h3v6.5a1.5 1.5 0 0 1 -3 0v-.5"/>'
    '<path d="M7 15a1 1 0 0 0 1 1h1a1 1 0 0 0 1 -1v-2a1 1 0 0 0 -1 -1h-1a1 1 0 0 1 -1 -1v-2a1 1 0 0 1 1 -1h1a1 1 0 0 1 1 1"/></svg>'
)
KEY = (
    '<svg xmlns="http://www.w3.org/2000/svg" class="icon icon-tabler icon-tabler-key" width="24" '
    'height="24" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" fill="none" '
    'stroke-linecap="round" stroke-linejoin="round"><path stroke="none" d="M0 0h24v24H0z" fill="none"/>'
    '<path d="M16.555 3.843l3.602 3.602a2.877 2.877 0 0 1 0 4.069l-2.643 2.643a2.877 2.877 0 0 1 -4.069 0l-.301 -.301l-6.558 6.558a2 2 0 0 1 -1.239 .578l-.175 .008h-1.172a1 1 0 0 1 -.993 -.883l-.007 -.117v-1.172a2 2 0 0 1 .467 -1.284l.119 -.13l.414 -.414h2v-2h2v-2l2.144 -2.144l-.301 -.301a2.877 2.877 0 0 1 0 -4.069l2.643 -2.643a2.877 2.877 0 0 1 4.069 0z"/>'
    '<path d="M15 9h.01"/></svg>'
)
CERT = (
    '<svg xmlns="http://www.w3.org/2000/svg" class="icon icon-tabler icon-tabler-certificate" width="24" '
    'height="24" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" fill="none" '
    'stroke-linecap="round" stroke-linejoin="round"><path stroke="none" d="M0 0h24v24H0z" fill="none"/>'
    '<path d="M15 15m-3 0a3 3 0 1 0 6 0a3 3 0 1 0 -6 0"/><path d="M13 17.5v4.5l2 -1.5l2 1.5v-4.5"/>'
    '<path d="M10 19h-5a2 2 0 0 1 -2 -2v-10c0 -1.1 .9 -2 2 -2h14a2 2 0 0 1 2 2v10a2 2 0 0 1 -1 1.73"/>'
    '<path d="M6 9l12 0"/><path d="M6 12l3 0"/><path d="M6 15l2 0"/></svg>'
)

EXT_ICONS = {
    ".zip": ARCHIVE, ".gz": ARCHIVE, ".xz": ARCHIVE, ".tar": ARCHIVE, ".7z": ARCHIVE,
    ".rar": ARCHIVE, ".zst": ARCHIVE, ".ipk": PACKAGE, ".apk": PACKAGE, ".deb": PACKAGE,
    ".rpm": PACKAGE, ".json": JSON, ".pub": KEY, ".key": KEY, ".pem": CERT, ".crt": CERT,
}

EXTRA_CSS = """
/* static-hosting extras: the list/grid switch is client side here */
#listing.grid > table { display: none; }
#listing:not(.grid) > .gridview { display: none; }
/* usage instructions block - same markup/css as opkg.cooluc.com */
.readme { margin-left: 50px; margin-right: 50px; }
.well { background-color: #e8eef4; border-radius: 8px; font-size: 85%; line-height: 1.45; overflow: auto; padding: 12px; max-width: 980px; }
.code { font-family: 'Lucida Console', 'Ubuntu Mono', Courier, monospace; }
@media (prefers-color-scheme: dark) {
	.well { background-color: #090d11; }
}
"""

README_BLOCK = """			<div class="readme">
				<br>
				<h2>OpenWrt 25.12 额外软件包</h2>
				<hr />
				<br>1. 添加 apk 公钥：<br><br>
				<div class="well code">
					<font color="#dd4a68">wget</font> <font color="#e90">https://package.tatalvpai.vip/key-build.pem</font><br><br>
					<font color="#dd4a68">mv</font> <font color="#690">key-build.pem</font> /etc/apk/keys
				</div>
				<br>2. 添加 apk 软件源：<br><br>
				<div class="well code">
					<font color="#dd4a68">echo</font> <font color="#690">"</font>https://package.tatalvpai.vip/openwrt-25.12/$(cat /etc/apk/arch)/packages.adb<font color="#690">"</font> <font color="#905">&gt;&gt;</font> <font color="#e90">/etc/apk/repositories.d/customfeeds.list</font>
				</div>
				<br>3. 更新 apk 软件源：<br><br>
				<div class="well code">
					<font color="#dd4a68">apk</font> update
				</div>
				<br>4. 现在可以在 LuCI 里搜索并安装软件包，首次安装完成后需要<font color="#dd4a68">重启</font>一次。<br><br><br>

				<h2>OpenWrt 24.10 额外软件包</h2>
				<hr />
				<br>1. 添加 opkg 公钥：<br><br>
				<div class="well code">
					<font color="#dd4a68">wget</font> <font color="#e90">https://package.tatalvpai.vip/key-build.pub</font><br><br>
					<font color="#dd4a68">opkg-key</font> <font color="#690">add</font> key-build.pub
				</div>
				<br>2. 添加 opkg 软件源：<br><br>
				<div class="well code">
					<font color="#dd4a68">echo</font> <font color="#690">"</font>src/gz openwrt_extras https://package.tatalvpai.vip/openwrt-24.10/$(. /etc/openwrt_release ; echo $DISTRIB_ARCH)<font color="#690">"</font> <font color="#905">&gt;&gt;</font> <font color="#e90">/etc/opkg/customfeeds.conf</font>
				</div>
				<br>3. 更新 opkg 软件源：<br><br>
				<div class="well code">
					<font color="#dd4a68">opkg</font> update
				</div>
				<br>4. 现在可以在 LuCI 里搜索并安装软件包，首次安装完成后需要<font color="#dd4a68">重启</font>一次。<br><br><br>
			</div>"""

FOOTER = """	<footer>
		<a rel="noopener noreferrer" href="https://github.com/MinimaxFlora/openwrt_package" target="_blank">GitHub</a> |
		Served by GitHub Pages
	</footer>"""


def human_size(n):
    if n < 1024:
        return "%d B" % n
    val = float(n)
    for unit in ("KiB", "MiB", "GiB", "TiB"):
        val /= 1024.0
        if val < 1024 or unit == "TiB":
            return "%.1f %s" % (val, unit)


def icon_for(name, is_dir):
    if is_dir:
        return FOLDER
    return EXT_ICONS.get(os.path.splitext(name)[1].lower(), FILE)


def iso_time(path):
    ts = datetime.fromtimestamp(os.path.getmtime(path), tz=timezone.utc)
    return ts.strftime("%Y-%m-%dT%H:%M:%SZ")


def page(dir_path, url_path, site_root):
    entries = [
        n for n in sorted(os.listdir(dir_path), key=str.lower)
        if not n.startswith(".")
        and n not in ("index.html", "CNAME", "favicon.ico")
    ]
    dirs = [n for n in entries if os.path.isdir(os.path.join(dir_path, n))]
    files = [n for n in entries if not os.path.isdir(os.path.join(dir_path, n))]
    dirs.sort(key=str.lower)
    files.sort(key=str.lower)

    title = os.path.basename(dir_path) or "package.tatalvpai.vip"
    if dir_path == site_root:
        title = "package.tatalvpai.vip"

    # breadcrumbs: /openwrt-24.10/x86_64/
    crumbs = [("", "/")]
    acc = ""
    for part in [p for p in url_path.split("/") if p]:
        acc += "/" + part
        crumbs.append((part, acc + "/"))

    crumb_html = "".join(
        '<a href="%s">%s</a>%s' % (html.escape(link), html.escape(text or "/"), "/" if i else "")
        for i, (text, link) in enumerate(crumbs)
    )

    rows = []
    grid = []
    if url_path != "/":
        rows.append(
            '<tr class="file"><td></td><td><a href="../"><span class="go-up">..</span></a></td>'
            "<td>&mdash;</td><td class=\"timestamp hideable\"></td><td class=\"hideable\"></td></tr>"
        )

    total = 0
    for name in dirs:
        rows.append(
            '<tr class="file"><td></td><td><a href="%s/">%s<span class="name">%s/</span></a></td>'
            "<td>&mdash;</td><td class=\"timestamp hideable\"><time datetime=\"%s\">%s</time></td>"
            '<td class="hideable"></td></tr>'
            % (urllib.parse.quote(name), FOLDER, html.escape(name),
               iso_time(os.path.join(dir_path, name)), iso_time(os.path.join(dir_path, name)))
        )
        grid.append(
            '<div class="entry"><a href="%s/" title="%s">%s<div class="name">%s</div>'
            '<div class="size">&mdash;</div></a></div>'
            % (urllib.parse.quote(name), html.escape(name), FOLDER, html.escape(name))
        )

    for name in files:
        full = os.path.join(dir_path, name)
        size = os.path.getsize(full)
        total += size
        hs = human_size(size)
        rows.append(
            '<tr class="file"><td></td><td><a href="%s">%s<span class="name">%s</span></a></td>'
            '<td class="size" data-size="%d"><div class="sizebar"><div class="sizebar-bar"></div>'
            '<div class="sizebar-text">%s</div></div></td>'
            '<td class="timestamp hideable"><time datetime="%s">%s</time></td>'
            '<td class="hideable"></td></tr>'
            % (urllib.parse.quote(name), icon_for(name, False), html.escape(name), size, hs,
               iso_time(full), iso_time(full))
        )
        grid.append(
            '<div class="entry"><a href="%s" title="%s">%s<div class="name">%s</div>'
            '<div class="size">%s</div></a></div>'
            % (urllib.parse.quote(name), html.escape(name), icon_for(name, False), html.escape(name), hs)
        )

    return """<!DOCTYPE html>
<html lang="zh-CN">
	<head>
		<title>%(title)s</title>
		<meta charset="utf-8">
		<meta name="color-scheme" content="light dark">
		<meta name="viewport" content="width=device-width, initial-scale=1.0">
		<link rel="icon" href="/favicon.ico" type="image/x-icon">
<style>%(css)s%(extra)s</style>
</head>
<body>
	<header>
		<div class="wrapper">
			<div class="breadcrumbs">Folder Path</div>
				<h1>
					%(crumbs)s
				</h1>
			</div>
		</header>
		<div class="wrapper">
			<main>
				<div class="meta">
					<div id="summary">
						<span class="meta-item">
							<b>%(ndirs)d</b> director%(dirword)s
						</span>
						<span class="meta-item">
							<b>%(nfiles)d</b> file%(fileword)s
						</span>
					</div>
					<a id="layout-list" class="layout current">
						<svg xmlns="http://www.w3.org/2000/svg" class="icon icon-tabler icon-tabler-layout-list" width="16" height="16" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" fill="none" stroke-linecap="round" stroke-linejoin="round">
							<path stroke="none" d="M0 0h24v24H0z" fill="none"/>
							<path d="M4 4m0 2a2 2 0 0 1 2 -2h12a2 2 0 0 1 2 2v2a2 2 0 0 1 -2 2h-12a2 2 0 0 1 -2 -2z"/>
							<path d="M4 14m0 2a2 2 0 0 1 2 -2h12a2 2 0 0 1 2 2v2a2 2 0 0 1 -2 2h-12a2 2 0 0 1 -2 -2z"/>
						</svg>
						List
					</a>
					<a id="layout-grid" class="layout">
						<svg xmlns="http://www.w3.org/2000/svg" class="icon icon-tabler icon-tabler-layout-grid" width="16" height="16" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" fill="none" stroke-linecap="round" stroke-linejoin="round">
							<path stroke="none" d="M0 0h24v24H0z" fill="none"/>
							<path d="M4 4m0 1a1 1 0 0 1 1 -1h4a1 1 0 0 1 1 1v4a1 1 0 0 1 -1 1h-4a1 1 0 0 1 -1 -1z"/>
							<path d="M14 4m0 1a1 1 0 0 1 1 -1h4a1 1 0 0 1 1 1v4a1 1 0 0 1 -1 1h-4a1 1 0 0 1 -1 -1z"/>
							<path d="M4 14m0 1a1 1 0 0 1 1 -1h4a1 1 0 0 1 1 1v4a1 1 0 0 1 -1 1h-4a1 1 0 0 1 -1 -1z"/>
							<path d="M14 14m0 1a1 1 0 0 1 1 -1h4a1 1 0 0 1 1 1v4a1 1 0 0 1 -1 1h-4a1 1 0 0 1 -1 -1z"/>
						</svg>
						Grid
					</a>
				</div>
				<div class="listing" id="listing">
				<table aria-describedby="summary">
					<thead>
					<tr>
						<th></th>
						<th>
							<a href="?sort=namedirfirst&amp;order=desc" class="icon">
								<svg xmlns="http://www.w3.org/2000/svg" class="icon icon-tabler icon-tabler-caret-up" width="24" height="24" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" fill="none" stroke-linecap="round" stroke-linejoin="round">
									<path stroke="none" d="M0 0h24v24H0z" fill="none"/>
									<path d="M18 14l-6 -6l-6 6h12"/>
								</svg>
							</a>
							<a href="?sort=name&amp;order=asc">
								Name
							</a>
							<div class="filter-container">
								<svg id="search-icon" xmlns="http://www.w3.org/2000/svg" class="icon icon-tabler icon-tabler-search" width="24" height="24" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" fill="none" stroke-linecap="round" stroke-linejoin="round">
									<path stroke="none" d="M0 0h24v24H0z" fill="none"/>
									<path d="M10 10m-7 0a7 7 0 1 0 14 0a7 7 0 1 0 -14 0"/>
									<path d="M21 21l-6 -6"/>
								</svg>
								<input type="search" placeholder="Search" id="filter">
							</div>
						</th>
						<th>
							<a href="?sort=size&amp;order=asc">
								Size
							</a>
						</th>
						<th class="hideable">
							<a href="?sort=time&amp;order=asc">
								Modified
							</a>
						</th>
						<th class="hideable"></th>
					</tr>
					</thead>
					<tbody>
%(rows)s
					</tbody>
				</table>
				<div class="gridview">
%(grid)s
				</div>
			</div>
				%(readme)s
			</main>
		</div>
%(footer)s
<script>%(js)s</script>
	</body>
</html>
""" % {
        "title": html.escape(title),
        "css": CSS,
        "extra": EXTRA_CSS,
        "crumbs": crumb_html,
        "footer": FOOTER,
        "readme": README_BLOCK if dir_path == site_root else "",
        "ndirs": len(dirs),
        "dirword": "y" if len(dirs) == 1 else "ies",
        "nfiles": len(files),
        "fileword": "" if len(files) == 1 else "s",
        "total": human_size(total),
        "rows": "\n".join(rows),
        "grid": "\n".join(grid),
        "js": JS,
    }


def main():
    root = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else ".")
    count = 0
    for dirpath, dirnames, _ in os.walk(root):
        dirnames.sort(key=str.lower)
        rel = os.path.relpath(dirpath, root)
        url = "/" if rel == "." else "/" + rel.replace(os.sep, "/") + "/"
        with open(os.path.join(dirpath, "index.html"), "w", encoding="utf-8", newline="\n") as f:
            f.write(page(dirpath, url, root))
        count += 1
    print("wrote %d listing pages under %s" % (count, root))


if __name__ == "__main__":
    main()
