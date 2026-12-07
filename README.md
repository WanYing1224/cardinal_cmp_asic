# Cardinal CMP: 16-Node 4×4 Mesh Chip Multiprocessor (RTL-to-GDSII)

A complete **RTL-to-GDSII ASIC implementation** of a 16-node Chip Multiprocessor (`cardinal_cmp`) targeting the **FreePDK45 (`gscl45nm`, 45nm)** standard-cell library. The design integrates sixteen 64-bit, 4-stage pipelined SIMD vector processor cores, sixteen memory-mapped Network Interface Components (NICs), and a 4×4 two-dimensional mesh Network-on-Chip (`gold_mesh_4x4`) with dimension-order (X-Y) routing and dual-virtual-channel routers.

---

## Table of Contents
1. [Architecture Overview](#architecture-overview)
2. [Repository Structure](#repository-structure)
3. [Toolchain & Environment](#toolchain--environment)
4. [Quickstart & Makefile Targets](#quickstart--makefile-targets)
5. [End-to-End Implementation & Results](#end-to-end-implementation--results)
   - [RTL & Gate-Level Functional Verification](#rtl--gate-level-functional-verification)
   - [Logic Synthesis & Static Timing Analysis (DC & PrimeTime)](#logic-synthesis--static-timing-analysis-dc--primetime)
   - [Formal Equivalence Verification (Conformal LEC)](#formal-equivalence-verification-conformal-lec)
   - [Place & Route and Physical Verification (Cadence Innovus)](#place--route-and-physical-verification-cadence-innovus)
6. [Arbiter Comparison Study](#arbiter-comparison-study)
7. [Known Limitations & Future Work](#known-limitations--future-work)
8. [Authors](#authors)

---

## Architecture Overview

`cardinal_cmp` is organized as a 4×4 grid of 16 homogeneous processing nodes operating under a single synchronous clock domain (`clk`) with an active-high synchronous reset (`reset`). Each node interfaces with independent external instruction memory (`imem`) and data memory (`dmem`):

- **64-Bit SIMD Vector Core (`cardinal_cpu`):**
  - 4-stage pipeline: **IF** (Instruction Fetch) $\rightarrow$ **ID** (Decode & Register Read) $\rightarrow$ **EX/MEM** (Execute & Memory Access) $\rightarrow$ **WB** (Write-Back).
  - 32×64-bit register file supporting dynamic subword-parallel execution across **8-bit (byte)**, **16-bit (halfword)**, **32-bit (word)**, and **64-bit (doubleword)** lanes with selective byte-masking (`ppp` field).
  - Split execution datapath featuring a subword-parallel **ALU** and a **Special Function Unit (`sfu`)** built with Synopsys DesignWare arithmetic blocks for multi-width multiplication, division-by-zero-safe unsigned division/modulo, integer square-root evaluation, and variable shifts.
  - Internal EX/MEM-to-ID data forwarding, priority-ordered load-use hazard stall detection, and single-cycle early branch resolution in the ID stage.
- **Memory-Mapped Network Interface (`cardinal_nic`):**
  - Decouples local `dmem` accesses from network I/O via memory-mapped addressing (`addr[16:17] == 2'b11`), allowing cores to inject packets, read incoming payloads, and poll channel status using standard load/store instructions.
  - Dual single-flit virtual-channel buffers synchronized with the mesh router's even/odd clock-polarity handshaking (`net_polarity == ~vc`) to prevent packet loss or deadlock during tight polling loops.
- **4×4 2D-Mesh Network-on-Chip (`gold_mesh_4x4`):**
  - 16 five-port routers (`router_node`) forwarding single-flit 64-bit packets with deadlock-free **X-Y dimension-order routing**, dual virtual channels per physical port, a `ready_in`/`send_out` handshake for backpressure, and single-cycle priority-skip arbitration in each output controller (`router_output_ctrl`).

---

## Repository Structure

```text
cardinal_cmp_asic/
├── makefile                        # Unified build, simulation, synthesis, STA, LEC & P&R flow
├── syn_summary.pdf                 # Logic synthesis, STA & LEC report
├── pnr_report.pdf                  # Place-and-route, CTS, power & physical verification report
├── summaryReport.rpt               # Cadence Innovus full-chip geometry & routing summary
├── design/                         # Synthesizable Verilog-2001 RTL source files
│   ├── cardinal_cmp.v              # Top-level 16-node CMP SoC
│   ├── cardinal_cpu.v              # 64-bit 4-stage SIMD vector processor core
│   ├── alu.v                       # Subword-parallel SIMD ALU
│   ├── sfu.v                       # Special Function Unit (mul, div/mod, sqrt, shift)
│   ├── register_file.v             # 32x64-bit byte-masked register file
│   ├── control_decoder.v           # Instruction & memory-mapped I/O decoder
│   ├── hazard_unit.v               # Forwarding & load-use stall controller
│   ├── cardinal_nic.v              # Memory-mapped Network Interface Component
│   ├── gold_mesh_4x4.v             # 4x4 2D-mesh NoC interconnect
│   ├── router_node.v               # 5-port dual-VC wormhole router
│   ├── router_input_ctrl.v         # Input VC buffers & X-Y routing logic
│   └── router_output_ctrl.v        # Crossbar arbiter & polarity-aware output control
├── include/                        # Behavioral memories & FreePDK45 cell behavioral models
│   ├── imem.v                      # Instruction memory model
│   ├── dmem.v                      # Data memory model
│   └── gscl45nm.v                  # FreePDK45 standard-cell simulation library
├── tb/                             # Testbench environment
│   └── tb_cardinal_cmp.v           # Full-chip self-checking testbench
├── tests/                          # r2e/r2f/r2g/r2h/r2i test programs, fills & expected dumps
├── arbiter_study/                  # Arbiter comparison experiment (RTL variants, testbenches, scripts, results)
├── doc/                            # Course handouts & references
├── scripts/                        # EDA tool automation scripts (Tcl / Do / MMMC)
│   ├── cardinal_cmp.tcl            # Synopsys Design Compiler synthesis script
│   ├── sta_cardinal_cmp.tcl        # Synopsys PrimeTime STA & SDF generation script
│   ├── lec_cardinal_cmp.do         # Conformal LEC script (incl. reachable-state constraints)
│   ├── sdf_from_netlist.tcl        # PrimeTime SDF generation for post-synthesis simulation
│   ├── cardinal_cmp_pnr.tcl        # Cadence Innovus floorplan-to-GDSII P&R script
│   └── Default.view                # Multi-Mode Multi-Corner (MMMC) timing view setup
├── tools/                          # Python automation & reporting utilities
│   ├── make_pnr_sdc.py             # Adapts post-synthesis SDC constraints for Innovus P&R
│   ├── make_pnr_report.py          # Aggregates Innovus timing, area, DRC & connectivity reports
│   └── lec_priority_reach.py       # Generates the LEC arbiter-priority reachability constraints
├── netlist/                        # Post-synthesis gate-level netlist & constraints
│   ├── cardinal_cmp.syn.v          # Mapped FreePDK45 gate-level netlist
│   └── cardinal_cmp.syn.sdc        # Post-synthesis timing constraints
├── report/                         # Synthesis, STA & simulation logs/reports
├── sta/                            # PrimeTime timing histograms, summaries & check_timing
├── lec/                            # Conformal LEC reports, summary & fault-injection netlist
├── pnr/                            # Post-route netlist, power, SDC, logs & reports
├── timingReports/                  # Innovus pre-CTS, post-CTS, hold & post-route timing reports
└── clock_report/                   # Innovus CCOpt clock tree & skew group reports
```

---

## Toolchain & Environment

- **RTL & Gate-Level Simulation:** Cadence NC-Sim / Xcelium (`ncverilog` / `xrun`) & SimVision
- **Logic Synthesis:** Synopsys Design Compiler (`dc_shell`) with Synopsys DesignWare (`DW_div`, `DW_sqrt`, `DW_mult`)
- **Static Timing Analysis (STA):** Synopsys PrimeTime (`pt_shell`)
- **Formal Equivalence Verification:** Cadence Conformal LEC (`lec`)
- **Place & Route (Physical Implementation):** Cadence Innovus v25.10-p002_1 (`innovus`)
- **Process Design Kit (PDK):** FreePDK45 (`gscl45nm`, 45nm, $V_{DD} = 1.1\text{ V}$, 10 metal layers `metal1`–`metal10`)

---

## Quickstart & Makefile Targets

All flow stages are automated through the top-level `Makefile`:

```csh
# 1. RTL Functional Simulation
make test                                             # Default program (cmp_test) in NC-Sim
make test PREFIX=tests/test_r2f_comm EXPECTED=tests/test_r2f_comm.expected UNORDERED=16:30
                                                      # Another program set (all-to-all compares packets as a set)

# 2. Logic Synthesis & PrimeTime STA
make syn CLOCK_PERIOD=11 SYN_COMPILE=compile_ultra    # Synthesize to FreePDK45 netlist (11 ns)
make sta                                              # PrimeTime STA, histogram and timing reports
make test_syn CLOCK_PERIOD=11                         # Post-synthesis simulation with SDF (runs make sdf)

# 3. Formal Equivalence Checking
make lec                                              # RTL vs netlist         -> lec/lec_report1.txt
make lec_err                                          # Fault-injected netlist -> lec/lec_report2.txt

# 4. Physical Implementation (Place & Route)
make pnr PNR_PERIOD=75 PNR_UTIL=0.60                  # Full Innovus flow (floorplan, place, CTS, route)
make pnr PNR_PERIOD=75 PNR_STOP=place                 # Optional: stop after a stage
make pnr_report                                       # Consolidated metrics -> pnr/pnrReport.txt
make pnr_gui PNR_STAGE=final                          # Open saved layout in the Innovus GUI

# 5. Arbiter comparison study (about 25 minutes)
bash arbiter_study/run_all.sh                         # -> arbiter_study/results/summary.txt

# 6. Clean Temporary Artifacts
make clean
```

---

## End-to-End Implementation & Results

### RTL & Gate-Level Functional Verification
- Validated across **39+ ISA unit test suites** plus full-system multi-core workloads (`cmp_test`, `test_r2e_cpu`, `test_r2f_comm`, `test_r2g_addrmap`, `test_r2h_blocking`, `test_r2i_tight`).
- Stress-tested 16-node all-to-all interleaved mesh traffic (1–6 Manhattan hops), 10-packet burst backpressure stalls, tight zero-VNOP status polling loops, and back-to-back synchronous reset reloads with **100% bit-accurate data memory dump parity** in both RTL and post-synthesis SDF gate-level simulations.
- `test_r2f_comm` is run with `UNORDERED=16:30`: received packets are compared as a set because arrival order depends on the arbiter.

### Logic Synthesis & Static Timing Analysis (DC & PrimeTime)
| Metric | Post-Synthesis Result |
| :--- | :--- |
| **Target Clock Period / Frequency** | $11.0\text{ ns}$ ($90.91\text{ MHz}$), `compile_ultra` |
| **Setup WNS / TNS** | $+0.039\text{ ns}$ / $0.000\text{ ns}$ (0 violating paths) |
| **Total Standard-Cell Area** | $8,056,181.068\ \mu\text{m}^2$ |
| **Leaf Cell Count** | $3,166,785\text{ cells}$ (0 inferred latches) |
| **Estimated Total Power** | $102.1194\text{ mW}$ ($73.28\text{ mW}$ internal, $2.89\text{ mW}$ switching, $25.95\text{ mW}$ leakage); DC estimate, not comparable with the post-route number below |

Critical path: all 1,024 worst-slack endpoints are `ex_wb_calc_result_reg` (16 cores × 64 bits); the next populated slack bin starts near +7.9 ns (`sta/cardinal_cmp_syn.histogram`).

<p align="center">
  <img src="images/Synthesis Results.png" alt="Synthesis Results" width="600"/>
  <br/>
  <em>Figure 1. Synthesis Results</em>
</p>

### Formal Equivalence Verification (Conformal LEC)
- **RTL vs. synthesized netlist (`lec/lec_report1.txt`, summary in `lec/lec_report1_summary.txt`):** **57,533 equivalent**, **0 non-equivalent**, **1,127 aborted** (flip-flops whose cones contain the 64-bit divider, square root and multipliers; the expected outcome for the handout).
- The first run reported 3,284 non-equivalent router flip-flops. They were false mismatches caused by unreachable arbiter-priority states, not a logic error. The fix (`add instance constraints 0 ...`, 2,248 golden-side and 139 revised-side, generated by `tools/lec_priority_reach.py`) is in `scripts/lec_cardinal_cmp.do`. The constraints are validated by simulation, not proven by Conformal (see Known Limitations).
- **Fault injection (`lec/cardinal_cmp.syn_err.v`, `lec/lec_report2.txt`):** an inverter inserted on `node0_memEn` is reported as non-equivalent, showing the check is sensitive.

<p align="center">
  <img src="images/LEC Result.png" alt="LEC Result" width="1300"/>
  <br/>
  <em>Figure 2. LEC results</em>
</p>

### Place & Route and Physical Verification (Cadence Innovus)

| Metric | Post-Route P&R Result | Notes |
| :--- | :--- | :--- |
| **P&R Clock Period** | $75.0\text{ ns}$ ($13.33\text{ MHz}$) | Accounts for real physical RC interconnect across $12.11\text{ mm}^2$ core |
| **Post-Route Setup WNS / TNS** | **$+26.326\text{ ns}$** / $0.000\text{ ns}$ | 0 violating paths across 58,543 endpoints (56,719 `reg2reg`) |
| **Post-CTS Hold WNS / TNS** | **$+0.081\text{ ns}$** / $0.000\text{ ns}$ | 0 hold violations after CTS; post-route hold analysis (`PNR_POSTROUTE_HOLD=1`) was not run |
| **Clock Tree Insertion Delay & Skew** | $1.124\text{ ns}$ avg / **$0.068\text{ ns}$ skew** | Single global `clk` tree with 10,725 clock buffers ($29,973.25\ \mu\text{m}^2$) |
| **Total Chip (Die) Area** | **$12,387,300.283\ \mu\text{m}^2$** ($12.39\text{ mm}^2$) | Aspect ratio 1.0, $20\ \mu\text{m}$ core-to-die margins, 1,408 rows |
| **Total Core Area** | **$12,105,387.008\ \mu\text{m}^2$** ($12.11\text{ mm}^2$) | $60.0\%$ target utilization / **$57.555\%$** final core density |
| **Post-Route Cell / Gate Count** | **$2,996,847\text{ cells}$** ($2,474,325\text{ gates}$) | $6,967,204.804\ \mu\text{m}^2$ standard-cell area ($-13.52\%$ vs. DC; mostly liberty-vs-LEF area definition, see note below) |
| **Total Routed Wire Length** | **$55,715,053.79\ \mu\text{m}$** ($\approx 55.72\text{ m}$) | 3,034,256 total nets across `metal1`–`metal10` ($18.36\ \mu\text{m}$/net) |
| **Routing Overflow** | **$0.00\%\text{ H}$ / $0.00\%\text{ V}$** | Clean global & detailed routing (`routeDesign -globalDetail`) |
| **Post-Route Total Power ($1.1\text{ V}$)** | **$329.7769\text{ mW}$** | $143.46\text{ mW}$ internal, $159.95\text{ mW}$ switching, $26.37\text{ mW}$ leakage |
| **Geometry DRC (`verify_drc`)** | **0 Violations** | Clean across all 10 metal and via layers |
| **Connectivity (`verifyConnectivity`)** | **No open or short errors** | Only two informational dangling-wire notices (IMPVFC-94) |

**Area note.** The 13.5% area drop versus DC is mostly a different area definition for the same cells (liberty 7,775,389 µm² vs. LEF 6,967,205 µm², measured on the routed netlist), about 10 points; the remaining 3.5 points are not explained. The post-route SDF simulation (`make test_pnr`) was skipped to avoid the ~1 GB layout SDF.

<p align="center">
  <img src="images/Final Design — Routing View.png" alt="Final Layout" width="1000"/>
  <br/>
  <em>Figure 3. Final Layout</em>
</p>

<p align="center">
  <img src="images/CTS Stage — Routing , Clock Tree View.png" alt="Clock Tree" width="1000"/>
  <br/>
  <em>Figure 4. Clock Tree</em>
</p>

<p align="center">
  <img src="images/Post-Route Timing, DRC and Connectivity.png" alt="Post-Route Timing, DRC and Connectivity" width="1200"/>
  <br/>
  <em>Figure 5. Post-Route Timing, DRC and Connectivity</em>
</p>

---

## Arbiter Comparison Study

`arbiter_study/` answers the presentation question of whether the priority-skip arbiter in `router_output_ctrl.v` beats the alternatives. Three variants differ only in arbitration logic: a naive scanning round-robin (pointer moves every cycle), a fixed-priority arbiter, and a textbook work-conserving round-robin. They are compared by a unit-level testbench (nine load patterns), full-chip regression, and Design Compiler synthesis. Rerun with `bash arbiter_study/run_all.sh`; results are in `arbiter_study/results/summary.txt`.

| Arbiter | Lost cycles (10% single input) | Starvation under saturation | `test_r2f_comm` cycles | Output-controller area |
| :--- | :--- | :--- | :--- | :--- |
| Ours (priority skip) | 0 | None (1000/1000/1000/1000/999 grants) | 649 | 3,707.9 µm² |
| Naive scan RR | 5,428 | None, but throughput drops at 30% load | 999 | 3,501.4 µm² |
| Fixed priority | 0 | Yes (PE port gets all 4,999 grants) | 679 | 3,465.3 µm² |
| Textbook RR | 0 | None | 649 | 3,702.3 µm² |

Mine matches textbook round-robin in every test, so no advantage over it is claimed. Unit-test traffic is synthetic, and only the all-to-all test loads the network heavily.

<p align="center">
  <img src="images/Unit-Level Comparison.png" alt="Unit-Level Comparison" width="1000"/>
  <br/>
  <em>Figure 6. Unit-Level Comparison</em>
</p>

<p align="center">
  <img src="images/Full-Chip Regression and Hardware Cost.png" alt="Full-Chip Regression and Hardware Cost" width="1000"/>
  <br/>
  <em>Figure 7. Full-Chip Regression and Hardware Cost</em>
</p>

---

## Known Limitations & Future Work

- Rerun P&R at a tighter clock (about 50 ns or less) with `PNR_OPT_PRECTS=1`; the +26.3 ns post-route slack suggests 75 ns is relaxed.
- Run post-route hold analysis and the post-route SDF simulation.
- Prove the LEC reachability constraints formally; check the ALU separately at higher effort to reduce the 1,127 aborts.
- Pipeline or multi-cycle the divider and square root (the synthesis critical path); try `PNR_UTIL=0.70` for area, and VCD/SAIF-based power analysis instead of the 0.20 default activity.
- Produce post-synthesis SDF logs for `test_r2g_addrmap`, `test_r2h_blocking` and `test_r2i_tight`.

---

## Authors & Acknowledgments

- **Course**: *EE577B - VLSI System Design, University of Southern California (USC)* 
- **Author**: [Kevelyn Lin](https://github.com/WanYing1224)
