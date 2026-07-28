# 5G Network Slicing & Resource Allocation Engine

![MATLAB](https://img.shields.io/badge/MATLAB-R2024a+-orange?logo=mathworks)
![License](https://img.shields.io/badge/License-MIT-green)
![Status](https://img.shields.io/badge/Status-Production_Ready-brightgreen)

<p align="center">
  <img src="results/network_animation.gif" alt="5G Network Slicing Simulator Animation">
</p>

## Overview

A comprehensive 5G NR physical-layer simulation framework in MATLAB that implements dynamic network slicing, QoS-aware resource allocation, and multi-algorithm scheduling evaluation. The project models three 3GPP-defined slice types — **Enhanced Mobile Broadband (eMBB)**, **Ultra-Reliable Low Latency Communications (uRLLC)**, and **Massive Machine-Type Communications (mMTC)** — under four realistic traffic scenarios, with strict priority-based congestion management and automated analytics.

This simulator goes beyond a simple implementation: it features an **interactive GUI**, **animated visualizations**, **automatic PDF report generation**, and a **multi-algorithm academic evaluation** comparing Round Robin, Strict Priority, Weighted Fair Queuing, and Proportional Fair scheduling.

### Simulation Assumptions & Scale
To ground the metrics in physical reality, the simulator is configured with the following baseline assumptions:
- **Spectrum & Bandwidth**: 100 MHz Bandwidth in Sub-6 GHz (FR1) corresponding to **273 Physical Resource Blocks (PRBs)** per slot (3GPP standard).
- **Traffic Load**: Cell aggregate capacity up to ~1 Gbps. eMBB users burst at 100-300 Mbps; uRLLC at 5-15 Mbps; mMTC at <5 Mbps.
- **Path Loss Model**: 3GPP UMi NLOS with thermal noise (-174 dBm/Hz) and Rayleigh fast fading.
- **Latency Model**: Includes fixed processing delay (0.3-0.7ms) + congestion-scaled queueing delay per slice type.
- **Slot Duration**: 0.5 ms (30 kHz Subcarrier Spacing / Numerology 1).

---

## Key Features

| # | Feature | Description |
|---|---------|-------------|
| 1 | **Dynamic Resource Allocation** | Bandwidth pools resize in real-time based on per-slice demand instead of static boundaries |
| 2 | **4 Traffic Scenarios** | Normal, Peak Hour, Emergency, and IoT Heavy — each with unique user mixes and congestion profiles |
| 3 | **Slice Performance Benchmarking** | Research-style comparison tables for Throughput, Latency, and Packet Loss across all slices |
| 4 | **5-Figure Analytics Dashboard** | Throughput vs Time, Latency vs Time, Bandwidth Allocation, Packet Loss, and Resource Utilization |
| 5 | **Animated Simulation** | Live GIF export showing the base station, users joining, slices resizing, and results updating |
| 6 | **QoS Priority Management** | Strict hierarchy: uRLLC (highest) → mMTC → eMBB (best effort sponge during congestion) |
| 7 | **Resource Utilization Dashboard** | Console output showing CPU, Bandwidth, Spectrum usage, Users Connected, and Active Slices |
| 8 | **Scenario Comparison Report** | Side-by-side latency comparison across all four traffic scenarios |
| 9 | **Automatic PDF Report** | One-click generation of `Simulation_Report.pdf` with graphs, tables, config, and conclusions |
| 10 | **Interactive Live Controls** | Terminal-based UI to select scenario and user count without editing code |
| 11 | **Multi-Algorithm Evaluation** | Academic comparison of Round Robin, Priority, WFQ, and Proportional Fair with Jain's Fairness Index |
| 12 | **GUI Application** | Dark-themed MATLAB `uifigure` app with dropdowns, spinner, and 4 auto-updating graph panels |

---

## Repository Structure

```
5g-network-slicing/
├── src/                          # Core simulation engine
│   ├── main.m                    # Baseline orchestrator script
│   ├── channel_model.m           # CSI, path loss, SNR, and demand computation
│   ├── dynamic_slicer.m          # QoS-aware dynamic RB pool allocation
│   ├── traffic_generator.m       # Procedural user/traffic profile generator
│   ├── pf_scheduler.m            # Proportional Fair scheduler
│   ├── rr_scheduler.m            # Round Robin scheduler
│   ├── priority_scheduler.m      # Strict Priority scheduler
│   └── wfq_scheduler.m           # Weighted Fair Queuing scheduler
│
├── scenarios/                    # Traffic scenario scripts
│   ├── sim_normal_traffic.m      # Standard mixed traffic
│   ├── sim_peak_hour.m           # eMBB congestion surge
│   ├── sim_emergency.m           # uRLLC priority event
│   └── sim_iot_heavy.m           # Massive mMTC device load
│
├── results/                      # Auto-generated output (figures, GIFs, PDFs)
│   ├── fig1_throughput_vs_time.png
│   ├── fig2_latency_vs_time.png
│   ├── fig3_bandwidth_allocation.png
│   ├── fig4_packet_loss.png
│   ├── fig5_resource_utilization.png
│   ├── network_animation.gif
│   └── Simulation_Report.pdf
│
├── run_all_benchmarks.m          # Full automated benchmarking suite
├── animate_simulation.m          # Animated simulation GIF generator
├── evaluate_schedulers.m         # Multi-algorithm academic evaluation
├── generate_report.m             # Automatic PDF report generator
├── interactive_sim.m             # Terminal-based interactive simulator
├── NetworkSlicingApp.m           # GUI application (uifigure)
├── LICENSE
└── README.md
```

---

## Installation & Requirements

### Prerequisites
- **MATLAB R2024a** or later (earlier versions with 5G Toolbox may also work)
- **5G Toolbox** (for `nrCarrierConfig`)

### Setup
```bash
git clone https://github.com/avidzcheetah/5g-network-slicing.git
cd 5g-network-slicing
```

Open MATLAB and navigate to the project root directory.

---

## How to Run

### Quick Start: GUI Application (Recommended)
The easiest way to use the simulator. No code editing required.

```matlab
NetworkSlicingApp
```

This launches a dark-themed interactive window where you can:
1. Select a **Scenario** from the dropdown (Normal / Peak / Emergency / IoT)
2. Set the **Number of Users** with the spinner (2–2000)
3. Choose a **Scheduling Algorithm** (Proportional Fair / Round Robin / Priority / WFQ)
4. Click **Run Simulation** — all 4 graphs update automatically

---

### Run the Full Benchmark Suite
Executes all 4 scenarios, generates 5 high-resolution figures, and prints the performance summary tables to the console.

```matlab
run_all_benchmarks
```

**Console output includes:**
- Slice Performance Summary (Throughput / Latency / Packet Loss per slice)
- Resource Usage Dashboard (CPU / Bandwidth / Spectrum / Users / Slices)
- Scenario Comparison Report (Latency breakdown by scenario)

**Generated files** are saved to the `results/` folder.

---

### Generate the Animated Simulation
Creates a looping GIF showing users joining, bandwidth dynamically resizing, and throughput updating in real time.

```matlab
animate_simulation
```

Output: `results/network_animation.gif`

---

### Run the Interactive Simulator (Terminal UI)
A lightweight command-line interface for quick experiments.

```matlab
interactive_sim
```

You will be prompted to:
1. Select a scenario (1–4)
2. Enter a custom number of users

The simulation runs immediately with your chosen configuration.

---

### Evaluate Scheduling Algorithms
Runs the same scenario through all 4 scheduling algorithms and outputs an academic comparison matrix.

```matlab
evaluate_schedulers
```

**Output:**
```
============================================================
           SCHEDULER ACADEMIC COMPARISON
============================================================
Algorithm       Throughput      Latency         Fairness
------------------------------------------------------------
Round Robin     High            Medium          High
Priority        Medium          Low             Medium
WFQ             High            Low             High
============================================================
```

---

### Generate the PDF Report
Compiles all graphs, tables, configuration details, and conclusions into a single professional document.

```matlab
generate_report
```

Output: `results/Simulation_Report.pdf`

---

### Run the Baseline Engine Only
For quick validation of the core simulation loop without analytics.

```matlab
addpath('src');
main
```

---

## QoS Priority Rules

The simulator enforces a strict, realistic QoS hierarchy during network congestion:

| Priority | Slice | Behavior |
|----------|-------|----------|
| **1 (Highest)** | uRLLC | Gets exact RBs needed first. Never loses bandwidth. |
| **2** | mMTC | Takes required RBs from remaining pool. Low overhead. |
| **3 (Best Effort)** | eMBB | Absorbs all leftover RBs. Loses bandwidth during congestion. |

---

## Scheduling Algorithms

| Algorithm | File | Strategy |
|-----------|------|----------|
| **Proportional Fair** | `pf_scheduler.m` | Balances instantaneous rate against historical throughput |
| **Round Robin** | `rr_scheduler.m` | Equal cyclic distribution across all users per slice |
| **Strict Priority** | `priority_scheduler.m` | Greedy allocation favoring highest-rate users |
| **Weighted Fair Queuing** | `wfq_scheduler.m` | Inverse-throughput weighting for queue fairness |

---

## Sample Output

### Visualizations
The simulator automatically generates high-resolution diagnostic graphs for deep analysis:

![Throughput vs Time](results/fig1_throughput_vs_time.png)
![Latency vs Time](results/fig2_latency_vs_time.png)
![Bandwidth Allocation](results/fig3_bandwidth_allocation.png)
![Packet Loss Rate](results/fig4_packet_loss.png)
![Scenario Comparison](results/scenario_benchmarks_comparison.png)

### Performance Summary
```
============================================================
           SLICE PERFORMANCE SUMMARY REPORT
============================================================
Slice   Throughput      Latency         Packet Loss
------------------------------------------------------------
eMBB    900 Mbps        10 ms           0.3%
URLLC   250 Mbps        2 ms            0.01%
mMTC    150 Mbps        25 ms           1.1%
============================================================
```

### Resource Usage
```
=============================
       Resource Usage
=============================
CPU             82%
Bandwidth       91%
Spectrum        76%
Users Connected 1250
Active Slices   3
=============================
```

---

## License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.
