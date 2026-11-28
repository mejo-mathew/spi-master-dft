# SPI Master Controller — DFT and ATPG

Academic ASIC testing project: an 8-bit, parameterized SPI master synthesized in Cadence Genus and tested with Cadence Modus. The design uses a single system clock, asynchronous active-low reset, a three-state FSM, configurable clock division and CPOL/CPHA controls.


For detailed results and simulation steps: https://drive.google.com/drive/folders/1eQjOa0fm8heDTOuGmDscZIa9lfm9OzW7?usp=sharing

## Measured results

| Metric | Result |
|---|---:|
| Baseline cells / area | 157 / 5761.040 |
| Scan-enabled cells / area | 171 / 7147.150 |
| DFT area overhead | 24.06% |
| Scannable registers | 44/44 |
| Initial / final DFT rule violations | 0 / 0 |
| Scan chains / length | 1 / 44 bits |
| Static faults tested | 1662 / 1662 |
| Modus TCov / ATCov | 100.00% / 100.00% |
| Scan + logic sequences | 1 + 53 = 54 |

These are archived tool results, not newly executed tests. The reported static fault coverage is qualified by the technology-model parsing issue described below. Area is in library units.

## Flow

```mermaid
flowchart LR
    RTL[Verilog RTL] --> GEN[Genus synthesis]
    GEN --> BASE[Baseline netlist]
    GEN --> DFT[DFT checks and scan insertion]
    DFT --> SCAN[Scan netlist and ATPG handoff]
    SCAN --> MOD[Modus FULLSCAN and ATPG]
    MOD --> MET[Coverage and analysis]
```

## Project structure

- `rtl/spi_master.v` — original design from the submission.
- `constraints/spi_master.sdc` — archived 20 ns clock constraints (SCL180-specific cell restrictions included).
- `scripts/run_genus_baseline.tcl` — reconstructed baseline synthesis commands.
- `scripts/run_genus_dft.tcl` — portable adaptation of the submitted DFT script.
- `results/` — selected area, gate, DFT, scan and ATPG reports/excerpts and metrics.
- `docs/notes.md` — design analysis, limitations and evidence scope.

## Reproduce on a licensed Cadence installation

Original tools: Genus 21.14-s082_1 and Modus 20.12-s002_1. Use the authorized `tsl18fs120_scl_ss` Liberty and matching ATPG Verilog model. Do not download or redistribute PDK files without permission. Run from this repository's root. The adapted scripts have not been executed in this packaging environment.

For Bash:

```bash
export SCL_LIB=/absolute/path/to/authorized/tsl18fs120_scl_ss.lib
export SCL_ATPG_MODEL=/absolute/path/to/authorized/atpg_cell_models.v
genus -f scripts/run_genus_baseline.tcl
genus -f scripts/run_genus_dft.tcl
```

For csh/tcsh, use `setenv SCL_LIB /actual/path` and `setenv SCL_ATPG_MODEL /actual/path` instead of `export`.

Genus generates the scan netlist, SCANDEF and ATPG handoff under `outputs/modus_atpg/`. Inspect the generated script and paths, then start Modus from the repository root:

```bash
modus
```

Inside Modus (actual run's command):

```tcl
source outputs/modus_atpg/runmodus.atpg.tcl
```

The handoff builds the model, defines FULLSCAN, reports/verifies test structures, builds the static fault model, generates logic/scan tests, reports switching and exports parallel Verilog vectors. The generated script can delete existing test databases/results; back them up before rerunning. Preserve error handling and resolve model errors rather than suppressing them.

## Limitations

- The original Modus model-build log contains 30 `UDPROW` parsing errors and `TEI-813` severe warning. Model build and ATPG completed, but an independently validated clean cell-model run remains necessary.
- `TBM-099` indicates excessive switching in the selected ATPG patterns. Average/max scan switching: 49.68%/84.09%; capture: 17.88%/97.72%.
- Coverage is limited to the static fault model; dynamic faults were excluded. External vector simulation and functional equivalence were not demonstrated in the archived run.
- Licensed technology libraries, technology-dependent netlists, raw databases, generated vectors and the personally identified academic report are intentionally omitted from this GitHub-ready bundle. Retain them privately and publish only if the institution permits it.

Review course rules and obtain all team members' consent before sharing. No open-source license is asserted for the group work.
