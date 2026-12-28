# Single-Port SRAM Design and Verification

A synchronous-write, asynchronous-read Single-Port SRAM design implemented using SystemVerilog and verified through a self-checking testbench.

## 1. Project Overview

This project implements and verifies a **16 × 8-bit Single-Port Static Random-Access Memory (SRAM)** using SystemVerilog.

The memory contains 16 addressable locations, with each location storing 8 bits of data. A 4-bit address bus selects the memory location.

The design uses a single control signal, `WE` (Write Enable), to select between read and write operations.

- `WE = 1`: Write operation.
- `WE = 0`: Read operation.

The design supports synchronous write operations triggered by the positive edge of the clock and asynchronous read operations, where the output responds to address changes without waiting for a clock edge.

The project also includes a self-checking testbench to verify memory functionality, data integrity, address selection, reset behavior, and read/write operations.

## 2. Design Specifications

| Parameter | Description |
|---|---|
| Memory Type | Single-Port SRAM |
| Memory Depth | 16 locations |
| Data Width | 8 bits |
| Total Capacity | 128 bits (16 × 8) |
| Address Width | 4 bits |
| Clock | Single clock |
| Write Operation | Synchronous |
| Read Operation | Asynchronous |
| Write Control | WE = 1 |
| Read Control | WE = 0 |
| Reset | Active-high |
| HDL | SystemVerilog |

## 3. Memory Architecture

The SRAM consists of 16 memory locations, each capable of storing an 8-bit data word.

The 4-bit address input selects one of these 16 locations.

**Memory organization:**

| Address | Memory Location |
|---|---|
| 0000 | MEM[0] |
| 0001 | MEM[1] |
| 0010 | MEM[2] |
| 0011 | MEM[3] |
| 0100 | MEM[4] |
| 0101 | MEM[5] |
| 0110 | MEM[6] |
| 0111 | MEM[7] |
| 1000 | MEM[8] |
| 1001 | MEM[9] |
| 1010 | MEM[10] |
| 1011 | MEM[11] |
| 1100 | MEM[12] |
| 1101 | MEM[13] |
| 1110 | MEM[14] |
| 1111 | MEM[15] |

Each memory location stores one byte of data.

## 4. Interface Description

| Signal | Direction | Width | Description |
|---|---|---:|---|
| `clk` | Input | 1 bit | Clock signal |
| `rst` | Input | 1 bit | Active-high reset |
| `we` | Input | 1 bit | Read/write control |
| `addr` | Input | 4 bits | Memory address |
| `din` | Input | 8 bits | Input data |
| `dout` | Output | 8 bits | Output data |

### Read/Write Control Logic

The `WE` signal determines the memory operation.

| WE | Operation | Description |
|---|---|---|
| 1 | WRITE | Input data is stored at the selected address on the positive clock edge. |
| 0 | READ | Data from the selected address appears at the output asynchronously. |

There is no chip-select signal in this implementation.

## 5. Functional Operation

### 5.1 Write Operation

When `WE` is high and reset is inactive, the SRAM performs a write operation.

The input data (`DIN`) is stored at the selected memory address on the rising edge of the clock.

**Example:**

- Address = `4'h2`
- WE = `1`
- DIN = `8'hA5`

At the positive clock edge:

`MEM[2] = 8'hA5`

During write mode, `DOUT` is forced to `8'h00`.

### 5.2 Read Operation

When `WE` is low and reset is inactive, the SRAM performs an asynchronous read operation.

The data stored at the selected address is directly reflected at `DOUT`.

**Example:**

- Address = `4'h2`
- WE = `0`
- Previously stored data = `8'hA5`

Expected output:

`DOUT = 8'hA5`

The read operation does not require a positive clock edge. Changing the address while in read mode updates the output accordingly.

### 5.3 Reset Operation

The design uses an active-high reset signal.

When `RST = 1`:

- New write operations are blocked.
- `DOUT` is forced to `8'h00`.
- Previously stored memory contents are retained.

**Important:** Reset does not clear the internal memory array. It disables the output and prevents writes while asserted.

## 6. RTL Design Implementation

The RTL design uses:

