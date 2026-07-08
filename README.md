# 5G Network Slicing & Resource Allocation Engine

## Overview
This repository contains a 5G NR physical simulation framework in MATLAB, implementing Proportional Fair (PF) scheduling for network slicing. The project evaluates Enhanced Mobile Broadband (eMBB) and Ultra-Reliable Low-Latency Communication (uRLLC) traffic under static boundaries versus stress congestion events. It features a modular, automated architecture that exports real-time throughput and latency analytics.

## Key Features
*   **Proportional Fair Scheduling**: Dynamically allocates Radio Resource Blocks (RBs) based on instantaneous Channel State Information (CSI) and historical throughput.
*   **Network Slicing**: Configured with static allocation boundaries (e.g., 70% eMBB and 30% uRLLC).
*   **Stress Testing Scenarios**:
    *   Nominal Load (`sim_nominal_load.m`)
    *   eMBB Congestion Event (`sim_embb_congestion.m`)
    *   uRLLC Edge-Channel Drop (`sim_urllc_critical.m`)
*   **Automated Analytics & Export**: Generates high-performance diagnostic visualization dashboards for throughput and latency, and automatically exports assets.

## Repository Structure
*   `src/`: Core modular engine components.
    *   `main.m`: Baseline engine orchestrator script.
    *   `channel_model.m`: Simulates CSI, demand, and UE configurations.
    *   `pf_scheduler.m`: Implements the Proportional Fair scheduling metrics algorithm.
    *   `traffic_generator.m`: Instantiates data traffic profiles.
*   `scenarios/`: Simulation stress scripts representing edge conditions and nominal operations.
*   `run_all_benchmarks.m`: The primary automated evaluation suite that executes all scenarios and outputs visual analytics.

## Installation & Requirements
1.  Ensure you have **MATLAB** installed (tested with recent releases supporting 5G Toolbox features like `nrCarrierConfig`).
2.  Clone this repository:
    ```bash
    git clone https://github.com/avidzcheetah/5g-network-slicing.git
    cd 5g-network-slicing
    ```

## Usage
To run the full suite of automated benchmarks and evaluate the network slicing performance under various conditions:

1.  Open MATLAB.
2.  Navigate to the root directory of the repository.
3.  Run the main benchmarking script:
    ```matlab
    run_all_benchmarks
    ```
4.  The system will process the simulation across all scenarios and generate a high-resolution PNG dashboard inside a newly created `results/` folder.

![Scenario Benchmarks Comparison](results/scenario_benchmarks_comparison.png)

To run a baseline orchestration test independently:
```matlab
cd src
main
```
## License
This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
