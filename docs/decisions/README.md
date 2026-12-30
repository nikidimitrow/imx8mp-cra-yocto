# Decision records

One page for each decision that is hard or expensive to change later: what was
chosen, what else was possible, and what the choice costs.

| ID | Decision | Status | Threats | Stage |
| :--- | :--- | :--- | :--- | :--- |
| [0001](0001-base-system.md) | Yocto 6.0, with every source pinned | Decided, built | T17, T19 | S1 |
| [0002](0002-updates.md) | Updates replace the whole system, in two copies | Decided, not built | T9, T10, T11, T12, T17 | S3 |
| [0003](0003-choice-of-copy.md) | The boot loader chooses the copy to start, not a script | Decided, not built | T11, T12, T13, T14 | S3, S5 |
| [0004](0004-device-key.md) | OP-TEE keeps the device key, behind PKCS#11 | Proposal | T14, T15, T16 | S7 |
| [0005](0005-closed-module.md) | One module stays open, the other is closed for good | Decided, not done | T13, T14, T15 | S4, S5 |
| [0006](0006-power-cuts.md) | Each weak moment gets its own power-cut campaign | Decided, bench simulated | T12 | S6 |

Threats (T) and stages (S) are explained in the [threat model](../threat-model.md).

## How to read them

- The decisions come from the planning in December 2026. The comparison with
  other options was written on 29 December 2026 from their documentation and
  source code, and corrected on 30 December. None of the other options was built
  or measured here.
- Decided does not mean proved. Only 0001 has been built.
- When a decision changes, a new record replaces the old one, and both link to
  each other.
