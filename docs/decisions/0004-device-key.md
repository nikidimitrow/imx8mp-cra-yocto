# 0004: OP-TEE keeps the device key, behind PKCS#11

Status: proposal, to be decided before S7. Written on 29 December 2026.
Threats: T14, T15, T16.

## Question

The device proves who it is with a private key (asset A3). The key must not
leave the device, and a copy of the storage must be useless in another one.
Where is it kept?

The key of the encrypted data partition is a separate question.

## Proposal

1. Programs use the key only through PKCS#11. What is behind it can then change
   without changing them.
2. The first version uses the PKCS#11 module of OP-TEE. OP-TEE runs on the main
   chip and is already part of the boot chain.
3. A TPM 2.0 follows if the target becomes SL 3, or if the server has to check
   what the device has started.

## Options compared

| Option | For | Against |
| :--- | :--- | :--- |
| **OP-TEE on the main chip** | No extra part and nothing to unplug. Stored keys are encrypted with a key of the chip | The protection is software. CVE-2026-33317 was a fault in this very module. Without RPMB, stored data can be put back to an older state |
| TPM 2.0 | The key stays in a chip made for this. Standard interface. Can record what was started | On this board it would sit on a connector. Whoever opens the cabinet can take it, and the identity with it, unless its use is tied to that record |
| Secure element, for example NXP SE050 | The key stays in a separate chip | On a connector as well, and the software comes from one vendor |
| A file in the encrypted partition | Simplest | The key is in the memory of Linux. One fault in a service can be enough to copy it |

## Before it is used

- **The fix for CVE-2026-33317.** It concerns versions 3.13.0 to 4.10.0. The
  source used here is NXP's 4.10.0 and does not have the three fixes (99f40897,
  checked on 29 December 2026). Version 4.11.0 of October 2026 has them.
- **A real root key.** If the driver for the crypto block of the chip is off,
  OP-TEE encrypts with a key of zeros, the same in every device. In NXP's 4.10.0
  the driver is on, in 4.11.0 of the project itself it is off
  (`CFG_NXP_CAAM`). So the move that brings the fix can quietly remove the
  protection. With `CFG_INSECURE=n` such a build should fail. To be tried.
- **A closed chip.** On an open one the crypto block uses a fixed test key, see
  [0005](0005-closed-module.md).

## How it will be tested

- The private key cannot be read through PKCS#11.
- A copy of the storage in another device cannot use the key.
- After the erase command the key is gone.

## Look at it again when

- The target becomes SL 3. IEC 62443-4-2 then asks for authenticators that are
  protected by hardware (CR 1.5 RE(1)).
- A product gets its own board, where a TPM can be soldered on.

## Sources

- [Trusted keys in the Linux kernel](https://docs.kernel.org/security/keys/trusted-encrypted.html)
- [OP-TEE documentation](https://optee.readthedocs.io/en/latest/), Secure
  Storage and PKCS#11
- OP-TEE, `core/kernel/otp_stubs.c`, `mk/config.mk` and
  `core/arch/arm/plat-imx/conf.mk`, in 4.11.0 and in NXP's 4.10.0
- [CVE-2026-33317](https://nvd.nist.gov/vuln/detail/CVE-2026-33317)
