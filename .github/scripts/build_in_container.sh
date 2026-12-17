#!/usr/bin/env bash
# Exact-release SDK only: kmod-tcp-bbr3 locks to that kernel hash.
set -euo pipefail

# Only the bind mounts are runner-owned; /builder belongs to buildbot.
chown -R 1000:1000 /artifacts /builder/dl

cat > /tmp/inner.sh <<'INNER_EOF'
set -euo pipefail

export CI=""
export GITHUB_ACTIONS=""
export UPSTREAM_URL="${UPSTREAM_URL:-https://downloads.openwrt.org}"

cat << 'WGETRC_EOF' > ~/.wgetrc
dns_timeout = 15
connect_timeout = 15
read_timeout = 60
tries = 5
waitretry = 5
retry_connrefused = on
retry_on_host_error = on
retry_on_http_error = 429,500,502,503,504
continue = on
WGETRC_EOF

mkdir -p /artifacts/logs /artifacts/pkg
[ -f feeds.conf.default ] || { echo "feeds.conf.default missing"; exit 1; }
cp feeds.conf.default feeds.conf
sed -i -e 's,https://git.openwrt.org/feed/,https://github.com/openwrt/,' -e 's,https://git.openwrt.org/openwrt/,https://github.com/openwrt/,' -e 's,https://git.openwrt.org/project/,https://github.com/openwrt/,' feeds.conf
# Local feed first so same-name packages win over upstream.
sed -i '1i src-link packages_ci /feed' feeds.conf

./scripts/feeds update packages_ci base packages luci routing

# OpenList needs the go1.27 toolchain; release SDK golang is older.
rm -rf feeds/packages/lang/golang
git clone --depth 1 -b 27.x https://github.com/sbwml/packages_lang_golang feeds/packages/lang/golang
sed -i '/-linkmode external \\/d' feeds/packages/lang/golang/golang-package.mk
# quickfile needs rustc 1.94.1; 24.10 SDK ships 1.90.
rm -rf feeds/packages/lang/rust
git clone --depth 1 https://github.com/sbwml/packages_lang_rust feeds/packages/lang/rust

# Force local feed first; the plain install below cannot replace its links.
./scripts/feeds install -f -a -p packages_ci
./scripts/feeds install -a

pkgs=$(./scripts/feeds list -r packages_ci | grep -v '^TARGET:' | awk 'NF {print $1}' | sort -u)
[ -n "$pkgs" ] || { echo "::error::no packages found in packages_ci feed"; exit 1; }
echo "packages in packages_ci feed: $(printf '%s\n' "$pkgs" | wc -l)"
{
    for p in $pkgs; do
        echo "CONFIG_PACKAGE_$p=m"
    done
    echo "CONFIG_LUCI_LANG_zh_Hans=y"
    # Keep SDK kernel headers and toolchains intact for KernelPackages.
    echo "# CONFIG_AUTOREMOVE is not set"
    # LuCI host tools that lack source in the SDK.
    for opt in LUCI_CSSTIDY LUCI_UTMIN LUCI_SRCDIET; do
        echo "# CONFIG_$opt is not set"
    done
} >> .config

make defconfig

targets=()
for d in package/feeds/packages_ci/*; do
    [ -e "$d" ] || continue
    targets+=("package/feeds/packages_ci/$(basename "$d")/compile")
done
[ "${#targets[@]}" -gt 0 ] || { echo "::error::no build targets in packages_ci feed"; exit 1; }
echo "build targets: ${#targets[@]} package dir(s)"

# Keep building past failures; the workflow asserts required output.
IGNORE_ERRORS=1 make -k -j"$(( $(nproc) + 1 ))" "${targets[@]}" 2>&1 | tee /tmp/build.log || true

grep -oE 'ERROR: package/[^ ]+ .*failed to build' /tmp/build.log 2>/dev/null \
    | awk '{print $2}' | sort -u > /tmp/failed.txt || true
if [ -s /tmp/failed.txt ]; then
    echo "failed packages:"
    sed 's/^/  /' /tmp/failed.txt
    while IFS= read -r tgt; do
        [ -n "$tgt" ] || continue
        out="/artifacts/logs/$(echo "$tgt" | sed 's|^package/||; s|/|_|g').log"
        echo "=== re-running $tgt/compile V=s -> $out ==="
        make "$tgt/compile" V=s 2>&1 | tee "$out" || true
    done < /tmp/failed.txt
fi
cp /tmp/build.log /artifacts/logs/00-build.log

find bin/packages -path '*/packages_ci/*' -type f \( -name '*.ipk' -o -name '*.apk' \) \
    -exec cp {} /artifacts/pkg/ \;
# nonshared/KernelPackages land in bin/targets, not the feed dir.
find bin/targets -type f \( -name 'autocore-*.ipk' -o -name 'autocore-*.apk' \
    -o -name 'kmod-tcp-bbr3-*.apk' -o -name 'kmod-tcp-bbr3_*.ipk' \) \
    -exec cp {} /artifacts/pkg/ \;
INNER_EOF

chmod 755 /tmp/inner.sh
su -s /bin/bash buildbot -c "bash /tmp/inner.sh"
