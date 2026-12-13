
# Design and Verification of an FSM-Based Traffic Light Controller Using Verilog HDL

## 1. Project Overview

This project presents the design and verification of a Finite State Machine (FSM)-based traffic light controller using Verilog HDL.

The controller manages traffic at a two-road intersection:

- North-South (NS)
- East-West (EW)

It uses a six-state Moore FSM to control the traffic lights in a predefined sequence. A timer/counter determines how long each traffic light remains active.

The design was simulated and functionally verified using Icarus Verilog. RTL synthesis and Nangate45 standard-cell technology mapping were performed using Yosys. Static timing analysis was performed using OpenSTA.

## 2. Project Features

- Six-state Moore Finite State Machine.
- Independent North-South and East-West traffic signals.
- Parameterized green, yellow, and all-red durations.
- Timer-based automatic state transitions.
- Asynchronous active-high reset.
- Prevention of conflicting green signals.
- Functional verification using a Verilog testbench.
- Waveform analysis using GTKWave.
- RTL synthesis using Yosys.
- Nangate45 standard-cell technology mapping.
- Static timing analysis using OpenSTA.

## 3. FSM Architecture Block Diagram

The controller consists of four main functional blocks:

1. State Register: Stores the current FSM state.
2. Timer/Counter: Controls the duration of each state.
3. Next State Logic: Determines the next state based on the current state and timer.
4. Output Logic: Generates the traffic light signals according to the current state.

### Architecture Diagram

```mermaid
flowchart TD
    CLK(["Clock"])
    RST(["Reset"])

    subgraph FSM["TRAFFIC LIGHT CONTROLLER"]
        direction TB

        SR["State Register<br/>Stores Current State"]
        TC["Timer / Counter<br/>Controls State Duration"]
        NSL["Next State Logic<br/>Determines Next State"]
        OL["Output Logic<br/>Moore FSM Decoding"]

        SR --> NSL
        TC --> NSL
        NSL --> SR
        SR --> OL
        SR --> TC
    end

    CLK --> SR
    CLK --> TC
    RST --> SR
    RST --> TC

    OL --> NS["North-South Signals<br/>NS_R, NS_Y, NS_G"]
    OL --> EW["East-West Signals<br/>EW_R, EW_Y, EW_G"]
```

## 4. FSM State Transition Diagram

The controller uses six states to manage the traffic signals.

### State Sequence

```mermaid
flowchart TD
    R(["RESET"]) --> S0

    S0["S0<br/>NS GREEN | EW RED<br/>10 Clock Cycles"]
    S1["S1<br/>NS YELLOW | EW RED<br/>3 Clock Cycles"]
    S2["S2<br/>ALL RED<br/>2 Clock Cycles"]
    S3["S3<br/>NS RED | EW GREEN<br/>10 Clock Cycles"]
    S4["S4<br/>NS RED | EW YELLOW<br/>3 Clock Cycles"]
    S5["S5<br/>ALL RED<br/>2 Clock Cycles"]

    S0 --> S1
    S1 --> S2
    S2 --> S3
    S3 --> S4
    S4 --> S5
    S5 --> S0

    classDef green fill:#dcfce7,stroke:#16a34a,color:#14532d
    classDef yellow fill:#fef9c3,stroke:#ca8a04,color:#713f12
    classDef red fill:#fee2e2,stroke:#dc2626,color:#7f1d1d
    classDef reset fill:#dbeafe,stroke:#2563eb,color:#1e3a8a

    class S0,S3 green
    class S1,S4 yellow
    class S2,S5 red
    class R reset
```

### State Description

| State | North-South | East-West | Duration |
|---|---|---|---|
| S0 | Green | Red | 10 cycles |
| S1 | Yellow | Red | 3 cycles |
| S2 | Red | Red | 2 cycles |
| S3 | Red | Green | 10 cycles |
| S4 | Red | Yellow | 3 cycles |
| S5 | Red | Red | 2 cycles |

The complete sequence is:

`S0 → S1 → S2 → S3 → S4 → S5 → S0`

The sequence repeats continuously after reset is released.

**Note:** These durations are simulation parameters for demonstrating the FSM operation. They are not intended as real-world traffic timing recommendations.

## 5. RTL Design Description

The main design is implemented in:

`rtl/traffic_light_controller.v`

The Verilog module contains:

- Clock and reset inputs.
- Six traffic light outputs.
- Current-state and next-state registers.
- Timer/counter logic.
- State-transition logic.
- Moore output decoding.
- Parameterized state durations.

The controller uses an asynchronous active-high reset. When reset is activated, the FSM returns to S0, where North-South traffic is green and East-West traffic is red.

The state outputs depend on the current state, following the Moore FSM architecture.

## 6. Functional Verification

Functional verification was performed using:

- Icarus Verilog
- VVP simulator
- Verilog testbench

Testbench location:

`testbench/traffic_light_tb.v`

The testbench checks the correct state sequence, signal conditions, and duration of each state.

### Verification Results

| Verification Parameter | Expected Result | Status |
|---|---|---|
| NS Green duration | 10 cycles | PASS |
| NS Yellow duration | 3 cycles | PASS |
| First All-Red duration | 2 cycles | PASS |
| EW Green duration | 10 cycles | PASS |
| EW Yellow duration | 3 cycles | PASS |
| Second All-Red duration | 2 cycles | PASS |
| Conflicting green signals | Not allowed | PASS |
| Return to initial state | Correct | PASS |

**Final simulation result:**

- Total checks: 32
- Total errors: 0
- All tests passed.

## 7. Simulation Waveform Analysis

