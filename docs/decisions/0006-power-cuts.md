# 0006: Each weak moment gets its own power-cut campaign

Status: decided. The bench is proved and simulated, not wired to a board yet.
Written on 29 December 2026. Threat: T12. Stage: S6.

## Question

A power cut during an update must not leave a dead device. How many cuts are
enough to believe that, and when should they come?

## Decision

Four campaigns instead of one long random test. The first three have at least
1000 cuts each.

| Campaign | When the power goes |
| :--- | :--- |
| Update | While RAUC writes the other copy |
| Environment | While U-Boot saves its environment |
| Start | From switching on until the system is up |
| Series | In seven starts in a row, before any of them is complete |

An FPGA board switches the power. Its design and its limits are in
[fpga-safety-monitor/bench](https://github.com/nikidimitrow/fpga-safety-monitor/tree/develop/bench).

## Why not one long random test

- **A number holds only for cuts of the same kind.** 1000 cuts without a failure
  mean, with 95 % confidence, that fewer than 0.30 % of such cuts stop the
  device. After 100 cuts it is 3 %.
- **Short moments are missed.** If U-Boot writes for 10 ms and the cuts are
  spread over 30 s, one cut in 3000 hits the write. A test of 1000 cuts misses
  it completely in 7 of 10 cases.
- **Single cuts never use up the attempts.** RAUC gives each copy three, and a
  complete start gives them back. Six interrupted starts in a row use up both
  copies, and the seventh finds none left. What has to happen then is decided in
  [0003](0003-choice-of-copy.md), and only a series shows whether it does.

## Options compared

| Option | For | Against |
| :--- | :--- | :--- |
| **FPGA board** | The moment is set to the microsecond and can be repeated. A cut counts only when the 3.3 V have been gone for half a second | Needs wiring, and had to be tested itself |
| USB relay | Cheap, and Labgrid can drive it | The moment depends on the PC and the relay, so a short write is hard to hit |
| By hand | Nothing to build | Cannot be counted or repeated |

The relay is the fallback if the FPGA board is not ready in time. It is enough
for the update and the series. The environment would need many more cuts with it,
because the moment varies.

## What it does not show

- The bench switches 5 V on and off and makes short dips. A supply that sags and
  stays low is another test and needs an adjustable supply.
- The result holds for one board with one storage. Another card can behave
  differently.

## Look at it again when

- A cut stops the device. Its moment becomes a campaign of its own.
- The storage or the boot loader changes.

## Sources

- [RAUC documentation](https://rauc.readthedocs.io/en/latest/reference.html),
  `boot-attempts`
- [meta-rauc-community](https://github.com/rauc/meta-rauc-community),
  `boot.cmd` in `meta-rauc-nxp` (0130875)
- The limits are 1 - 0.05^(1/n) for n cuts without a failure. The missed write
  is (1 - 1/3000)^1000.
