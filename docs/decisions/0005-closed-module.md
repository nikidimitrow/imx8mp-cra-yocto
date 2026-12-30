# 0005: One module stays open, the other is closed for good

Status: decided, not done. Written on 29 December 2026. Threats: T13, T14, T15.
Stage: S4 and S5.

## Question

Secure Boot on this chip is switched on with fuses. A fuse is burned once. From
then on the chip starts only signed software, and a mistake cannot be taken
back. How can this be developed, and how can it be proved?

## Decision

Two modules of the same type on one carrier board.

- **The open module** is for development and for a rehearsal of every step. The
  signed chain has to start on it without a single error reported by the boot
  ROM (`hab_status`).
- **The closed module** is used only after that. First the hash of the keys,
  then the fuse that closes the chip. JTAG is switched off last and completely
  (`SJC_DISABLE`), when the signed chain has started on the closed chip.

A statement about protection counts only if it was tested on the closed module.
The open one shows that things work, not that they protect.

## Why the open module proves nothing

- It also starts software without a signature.
- Its crypto block uses a fixed test key instead of the key of the chip.
  Encrypted data is then not tied to one device.
- JTAG is open. The mode with a password does not work on this chip (NXP erratum
  ERR052318). Two fuses are left. "No Debug" blocks the processor and its memory
  but may leave the boundary scan. `SJC_DISABLE` switches off all of JTAG.

## Options compared

| Option | For | Against |
| :--- | :--- | :--- |
| **Two modules, one closed** | Every step is rehearsed. The protection is tested on real hardware | A second module, and a mistake with the fuses costs it |
| One module, never closed | No risk | Secure Boot, the encryption key and JTAG cannot be proved |
| One module, closed at the end | Cheaper | No way back to development, and one mistake stops the project |

## What it costs

- The closed module can never go back to unsigned software or to JTAG.
- With the key of the chip in use, data encrypted before becomes unreadable. The
  data partition is made again and the tests of S4 are repeated.
- Without the signing keys the closed module can never get another boot loader.
  They need a backup that is not in the build machine.

## How it will be tested

On the closed module:

- A changed boot loader, a changed kernel and a changed block of the root file
  system are refused.
- There is no access through UART or JTAG.
- The storage is unreadable in another device.

The signature check of U-Boot has to be repaired first, see
[0003](0003-choice-of-copy.md).

## Look at it again when

- Fault injection starts. It needs a closed module that may be destroyed.

## Sources

- U-Boot 2024.04, `doc/imx/habv4/guides/`
- [Trusted keys in the Linux kernel](https://docs.kernel.org/security/keys/trusted-encrypted.html),
  section on CAAM
- [NXP AN4686](https://docs.nxp.com/bundle/AN4686/page/topics/secure_jtag.html),
  Secure JTAG
- Toradex, [Secure Debug on NXP i.MX](https://github.com/toradex/meta-toradex-security/blob/wrynose/docs/README-secure-debug-sjc.md),
  for what each fuse leaves open
