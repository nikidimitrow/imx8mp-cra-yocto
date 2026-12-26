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