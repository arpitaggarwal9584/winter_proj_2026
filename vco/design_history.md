# Ring VCO: what went wrong and how it was corrected

## 1. Mistakes and corrections

| Mistake | Effect | Correction |
|---|---|---|
| The labels of stage 5 were beside its pins, not on them | The ring was open and did not oscillate | Labels deleted and placed again with `name_labels.tcl` |
| The first sizing search left out the source and drain resistance, and left no margin for wires | The slowest corner reached 778 MHz instead of 800 MHz | Limiters made 1.5 times wider |
| The first floorplan had long wires between the stages | Frequency fell from 614 to 327 MHz, and ss at 125 C reached only 596 MHz | New floorplan with stacked transistors: 480 MHz |

**Lesson from the sizes.** A ring has very small node capacitances, so wiring must be allowed for before layout. The first sizes would have missed the target even with ideal wires.

**Lesson from the floorplan.** The first floorplan was free of DRC errors and matched the schematic. Both checks pass a layout that is too slow. Only the post-layout simulation showed the problem.

## 2. Change of limiter sizes

Schematic, limiters with L = 0.5 um. The column with wiring adds a guessed 2 fF to each node.

| W of nFET / pFET limiters (um) | Maximum at ss, 125 C | The same with 2 fF of wiring | KVCO at tt, 0.9 to 1.1 V |
|---|---|---|---|
| 1 / 3 (first) | 778 MHz | 618 MHz | 1537 MHz/V |
| 1.25 / 3.75 | 938 MHz | 744 MHz | 1905 MHz/V |
| 1.5 / 4.5 (used) | 1078 MHz | 855 MHz | 2230 MHz/V |

The finished layout reaches 840 MHz at this corner, close to the estimate. The price of the wider range is a 45 % higher KVCO, so noise on vctrl moves the frequency more.