The simulation waveform was generated using Icarus Verilog and viewed using GTKWave.

The waveform verifies the clock, reset, and six traffic light output signals.

### GTKWave Simulation Result

![GTKWave Traffic Light Simulation](docs/traffic_light_waveform.png)

### Observed Signal Sequence

| Simulation Time | North-South | East-West |
|---|---|---|
| 0–100 ns | Green | Red |
| 100–130 ns | Yellow | Red |
| 130–150 ns | Red | Red |
| 150–250 ns | Red | Green |
| 250–280 ns | Red | Yellow |
| 280–300 ns | Red | Red |
| After 300 ns | Green | Red |

The waveform confirms that the controller follows the expected sequence and does not activate green signals in both directions simultaneously.

## 8. RTL Synthesis

RTL synthesis was performed using Yosys.

The generic synthesis flow converts the RTL design into a gate-level representation.

### Generic Synthesis Results

- Synthesis completed successfully.
- No problems reported by Yosys.
- No latches inferred.
- Generic synthesized design contained 50 cells.

Synthesis script:

`synthesis/traffic_light_synth.ys`

## 9. Nangate45 Technology Mapping

Technology mapping was performed using the Nangate45 standard-cell library.

Yosys detected the FSM and automatically recoded the six states using one-hot encoding during synthesis.

### Technology Mapping Results

| Parameter | Result |
|---|---:|
| FSM states | 6 |
| State encoding after synthesis | One-hot |
| State bits | 6 |
| Standard-cell count | 47 |
| Estimated library cell area | 92.302 |
| Sequential cell area | 53.200 |
| Sequential area percentage | 57.64% |

The estimated area is a synthesis library-cell area estimate, not a measured physical chip area.

Synthesis script:

`synthesis/nangate45_synth.ys`

## 10. Static Timing Analysis

Static timing analysis was performed using OpenSTA with the Nangate45 standard-cell library.

The timing analysis used a 10 ns clock period, corresponding to a target clock frequency of 100 MHz.

### Timing Analysis Results

| Parameter | Result |
|---|---:|
| Clock period | 10 ns |
| Target frequency | 100 MHz |
| Worst maximum slack | +8.38 ns |
| Total negative slack (TNS) | 0.00 ns |
| Reported timing violations | 0 |

The positive worst slack indicates that the analyzed paths met the specified timing constraints.

**Timing limitation:** This is pre-layout timing analysis using an ideal clock and without physical routing parasitics. It does not establish that a fabricated chip will operate at 100 MHz.

STA script:

`timing/run_sta.tcl`

## 11. Tools and Technologies Used

| Tool | Purpose |
|---|---|
| Verilog HDL | RTL design |
| Icarus Verilog | RTL simulation |
| VVP | Simulation execution |
| GTKWave | Waveform visualization |
| Verilator | RTL linting |
| Yosys | RTL synthesis |
| Nangate45 | Standard-cell technology library |
| OpenSTA | Static timing analysis |
| Visual Studio Code | Code editing and project development |
| macOS | Development environment |

## 12. Project Folder Structure

```text
FSM_TRAFFIC_CONTROLLER/
│
├── rtl/
│   └── traffic_light_controller.v
│
├── testbench/
│   └── traffic_light_tb.v
│
├── simulation/
│   ├── run_all_tests.sh
│   ├── run_sim.sh
│   ├── test_results.log
│   ├── traffic_light.vcd
│   └── traffic_light_test.vvp
│
├── synthesis/
│   ├── nangate45_synth.ys
│   ├── nangate45_synthesis.log
│   ├── run_synthesis.sh
│   ├── synthesis.log
│   ├── traffic_light_nangate45.v
│   ├── traffic_light_netlist.v
│   └── traffic_light_synth.ys
│
├── timing/
│   ├── run_sta.tcl
│   ├── sta_report.txt
│   └── traffic_light.sdc
│
├── docs/
│   ├── fsm_architecture.md
│   ├── fsm_state_diagram.md
│   └── traffic_light_waveform.png
│
└── README.md
```

## 13. How to Run the Project

Run these commands from the project root directory.

### Step 1: Run Functional Simulation

```bash
./simulation/run_all_tests.sh
```

### Step 2: View the Simulation Waveform

```bash
gtkwave simulation/traffic_light.vcd
```

### Step 3: Run Verilator Lint

```bash
verilator --lint-only -Wall rtl/traffic_light_controller.v
```

### Step 4: Run Generic RTL Synthesis

```bash
yosys -s synthesis/traffic_light_synth.ys -l synthesis/synthesis.log
```

### Step 5: Run Nangate45 Technology Mapping

```bash
yosys -s synthesis/nangate45_synth.ys -l synthesis/nangate45_synthesis.log
```

### Step 6: Run Static Timing Analysis

```bash
sta -exit timing/run_sta.tcl
```

OpenSTA must be installed and configured, and the library paths in the timing script must be valid on the system.

## 14. Future Scope

The project can be extended with:

- Pedestrian crossing control.
- Emergency vehicle priority.
- Vehicle density-based adaptive timing.
- More complex road intersections.
- FPGA implementation and hardware testing.
- Power and area optimization.

## 15. Conclusion

A six-state Moore FSM-based traffic light controller was designed using Verilog HDL.

The design was functionally verified through simulation, and the waveform results were analyzed using GTKWave. RTL synthesis, Nangate45 technology mapping, and static timing analysis were also completed.

The final functional regression passed all 32 checks with zero errors. The synthesis and timing reports provide additional information about the mapped design and its timing performance.

This project demonstrates the RTL design, simulation, verification, synthesis, and timing-analysis stages of a digital VLSI design workflow.
