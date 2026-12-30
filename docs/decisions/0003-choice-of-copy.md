# 0003: The boot loader chooses the copy to start, not a script

Status: decided, not built. Written on 29 December 2026, extended on 30 December
2026. Threats: T11, T12, T13, T14. Stage: S3 and S5.

## Question

With two copies of the system ([0002](0002-updates.md)) something has to choose
one at every start and count the attempts. In the community layer this is
`boot.scr`, a script without a signature in a shared partition. It also writes
the kernel command line.

Secure Boot checks the boot loader, and the boot loader checks the kernel. A
script between them that nobody checks can decide which root file system is used
and with which settings. The signatures around it are then worth little.

## Decision

- The choice moves into the boot loader (`CONFIG_BOOTCOMMAND`), which Secure
  Boot checks. There is no script.
- From the stored environment U-Boot takes only the variables for the choice:
  `BOOT_ORDER`, `BOOT_A_LEFT` and `BOOT_B_LEFT` (`CONFIG_ENV_WRITEABLE_LIST`).
  RAUC can still switch copies from Linux.
- The signed code sets the kernel command line at every start.
- When neither copy has an attempt left, both get their attempts back and the
  device restarts. Otherwise six interrupted starts in a row stop a device whose
  two copies are healthy. The script of the community layer has this rule. So
  does the RAUC support in U-Boot (`CONFIG_BOOTMETH_RAUC_RESET_ALL_ZERO_TRIES`).
  If both copies are really broken, the device keeps trying, which is no worse
  than standing still.

S3 still uses the script, so that updates can be tested early. S5 removes it.

## Options compared

| Option | For | Against |
| :--- | :--- | :--- |
| **Code in the signed boot loader** | One signature covers it. RAUC works as before | Other rules need a new boot loader, and that has no second copy |
| `boot.scr`, as in the layer | Ready, and easy to change | Whoever can write to the card changes the command line |
| A signed script | The rules can change without a new boot loader | Both copies share it, so a power cut while it is replaced can leave none |
| RAUC support in U-Boot 2025.10 and later | Choice and counting are in the boot loader already | This board uses 2024.04. Up to 2026.10 it still runs a script from the copy, and that would need a signature too |
| barebox | The choice and a protected store for it are built in, and RAUC supports it | Not ported to this board |

## Before it protects anything

U-Boot for this board is version 2024.04 from a branch of NXP. Before 2026.04
the signature check of a kernel image can be bypassed (CVE-2026-46728). The
source used here does not have the fix (e3219a5a, checked on 29 December 2026).
Either the fix is ported or the version is raised. A kernel image prepared for
this fault must be refused before Secure Boot counts as done.

## What stays open

Nothing checks the version at start. Whoever can write to the storage can put an
older system there. Its signature is genuine, so it starts, with its known
vulnerabilities (T11). The version check of RAUC does not help, because nothing
is installed through RAUC.

This needs a version counter that cannot be turned back, for example in fuses or
in the protected area of an eMMC. To be decided before S5.

## How it will be tested

- A changed kernel and a changed block of the root file system are refused.
- A changed command line in the stored environment has no effect.
- After a power cut while the environment is saved the device still starts, see
  [0006](0006-power-cuts.md).
- After six interrupted starts in a row the device still comes up, see the
  series in [0006](0006-power-cuts.md).

## Look at it again when

- U-Boot 2027.01 is released. Its candidate rc5 can start the chosen copy with a
  built-in command instead of a script (`CONFIG_BOOTMETH_RAUC_BOOTCMD`), for the
  same reason as here. A move to it would bring the signature fix as well and
  save own code. This board would have to be ported to it first.

## Sources

- [meta-rauc-community](https://github.com/rauc/meta-rauc-community),
  `boot.cmd` in `meta-rauc-nxp` (0130875)
- U-Boot 2024.04, `env/Kconfig` and `env/flags.c`
- [RAUC support in U-Boot](https://docs.u-boot.org/en/latest/develop/bootstd/rauc.html)
- [CVE-2026-46728](https://nvd.nist.gov/vuln/detail/CVE-2026-46728) and its
  [fix](https://github.com/u-boot/u-boot/commit/2092322b31cc8b1f8c9e2e238d1043ae0637b241)
- [barebox](https://github.com/barebox/barebox), `Documentation/user/state.rst`
  and `arch/arm/boards/` (1791be3)
