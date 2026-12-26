# Threat model

Self assessment. The product and its assumptions are described in
[CRA product classification](cra-classification.md).

## Assets

C = confidentiality, I = integrity, A = availability.

| ID | Asset | Protect | What happens if it is lost |
| :--- | :--- | :--- | :--- |
| A1 | Boot chain, kernel and system software | I | The attacker controls the whole device |
| A2 | Update signing key (kept by the manufacturer) | C | False updates are accepted by every device |
| A3 | Private key that identifies the device | C | Another machine can pretend to be the device |
| A4 | Measurements | C, I, A | Wrong decisions, or leaked production data |
| A5 | Settings, accounts and trusted certificates | C, I | Access for strangers, or data sent to the wrong server |
| A6 | Security log | I, A | An attack leaves no trace |
| A7 | The factory network around the device | I, A | The device becomes a way into other machines |

## Trust boundaries

```mermaid
flowchart LR
  M["Machines and sensors"]
  T["Technician on site"]
  R["Remote maintenance"]
  P["Manufacturer: signs updates"]
  S["Customer server"]
  X["Physical access to the board"]

  subgraph D["Device"]
    A["Data collection and services"]
    L["Linux system"]
    B["Boot chain and OP-TEE"]
  end

  M -->|"B1: measurements"| D
  D -->|"B2: protected data"| S
  T -->|"B3: local access"| D
  R -->|"B4: through a connection opened by the device"| D
  P -->|"B5: signed update"| D
  X -->|"B6: UART, JTAG, USB, SD card"| D
```

| ID | Boundary | Why it is not trusted |
| :--- | :--- | :--- |
| B1 | Machines | Industrial protocols often have no authentication |
| B2 | Customer server | Not under our control and can be taken over |
| B3 | Technician on site | Can make mistakes or misuse access |
| B4 | Remote maintenance | The account or the computer used can be stolen |
| B5 | Updates | The package travels through systems we do not control |
| B6 | Physical access | A cabinet lock delays an attacker but does not stop one |
## Attackers

| ID | Attacker | What they can do |
| :--- | :--- | :--- |
| P1 | Malware already in the factory network | Scans and attacks everything it can reach, without a person behind it |
| P2 | Outsider on the internet | Controls the network path or the customer server |
| P3 | Person with an account | Technician or remote support who misuses it, or whose account was stolen |
| P4 | Visitor at an open cabinet | A few minutes with the board and its connectors |
| P5 | Owner of a stolen or discarded device | Unlimited time in a workshop, with simple tools |
| P6 | Supplier of a component, or an intruder in our build | Changes the software before it is signed |

Phase 1 aims at SL 2 of IEC 62443: deliberate attacks with simple means. Fault
injection and side-channel attacks on the chip are left for phase 2.

## Threats

STRIDE: S = false identity, T = change of data or code, R = denying or hiding
an action, I = leaked information, D = loss of service, E = more rights than
allowed.

| ID | Boundary | Threat | STRIDE | Assets | Attacker |
| :--- | :--- | :--- | :--- | :--- | :--- |
| T1 | B1 | Malformed data from a machine crashes the collector or runs code in it | D, E | A1, A4, A7 | P1 |
| T2 | B1 | False measurements are sent in the name of a machine | S | A4 | P1 |
| T3 | B2 | A false server receives the data or sends settings | S, I | A4, A5 | P2 |
| T4 | B2 | Data is read or changed on the way to the server | T, I | A4 | P2 |
| T5 | B3, B4 | Login with a default, weak or stolen password | S, E | A1, A5 | P1, P2, P3 |
| T6 | B3, B4 | A user does more than their role allows | E | A1, A5 | P3 |
| T7 | B1, B4 | A vulnerable network service on the device is attacked | E | A1, A7 | P1, P2 |
| T8 | B1 | A flood of traffic stops the data collection | D | A4 | P1 |
| T9 | B5 | A false or modified update is installed | T | A1 | P2, P3 |
| T10 | B5 | The update signing key is stolen | S, T | A1, A2 | P6 |
| T11 | B5 | An old version with a known vulnerability is installed | T, E | A1 | P2, P3 |
| T12 | B5 | Power fails during an update and the device no longer starts | D | A1, A4 | Accident |
| T13 | B6 | The device starts changed software from the card | T, E | A1 | P4, P5 |
| T14 | B6 | UART or JTAG gives control over the device | E | A1, A3 | P4, P5 |
| T15 | B6 | The storage is read in a workshop | I | A3, A4, A5 | P5 |
| T16 | B6 | A discarded device still holds data and keys | I | A3, A4, A5 | P5 |
| T17 | All | A known vulnerability in a component is not fixed | E | A1, A7 | P1, P2 |
| T18 | B3, B4 | The attacker deletes or floods the log | R | A6 | P1, P3 |
| T19 | B5 | A malicious component enters the image during the build | T | A1 | P6 |

## Risk

Rated for the product with its planned functions and no protection added.
Risk = likelihood x impact. The numbers are our own judgement, used to set
priorities. They are not measurements.

| Value | Likelihood | Impact |
| :--- | :--- | :--- |
| 1 | Needs rare access, skill or luck | Short interruption, recovers on its own |
| 2 | Simple means, but needs access or an account first | One device or its data |
| 3 | Can happen at any time, often automated | Full control over a device, or many devices |

