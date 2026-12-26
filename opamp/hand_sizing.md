# Two-stage op-amp: hand sizing (21 December 2026)

Spec: VDD 1.8 V, CL 2 pF, gain >= 70 dB, GBW >= 20 MHz, PM >= 60 deg, SR >= 10 V/us, swing 0.2-1.6 V, power <= 500 uW.
Charts: SKY130 gm/ID sweeps at |VDS| = 0.9 V, VSB = 0 (../gmid/data).

These are the first hand-calculated values. The simulations led to several changes, listed in [design_history.md](design_history.md); the final sizes are in [results.md](results.md).

## Design decisions
| Quantity | Value | Reason |
|---|---|---|
| Cc | 0.7 pF | >= 0.22 CL = 0.44 pF; ~40 % margin for output parasitics |
| gm1 | 88 uS | GBW = gm1 / (2 pi Cc) = 20 MHz |
| (gm/ID)1 | 15 S/A | fT = 689 MHz (fan-out ~34), gm/gds 175; 25 S/A (minimum-current design) had fT 11.5 MHz, rejected |
| I5 | 12 uA | 2 x gm1 / 15 = 11.7 uA, rounded; SR = I5/Cc = 17 V/us |
| gm6 | 880 uS | >= 10 gm1 (RHP zero at 10 x GBW); also >= 2.2 GBW x 2 pi CL = 553 uS |
| I6 | 88 uA | gm6 / 10 S/A |
| Iref | 12 uA | M8 = M5, 1:1 mirror |

## Transistors
| Device | Type | L (um) | gm/ID (S/A) | ID (uA) | ID/W (uA/um) | W (um) | VGS from data (V) |
|---|---|---|---|---|---|---|---|
| M1, M2 | nfet_01v8 | 1 | 15 | 6 | 1.49 | 4.0 | 0.68 |
| M3, M4 | pfet_01v8 | 1 | 10 | 6 | 1.19 | 5.0 | 1.175 |
| M5 | nfet_01v8 | 1 | 10 | 12 | 4.51 | 2.7 | 0.77 |
| M6 | pfet_01v8 | 0.5 | 10 | 88 | 2.24 | 39 | 1.135 |
| M7 | nfet_01v8 | 1 | 10 | 88 | 4.51 | 19.5 | 0.77 |
| M8 | nfet_01v8 | 1 | 10 | 12 | 4.51 | 2.7 | 0.77 |

## Checks
- Power: (12 + 12 + 88) uA x 1.8 V = 202 uW (budget 500 uW).
- Expected gain: stage 1 ~ 15/(15/175 + 10/362) ~ 132; stage 2 ~ 64; total ~ 8400 (~78 dB).
- Input common-mode range: min ~ VGS1 + VDsat5 = 0.68 + 0.2 = 0.88 V (higher with body effect); max ~ (1.8 - 1.175) + Vtn 0.59 = 1.2 V. Use VCM = 1.0 V in test benches.
- Watch in simulation: M6 (L = 0.5) needs VSG = 1.135 V but node X sits at VDD - VSG4 = 1.175 V (L = 1), so I6 may come out higher than 88 uA (systematic offset). Adjust W6 if needed.
