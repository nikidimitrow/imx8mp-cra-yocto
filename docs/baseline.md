# Security baseline, before hardening

State of the image on 26 December 2026, built from commit `f84f7b7`. Only the
files were examined. The board has not been started yet. Threats (T) and stages
(S) are explained in the [threat model](threat-model.md).

## Already good

- All 22 accounts are locked. There is no default password.
- No SSH, Telnet, FTP or web server is installed.
- LLMNR and multicast DNS are off.
- Kernel memory protection, address randomisation, stack protection and the
  limit on BPF for normal users are on.

## Findings

| ID | Finding | Threat | Stage |
| :--- | :--- | :--- | :--- |
| F1 | A key press within 2 seconds opens the U-Boot console. Changed kernel parameters should then give a root shell without a password | T14 | S5 |
| F2 | U-Boot tries to start from USB before the card | T13 | S5 |
| F3 | U-Boot contains `fuse`, `fastboot`, `saveenv`, `ext4write`, `mtest` and `tftpboot` | T13, T14 | S5 |
| F4 | The kernel is not signed or checked, and secure boot is not enabled | T13 | S5 |
| F5 | The kernel has no dm-verity, does not require signed modules and has no lockdown | T13 | S4 |
| F6 | `KEXEC`, `DEVMEM`, `DEBUG_FS` and `MAGIC_SYSRQ` are on. `KEXEC` can bypass secure boot | T13 | S4 |
| F7 | `FORTIFY_SOURCE`, `HARDENED_USERCOPY` and `INIT_ON_ALLOC_DEFAULT_ON` are off | T1, T7 | S4 |
| F8 | There is no encrypted partition for data and keys | T15 | S4 |
| F9 | The log is kept in memory and is lost on restart | T18 | S8 |
| F10 | Fallback DNS and NTP servers belong to Cloudflare, Google and Quad9. The product should talk only to the customer server | T3 | S4 |
| F11 | The network address is accepted from any DHCP server | T3 | S7 |
| F12 | 15 programs run with the rights of their owner (setuid) | T6 | S4 |
| F13 | An unused DHCP server (`udhcpd`) is installed. It does not start | T7 | S4 |

## Numbers to compare after hardening

| Measure | Before |
| :--- | :--- |
| Accounts that can log in | 0 of 22 |
| Programs with setuid | 15 |
| Selected kernel options not as wanted | 10 of 16 |
| kernel-hardening-checker 0.6.17.1 | 130 OK, 99 FAIL |
| Seconds to interrupt U-Boot | 2 |

The full kernel report is in
[baseline-kernel-check.txt](baseline-kernel-check.txt). A FAIL is a difference
from a recommendation, not a vulnerability.

## Limits

- U-Boot commands were found by searching for their names in the binary. A name
  that is not found is not proof that the command is missing.
- The findings come from files. How the device behaves is not tested.

## To test on the board

- The U-Boot console and the root shell from F1, and starting from USB (F2)
- The full command list of U-Boot
- Open network ports
- JTAG and the state of the secure boot fuses
