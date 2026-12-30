# 0002: Updates replace the whole system, in two copies

Status: decided, not built. Written on 29 December 2026. Threats: T9, T10, T11,
T12, T17. Stage: S3.

## Question

The device stands in a locked cabinet, and a repair needs a visit. How does it
get a new version so that neither a power cut nor a bad version leaves it dead?

## Decision

RAUC with two complete copies of the system. Each copy has its own kernel and
its own root file system. An update writes the copy that is not running. If the
new copy does not start, the device goes back to the other one.

The kernel has to change together with the root file system. The signed kernel
image will carry the hash of the root file system that it may start. So the two
copies cannot share it, and it cannot lie inside that file system either.

Packages are signed with a key made for this project and kept in a hardware
token.

## Options compared

| Option | For | Against |
| :--- | :--- | :--- |
| **RAUC, two copies with the kernel** | A power cut leaves the running copy untouched. Kernel fixes reach the device. The community layer knows this board | Twice the storage. The layer has to change, see below |
| RAUC as in the layer, two copies of the root file system only | Works with little change | The kernel lies in a shared partition, and an update never replaces it |
| SWUpdate, two copies | Signed packages and version limits as well | No layer for this board was found, so more would have to be written |
| Mender | Two copies, and a server for many devices | Its guide keeps the kernel inside the root file system. A kernel image with the hash of that file system cannot be there |
| Packages on the running system | Small downloads | A power cut can leave a mix of versions, and one SBOM no longer describes every device |

## Changes to the community layer

`meta-rauc-nxp` is an example, and it says so. Four things have to change:

1. The kernel moves from the shared partition into the two copies.
2. The start script and the settings of the environment exist for `u-boot-imx`
   and `u-boot-fslc`. This board uses `u-boot-olimex` and needs its own.
3. The environment of U-Boot gets a second copy. It is written at every start,
   and a power cut at that moment can damage the only one.
4. Packages are signed with the public example keys of RAUC. They are replaced
   before the first package is made.

## What it costs

- Twice the storage for the system.
- Every package holds the whole system, also for a small fix.
- An older package can be refused (`min-bundle-version`), but only while it is
  being installed. What already lies in the storage is not checked, see
  [0003](0003-choice-of-copy.md).

## Open question

The boot loader lies outside the two copies, so these updates do not reach it.
The first CVE review found 20 open entries for U-Boot. There has to be a way to
replace it, and it has no second copy to go back to. To be decided before S5.

## How it will be tested

- Unsigned, changed and older packages are refused.
- After a change of keys the device accepts the new one and refuses the old one.
- At least 1000 power cuts in each weak moment without a dead device, see
  [0006](0006-power-cuts.md).
- One known vulnerability in the kernel is taken from report to installed fix.
  That also shows that the kernel is replaced.

## Look at it again when

- Two copies do not fit in the storage.
- Packages have to go over a slow link. RAUC can then load only the parts that
  changed.

## Sources

- [RAUC documentation](https://rauc.readthedocs.io/en/latest/), chapters
  Reference, Integration and Advanced Topics
- [meta-rauc-community](https://github.com/rauc/meta-rauc-community),
  `meta-rauc-nxp` in `wrynose` (0130875)
- [SWUpdate documentation](https://sbabic.github.io/swupdate/) and
  `meta-swupdate-boards` (7df6032)
- [Mender documentation](https://docs.mender.io/), partition layout for Yocto
