#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Check that the SBOMs together describe everything in the image:
# the installed packages, the boot chain and the kernel.
set -euo pipefail
export LC_ALL=C  # same sort order on every machine

deploy="${1:-build/tmp/deploy/images/olimex-imx8mp-evb}"
image="$deploy/core-image-minimal-olimex-imx8mp-evb.rootfs"
failed=0

ok()   { echo "OK    $1"; }
fail() { echo "FAIL  $1"; failed=1; }

# Print the package names of one kind (install, specification, ...)
names() {
    jq -r --arg kind "$2" '."@graph"[]
        | select(.type == "software_Package" and .software_primaryPurpose == $kind)
        | .name' "$1" | sort -u
}

# 1. Every file exists and is SPDX 3.0
for f in "$image" "$deploy/imx-boot-recipe-sbom" "$deploy/linux-fslc-imx-recipe-sbom"; do
    f="$f.spdx.json"
    if [ ! -f "$f" ]; then
        echo "FAIL  missing file: $f"
        exit 1
    fi
    version=$(jq -r '[."@graph"[] | .specVersion? // empty] | unique | join(",")' "$f")
    case "$version" in
        3.0|3.0.*) ok "SPDX $version: $(basename "$f")" ;;
        *)         fail "not SPDX 3.0 ('$version'): $(basename "$f")" ;;
    esac
done

# 2. Every installed package is in the image SBOM
missing=$(comm -23 <(cut -d' ' -f1 "$image.manifest" | sort -u) \
                   <(names "$image.spdx.json" install))
if [ -z "$missing" ]; then
    ok "all $(wc -l < "$image.manifest") installed packages are described"
else
    fail "packages not in the image SBOM: $(echo $missing)"
fi

# 3. The boot chain and the kernel are in the recipe SBOMs
check_recipe() {
    if names "$deploy/$1-recipe-sbom.spdx.json" specification | grep -Fx "$2" > /dev/null; then
        ok "$2 is described"
    else
        fail "$2 is not in the $1 SBOM"
    fi
}
for r in imx-boot u-boot-olimex imx-atf optee-os imx-boot-firmware-files; do
    check_recipe imx-boot "$r"
done
check_recipe linux-fslc-imx linux-fslc-imx

exit "$failed"