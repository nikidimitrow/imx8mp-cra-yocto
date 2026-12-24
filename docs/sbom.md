# SBOM

The build produces three SPDX 3.0.1 files in
`build/tmp/deploy/images/olimex-imx8mp-evb/`.

| File | Describes |
| :--- | :--- |
| `core-image-minimal-olimex-imx8mp-evb.rootfs.spdx.json` | Packages installed in the root file system |
| `imx-boot-recipe-sbom.spdx.json` | Boot chain: U-Boot, TF-A, OP-TEE, NXP DDR firmware |
| `linux-fslc-imx-recipe-sbom.spdx.json` | Linux kernel |

## Why three files

The image SBOM made by OpenEmbedded-Core covers only the packages in the
root file system and the name and hash of the finished `.wic` file. The boot
chain and the kernel are copied into the image by `wic`, and that step is not
recorded. Found with OpenEmbedded-Core `85c7220a` (Yocto 6.0 Wrynose).

The `create_recipe_sbom` task describes a recipe and its dependencies, so the
kas file also runs it for `imx-boot` and `virtual/kernel`.

## Check

    kas-container build kas/olimex-imx8mp-evb.yml && scripts/check-sbom.sh

The script fails if a file is missing or is not SPDX 3.0, if an installed
package is not described, or if a part of the boot chain or the kernel is not
described.

## Limits

- The check compares names, not versions or file hashes.
- The list of boot components in the script is written by hand. A new file in
  the boot partition must be added there.
- The two recipe SBOMs describe recipes, not the exact binaries on the card.
- The NXP DDR firmware is binary only, so its contents cannot be reviewed.
- The CVE data comes from the recipes. It is not a scan for new CVEs.

## Requirement

EU CRA, Annex I, Part II (1): identify and document the components of the
product, including a machine-readable SBOM.