High = 6 to 9, medium = 3 to 4, low = 1 to 2.

| ID | Likelihood | Impact | Risk | Level | Reason |
| :--- | :--- | :--- | :--- | :--- | :--- |
| T5 | 3 | 3 | 9 | High | Malware tries common passwords automatically |
| T7 | 3 | 3 | 9 | High | Malware scans the network for open services |
| T17 | 3 | 3 | 9 | High | New vulnerabilities appear all the time and affect every device |
| T1 | 2 | 3 | 6 | High | Needs an infected machine, then code runs in the device |
| T9 | 2 | 3 | 6 | High | Needs a way to deliver the package |
| T11 | 2 | 3 | 6 | High | Old packages are genuine and easy to find |
| T12 | 3 | 2 | 6 | High | Power fails in every factory, and repair needs a visit |
| T13 | 2 | 3 | 6 | High | Changing the card takes minutes |
| T14 | 2 | 3 | 6 | High | The connectors are on the board |
| T2 | 2 | 2 | 4 | Medium | Many protocols do not identify the sender |
| T3 | 2 | 2 | 4 | Medium | Needs control over the network path |
| T4 | 2 | 2 | 4 | Medium | Needs control over the network path |
| T6 | 2 | 2 | 4 | Medium | Needs an account |
| T15 | 2 | 2 | 4 | Medium | Needs the device itself |
| T16 | 2 | 2 | 4 | Medium | Every device is discarded one day |
| T18 | 2 | 2 | 4 | Medium | Usually follows another successful attack |
| T10 | 1 | 3 | 3 | Medium | Unlikely, but affects every device |
| T19 | 1 | 3 | 3 | Medium | Unlikely, but affects every device |
| T8 | 2 | 1 | 2 | Low | Data collection continues after the flood ends |

T10 and T19 are handled as high: a single success reaches every device, and
multiplication hides that.

## Protection

Stages: S1 build and SBOM, S3 updates, S4 file system and hardening, S5 secure
boot, S6 power-cut test, S7 network and access, S8 logging and load test, S9
vulnerability handling. Only S1 is done. The rest is planned.

| ID | Risk | Protection | Stage | How it is tested |
| :--- | :--- | :--- | :--- | :--- |
| T5 | 9 | No default password, keys instead of passwords, lockout after failed logins | S4, S7 | Common passwords and repeated failures are refused |
| T7 | 9 | Only needed services, packet filter that blocks by default, isolated services | S4, S7 | Port scan from the factory side shows only the expected ports |
| T17 | 9 | SBOM, regular CVE check, signed security update | S1, S3, S9 | One known vulnerability is taken from report to installed fix |
| T1 | 6 | Isolated collector with few rights, robust input checks | S7, S8 | Fuzzing of the inputs without a crash |
| T9 | 6 | Update accepted only with our signature | S3 | Unsigned and changed packages are refused |
| T11 | 6 | Version check that refuses older updates | S3 | A genuine older package is refused |
| T12 | 6 | Two copies of the system, return to the working one | S3, S6 | At least 1000 power cuts without a dead device |
| T13 | 6 | Secure boot and verified root file system | S4, S5 | A changed kernel and a changed file system block are refused |
| T14 | 6 | Locked U-Boot console, JTAG disabled in the chip | S5 | No access through UART or JTAG on the closed module |
| T2 | 4 | Only known machines are allowed by the packet filter | S7 | Data from an unknown address is refused |
| T3 | 4 | Mutual TLS, server certificate is checked | S7 | A server with a wrong certificate is refused |
| T4 | 4 | TLS 1.3 encryption | S7 | Captured traffic shows no readable data |
| T6 | 4 | Separate roles with the fewest rights needed | S7 | Each role is refused the actions of the others |
| T15 | 4 | Encrypted data partition, key bound to the chip | S4, S5 | The storage is unreadable in another device |
| T16 | 4 | Command that erases the key and the data | S4 | Old data cannot be read after erasing |
| T18 | 4 | Protected log with a size limit, copy sent to the server | S8 | Flooding and deleting the log leaves the copy intact |
| T10 | 3 | Signing key in a hardware token, procedure for replacing it | S3 | The key cannot be exported; the device accepts a replacement key |
| T19 | 3 | Pinned sources and build container, repeated clean build | S1 | Two builds give the same files |
| T8 | 2 | Limits for traffic and resources, watchdog | S8 | The collector recovers after a flood |

## Accepted risks

- **False measurements from a known machine (T2).** The packet filter checks the
  address, not the machine. An address can be copied. The customer should keep
  the machines in a separate network.
- **Opening the device (T13, T14).** The board has no enclosure that shows or
  resists opening, so EDR 3.11 of IEC 62443-4-2 is not met.
- **Attacks on the chip itself.** Fault injection and side channels are studied
  in phase 2.
- **Repeated build (T19).** It was done on one machine only. A fault in that
  machine would not be noticed.

## Open question

Remote maintenance (B4) has no design yet. The rules so far: off by default,
opened only by the device, separate account for each person, every session in the
log. To be decided before S7.
