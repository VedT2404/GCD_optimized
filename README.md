# GCD_Optimized — 8-Bit Stein's Binary GCD Hardware Accelerator (FPGA + ASIC Flow)

Hardware implementation of an 8-bit Greatest Common Divisor (GCD) accelerator using **Stein's (Binary GCD) algorithm**, replacing division and modulo operations with bit-shifts and subtraction. The design has been verified via behavioural simulation in Vivado XSim, implemented on a **Xilinx Artix-7 FPGA (Nexys A7-100T)** at 100 MHz, and taken through physical design in **Synopsys IC Compiler II (ICC2)**.

---

## Architecture & Algorithm

Rather than classical Euclidean division, the core (`St` / `top`) computes `gcd(a, b)` iteratively using shift-and-subtract reductions on unsigned 8-bit operands:

1. **Load:** Captures `a_in` and `b_in` into internal registers `a` and `b`, clearing `shift_count`.
2. **Both Even (`~a[0] && ~b[0]`):** Right-shifts both operands by 1 and increments `shift_count` to track shared factors of 2.
3. **One Even (`~a[0]` or `~b[0]`):** Right-shifts the even operand by 1.
4. **Both Odd:** Subtracts the operands and right-shifts the positive difference by 1 (the difference of two odd numbers is always even).
5. **Termination (`a == b`):** Restores accumulated factors of 2 via `gcd <= a << shift_count` and re-arms `load` for the next input pair.

### Port Interface

| Port | Direction | Width | Description |
| :--- | :--- | :---: | :--- |
| `clk` | Input | 1 | System clock (100 MHz target, 10 ns period) |
| `rst` | Input | 1 | Asynchronous active-high reset |
| `a_in` | Input | 8 | First unsigned 8-bit operand |
| `b_in` | Input | 8 | Second unsigned 8-bit operand |
| `gcd` | Output | 8 | Computed 8-bit GCD output |

### RTL Elaborated Schematic

Elaboration in Vivado yields **56 cells**, **26 I/O ports**, and **171 nets**, with zero inferred latches and a 28-register datapath (`a[7:0]`, `b[7:0]`, `gcd[7:0]`, `shift_count[2:0]`, and `load`).

<img width="1600" height="999" alt="GCD_Schematic" src="https://github.com/user-attachments/assets/d740449b-2474-43ca-a340-a23245807afc" />

---

## Repository Structure

```text
GCD_Optimized/
├── README.md
└── GCD_Optimized.srcs/
    ├── sources_1/new/
    │   ├── St.v       # Core GCD module (with Vivado ILA probe instance)
    │   └── top.v      # Standalone GCD module (ILA disabled for synthesis/impl)
    ├── sim_1/new/
    │   └── tb_St.v    # Directed testbench (100 MHz clock)
    └── constrs_1/new/
        ├── St.xdc     # Clock constraint (Nexys A7-100T, Pin E3, 100 MHz)
        └── top.xdc    # Nexys A7-100T board pinout reference
```

---

## Functional Verification

Simulated in Vivado XSim using `tb_St.v` with a 100 MHz clock (`10 ns` period) across six directed test vectors (200 ns per input pair):

| Test Case | `a_in` | `b_in` | Expected `gcd` | Scenario |
| :---: | :---: | :---: | :---: | :--- |
| 1 | 48 | 18 | 6 | Standard even pair |
| 2 | 40 | 24 | 8 | Common power-of-2 factor (2³) |
| 3 | 21 | 15 | 3 | Both odd |
| 4 | 255 | 255 | 255 | Equal max-value inputs (`8'hFF`) |
| 5 | 100 | 25 | 25 | Exact multiple |
| 6 | 7 | 13 | 1 | Coprime primes (evaluated after 1015 ns) |

<img width="661" height="350" alt="GCD_Waveform" src="https://github.com/user-attachments/assets/30365652-4f28-41bd-b654-4932857111c5" />

> *Waveform note: XSim radix is set to signed decimal in this capture, so the `255` (`8'hFF`) vector at 615–815 ns displays as `-1`.*

On-hardware debug probing is also supported via an instantiated Xilinx Integrated Logic Analyzer (`ila_0`) monitoring `gcd` in `St.v`.

---

## FPGA Implementation Results (Artix-7 XC7A100T)

Implemented in Xilinx Vivado targeting the **Digilent Nexys A7-100T** (`xc7a100t`, 100 MHz clock constraint on pin `E3`).

### Resource Utilization

| Resource | Used | Available | Utilization |
| :--- | :---: | :---: | :---: |
| Slice LUTs (Logic) | 46 | 63,400 | 0.07% |
| LUT as Memory | 0 | 19,000 | 0.00% |
| Slice Registers (Flip-Flops) | 28 | 126,800 | 0.02% |
| Registers as Latches | 0 | 126,800 | 0.00% |
| F7 / F8 Muxes | 0 | 31,700 / 15,850 | 0.00% |
| Unique Control Sets | 4 | 15,850 | 0.03% |

<img width="494" height="212" alt="GCD_optimized_utilization" src="https://github.com/user-attachments/assets/65f2f8f4-39e2-4e8f-96a6-5136e75796ba" />

### Power Analysis (Post-Implementation, Vectorless Estimate)

| Metric | Value | Notes |
| :--- | :--- | :--- |
| **Total On-Chip Power** | **0.108 W** | Typical process, 25.0 °C ambient |
| **Device Static Power** | **0.097 W** | 90% of total |
| **Dynamic Power** | **0.011 W** | 10% of total |
| — Clocks | 0.008 W | 69% of dynamic |
| — Signals | 0.002 W | 14% of dynamic |
| — Logic | 0.001 W | 12% of dynamic |
| — BRAM / I/O | <0.001 W each | 3% / 2% of dynamic |
| **Junction Temperature** | **25.5 °C** | Thermal margin: 59.5 °C (12.9 W), θJA = 4.6 °C/W |

> *Note: Power figures are post-implementation vectorless estimates (`Low` confidence level in Vivado); SAIF-annotated switching activity would refine dynamic power.*

<img width="665" height="323" alt="GCD_optimized_power_report" src="https://github.com/user-attachments/assets/3ee174a0-9176-423d-9a74-e31ff8634dd6" />

---

## ASIC Physical Design (Synopsys IC Compiler II)

The `St` RTL was also taken through an ASIC physical design flow in **Synopsys IC Compiler II (ICC2)**, shown below at the post-Clock Tree Synthesis stage (`St_LIB:St.cts.design`) with standard-cell placement (RVT cells), power/ground grid, signal routing, and perimeter I/O pins.

<img width="2560" height="1600" alt="GCD_GDS2" src="https://github.com/user-attachments/assets/670d145a-da58-47e0-a642-f34ce94d09dd" />

---

## How to Run

1. Open **Xilinx Vivado** and create a project targeting the **Nexys A7-100T (`xc7a100tcsg324-1`)**.
2. Add `GCD_Optimized.srcs/sources_1/new/top.v` (standalone synthesis) or `St.v` (if `ila_0` IP is generated) and set the file type to **SystemVerilog** (the RTL uses `logic` and `always_ff`).
3. Add `GCD_Optimized.srcs/constrs_1/new/St.xdc` for the 100 MHz clock constraint.
4. Add `GCD_Optimized.srcs/sim_1/new/tb_St.v` as the simulation source and run **Behavioral Simulation**.
5. Run **Synthesis → Implementation** to reproduce utilization and power reports.