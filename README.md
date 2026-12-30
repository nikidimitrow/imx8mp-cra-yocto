# imx8mp-cra-yocto

Yocto 6.0 (Wrynose) image for the Olimex iMX8MP-SOM-EVB-IND board. The goal is
an open reference platform that implements and tests the technical requirements
of the EU Cyber Resilience Act and IEC 62443-4-2.

> **Early work in progress. Do not use it in a product.** The image builds, but
> it has not been started on the board yet and has no hardening.

## Status

| Part | State |
| :--- | :--- |
| Build with pinned layers in a container | Done |
| SPDX 3.0.1 SBOM for the whole image, with a check | Done |
| Repeated from a clean clone: same files in the image | Done, on one machine |
| First start on the board | Not started |
| Hardware test bench | Not started |
| Signed A/B updates (RAUC) | Planned |
| Read-only root file system (dm-verity), encrypted data | Planned |
| Secure Boot (HABv4) | Planned |
| [CRA classification](docs/cra-classification.md) and [threat model](docs/threat-model.md) | First version |
| [Security baseline](docs/baseline.md) before hardening | Done, files only |
| CVE check and [first review](docs/cve-review.md) | Done, data of 27 December 2026 |
| [Decision records](docs/decisions/README.md) | Six, first version |

Any statement about the CRA or IEC 62443 in this repository is a self
assessment, not a certification.

## Build

You need an x86-64 Linux host with Git, Docker, `jq` and kas 5.5
(`pipx install kas==5.5`).

**NXP licence:** the board cannot start without the DDR firmware from NXP. The
kas file sets `ACCEPT_FSL_EULA = "1"`, so by building you accept the
[NXP EULA](https://github.com/Freescale/meta-freescale/blob/wrynose/EULA).
Read it first.

    git clone https://github.com/nikidimitrow/imx8mp-cra-yocto
    cd imx8mp-cra-yocto
    scripts/build.sh

The first build takes about 3 hours on 12 CPU threads with 32 GB of RAM, and the `build/` folder grows to about 33 GB. The SD card image is
`build/tmp/deploy/images/olimex-imx8mp-evb/core-image-minimal-olimex-imx8mp-evb.rootfs.wic.gz`.

## Contents

| Path | Contents |
| :--- | :--- |
| `kas/` | Build description: layers, exact commits, board, settings |
| `meta-cra/` | Yocto layer with the changes made by this project |
| `scripts/` | Checks |
| `docs/` | Notes and evidence, see [SBOM](docs/sbom.md) and [decisions](docs/decisions/README.md) |

## Licence

The files in this repository are under [Apache-2.0](LICENSE). The build
downloads other software that has its own licences, including binary firmware
under the NXP EULA. None of it is stored here.