- An unpacked memory array to represent 16 memory locations.
- `always_ff` for positive-edge-triggered synchronous writes.
- `always_comb` for asynchronous read logic.
- Conditional logic to control read, write, and reset behavior.

This separation makes the difference between synchronous write and asynchronous read explicit.

## 7. Verification Methodology

A self-checking SystemVerilog testbench is used to validate the SRAM functionality.

The testbench instantiates the SRAM module, generates the clock, applies input stimulus, maintains a reference memory model, and compares the DUT output against expected values.

### Verification Features

- Clock generation.
- Reset testing.
- Reference memory model.
- Directed read and write tests.
- Address selection verification.
- Data integrity checking.
- Memory overwrite verification.
- Reset retention verification.
- Randomized read/write operations.
- Final memory verification across all 16 addresses.
- PASS/FAIL reporting.

### Test Scenarios

| Test | Verification Objective |
|---|---|
| Reset Test | Verify output is disabled during reset. |
| Memory Initialization | Store known data in all 16 locations. |
| Single Write/Read | Verify a basic write followed by a read. |
| Multiple Writes/Reads | Verify different addresses store independent data. |
| Address Overwrite | Verify new data replaces previously stored data. |
| Data Isolation | Verify writing one location does not affect another. |
| Reset Write Protection | Verify writes are blocked during reset. |
| Memory Retention | Verify stored data remains after reset. |
| Randomized Testing | Exercise different addresses and data patterns. |
| Final Memory Verification | Read and compare all 16 memory locations. |

## 8. Simulation and Waveform Verification

The project was simulated using **EDA Playground with Verilator 5.044**.

The waveform is used to observe the relationship between the clock, reset, write enable, address, input data, and output data.

### Waveform Signals

The following signals are monitored:

- `clk`
- `rst`
- `we`
- `addr`
- `din`
- `dout`

### Expected Waveform Behavior

**Write Mode:**

When `WE = 1`, the input data is stored at the selected address on the positive edge of the clock.

**Read Mode:**

When `WE = 0`, the stored data appears at `DOUT` asynchronously.

**Address Selection:**

Changing `ADDR` during read mode selects a different memory location, and `DOUT` updates to reflect the selected location.

### Waveform Evidence

The waveform screenshot below demonstrates the SRAM read/write behavior.

![SRAM Waveform](docs/waveform.png)

## 9. Simulation Log

The simulation transcript is included in the repository as `sram_log.txt`.

It contains the testbench execution messages, including:

- Write and read operation details.
- Expected and actual data comparisons.
- PASS/FAIL messages.
- Final verification summary.

Refer to the simulation log for the recorded execution results.

## 10. Tools and Technologies

| Tool / Technology | Purpose |
|---|---|
| SystemVerilog | RTL design and testbench development |
| EDA Playground | Online simulation environment |
| Verilator 5.044 | HDL simulation |
| GTKWave / Waveform Viewer | Signal waveform inspection |
| Git | Version control |
| GitHub | Project hosting and documentation |

## 12. Key Learning Outcomes

Through this project, the following concepts were implemented and explored:

- Single-port SRAM architecture.
- Memory array declaration and indexing.
- Synchronous write logic.
- Asynchronous read logic.
- Clock-edge-triggered operations.
- Reset and memory-retention behavior.
- Self-checking testbench development.
- Reference memory modeling.
- Directed and randomized verification.
- Waveform-based functional debugging.

## 13. Future Improvements

Possible extensions to this project include:

- Configurable memory depth and data width.
- Parameterized SRAM architecture.
- Byte-enable support.
- Registered read output.
- Additional assertions and functional coverage.
- More extensive constrained-random verification.
- UVM-based verification environment.

## 14. Conclusion

This project demonstrates the RTL implementation and functional verification of a 16 × 8-bit Single-Port SRAM.

It provides practical experience with memory modeling, synchronous write operations, asynchronous read behavior, reset handling, and self-checking verification.

The project also establishes a foundation for exploring more advanced memory architectures and structured verification methodologies.

---

**Author:** Nathish Rathod  
**Domain:** VLSI | RTL Design | Functional Verification  
**HDL:** SystemVerilog  
**Simulation:** EDA Playground – Verilator 5.044
