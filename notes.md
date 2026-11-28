# Design and DFT notes

The RTL's 44 storage bits comprise `state` (2), `clk_cnt` (16), `edge_cnt` (5), `tx_shift` (8), `rx_data` (8), and five one-bit registered outputs (`busy`, `done`, `sclk`, `mosi`, `cs_n`). The `clk` input drives all registers; `sclk` is an output. Asynchronous active-low reset, internal-state controllability, observability and scan-cell compatibility are the main DFT considerations.

The original scan report orders the 44 cells from `busy_reg` to `tx_shift_reg[7]`. `SE` is active high; the scan ports are `scan_in` and `scan_out`. Both rule reports show zero violations and one clock domain. Modus independently confirms the chain is controllable and observable (TSV-378).

Area overhead = (7147.150 - 5761.040) / 5761.040 * 100 = 24.06%. Sequential area rises from 3365.040 to 4663.370; inverter area rises from 90.920 to 178.700. Setup slack drops by 0.150 ns, from +14.199 ns to +14.049 ns, under the archived 20 ns constraint. These are synthesis estimates, not post-layout signoff.

Static faults: 1662 total, 1260 collapsed (separate population), 1662 tested, zero possibly tested, redundant or untested. 100% TCov and ATCov. A derived tested/(targeted - redundant) ratio is 100%; do not present it as a separately reported ATPG efficiency value. 54 total test sequences, 1 scan and 53 logic. Logic-test elapsed time: 1.71 s.

Evidence excerpts in `results/` are from the submitted archive. The underlying technology-model warning, high switching and missing external simulation are described in the README. No fresh Cadence run was made while preparing this package.
