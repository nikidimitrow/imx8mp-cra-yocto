# 0001: Yocto 6.0, with every source pinned

Status: decided, built. Written on 29 December 2026, corrected on 30 December
2026. Threats: T17, T19. Stage: S1.

## Question

Which Linux does the product start from, and who decides when it changes? The
answer fixes who delivers security fixes and until when, how the list of
components is made, and how much has to be written for this board.

## Decision

Yocto 6.0 (Wrynose). Every layer is pinned to a commit and the build container
to a digest. Nothing changes until someone moves a pin.

## Options compared

| Option | For | Against |
| :--- | :--- | :--- |
| **Yocto 6.0** | Fixes until April 2030. Has this board. Writes an SPDX 3.0 SBOM by default and can check it for CVEs | New. The boot loader recipe for this board did not build and had to be [fixed](https://github.com/Freescale/meta-freescale-3rdparty/pull/395) first. RAUC itself has a branch for 6.0, but the example layer for NXP boards does not name 6.0 as supported yet, and it has no start script for the boot loader used here, see [0002](0002-updates.md) |
| Yocto 5.0 | Has this board. In use since April 2024. The RAUC example has covered this board since June 2024, with the boot loader that 5.0 uses for it (`u-boot-imx`) | Fixes only until April 2028. SPDX 2.2 by default |
| Debian | Security fixes arrive ready made | The boot chain and the kernel for this board would still have to be built, tracked and described separately |
| Buildroot | One simple tree without layers | No configuration for this board, only for others with the same chip |

Yocto 5.0 would save work on the updates, because the RAUC example fits this
board there. The later end of the fixes weighs more: with 5.0 the gap described
below would be two years longer.

## What it costs

- **Fixes do not arrive by themselves.** Someone has to move the pins, build and
  test again. The CVE check uses the newest data on every run, so it shows when
  that is needed.
- **The support ends before that of a product would.** The CRA asks for at least
  five years. A product sold in December 2027, when the CRA applies in full,
  needs fixes until December 2032, and Yocto 6.0 ends in April 2030. At least
  one move to a later release has to be planned, with all tests repeated. That
  is one more reason to automate them.
- **Long builds.** The first one takes about 3 hours and 33 GB.

## What is proved

The build was repeated from a clean clone and gave the same files in the image,
on one machine. The [SBOM](../sbom.md) covers the whole image, and the
[first CVE review](../cve-review.md) is done.

## Look at it again when

- A later long-term release has this board.
- A component of the image gets no more fixes in Yocto 6.0.

## Sources

- [Yocto Project releases](https://wiki.yoctoproject.org/wiki/Releases)
- Regulation (EU) 2024/2847, Article 13(8) and Article 71
- OpenEmbedded-Core, `create-spdx.bbclass` in `wrynose` and `scarthgap`
- [meta-rauc](https://github.com/rauc/meta-rauc) in `wrynose` (38da0e5)
- [meta-rauc-community](https://github.com/rauc/meta-rauc-community),
  `meta-rauc-nxp` in `wrynose` (0130875) and `scarthgap` (319b384). There the
  README first names only other boards, the settings for this one follow below
- [Buildroot](https://github.com/buildroot/buildroot), `configs/` (976116a)
