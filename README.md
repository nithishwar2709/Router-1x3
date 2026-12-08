[readme.md](https://github.com/user-attachments/files/36032599/readme.md)
# Router-1x3
router 1x3 project

# Router 1x3 RTL Design

## 1. Abstract

The Router 1x3 is a digital communication system that receives packets through a single input port and routes them to one of three output channels based on the destination address. The design is implemented using Verilog HDL and verified through individual and integrated testbenches using ModelSim.

## 2. Introduction

A router is a digital communication device that forwards data packets from a source to their intended destination. This project implements a single-input, three-output router using an input register, Finite State Machine (FSM), synchronizer and three FIFO memory blocks.

### 2.1 Packet Format

Each packet consists of three main components:

- **Header:** Contains the 6-bit payload length and 2-bit destination address.
- **Payload:** Contains the actual data being transmitted.
- **Parity:** The final byte used for error detection.

<!-- Insert Packet Format Diagram Here -->

### 2.2 Project Objectives

- Design a 1x3 packet-based router using Verilog HDL.
- Implement three independent 16×9 FIFO buffers for packet storage.
- Perform destination-based packet routing and parity checking.
- Verify individual modules and complete system functionality using ModelSim.

## 3. System Architecture

The router consists of four major functional blocks: Input Register, FIFO, Synchronizer and Finite State Machine. These blocks work together to receive, process, store and forward packets to the selected output channel.

### 3.1 Overall Block Diagram

<!-- Insert Overall Router 1x3 Block Diagram Here -->

### 3.2 Working Principle

1. The input register receives the packet header, payload and parity.
2. The destination address is decoded to select one of the three FIFO buffers.
3. The FSM generates control signals to manage packet reception and FIFO writing.
4. The synchronizer generates FIFO write enables and monitors output availability.
5. The selected FIFO stores the packet and transfers data to its respective output when read enable is activated.

## 4. FIFO Block

The FIFO (First-In First-Out) is a 16-depth, 9-bit memory block used to temporarily store incoming packet data. Three independent FIFOs are implemented to support the three output channels, with an additional flag bit used to identify the header byte.

**Key Signals:** `write_enb`, `read_enb`, `full`, `empty`, `soft_reset`, `data_in`, `data_out`.

### 4.1 RTL Implementation

<!-- Insert FIFO RTL Screenshot Here -->

### 4.2 Testbench Implementation

<!-- Insert FIFO Testbench Screenshot Here -->

### 4.3 Simulation Results

<!-- Insert FIFO ModelSim Simulation Waveform Here -->

## 5. Register Block

The register block temporarily stores the header, internal parity, received parity and the data byte that arrives when the FIFO is full. It generates the output data and performs parity comparison to detect transmission errors.

**Key Signals:** `header`, `int_reg`, `internal_parity`, `packet_parity`, `dout`, `parity_done`, `err`.

### 5.1 RTL Implementation

<!-- Insert Register RTL Screenshot Here -->

### 5.2 Testbench Implementation

<!-- Insert Register Testbench Screenshot Here -->

### 5.3 Simulation Results

<!-- Insert Register ModelSim Simulation Waveform Here -->

## 6. Finite State Machine (FSM)

The FSM controls the packet reception and transmission process through eight states, including address decoding, data loading, parity loading and FIFO full handling. It generates control signals such as `lfd_state`, `ld_state`, `busy` and `write_enb_reg`.

### 6.1 FSM States

| State | Function |
|---|---|
| DECODE_ADDRESS | Decodes destination |
| WAIT_TILL_EMPTY | Waits for FIFO availability |
| LOAD_FIRST_DATA | Loads header |
| LOAD_DATA | Loads payload |
| LOAD_PARITY | Loads parity |
| FIFO_FULL_STATE | Handles FIFO full condition |
| LOAD_AFTER_FULL | Resumes pending data |
| CHECK_PARITY_ERROR | Checks packet completion |

### 6.2 RTL Implementation

<!-- Insert FSM RTL Screenshot Here -->

### 6.3 Testbench Implementation

<!-- Insert FSM Testbench Screenshot Here -->

### 6.4 Simulation Results

<!-- Insert FSM ModelSim Simulation Waveform Here -->

## 7. Synchronizer Block

The synchronizer acts as an interface between the FSM and the three FIFOs, decoding the destination address and generating individual write-enable signals. It also generates valid output signals and activates soft reset when valid data remains unread for 30 clock cycles.

**Key Signals:** `write_enb`, `vld_out_0`, `vld_out_1`, `vld_out_2`, `fifo_full`, `soft_reset_0`, `soft_reset_1`, `soft_reset_2`.

### 7.1 RTL Implementation

<!-- Insert Synchronizer RTL Screenshot Here -->

### 7.2 Testbench Implementation

<!-- Insert Synchronizer Testbench Screenshot Here -->

### 7.3 Simulation Results

<!-- Insert Synchronizer ModelSim Simulation Waveform Here -->

## 8. Top Module and Integration

The top module integrates the FSM, register, synchronizer and three FIFO instances into a complete Router 1x3 architecture. It coordinates packet reception, destination selection, data storage, parity checking and output transmission.

### 8.1 Top-Level Architecture

<!-- Insert Top Module Block Diagram Here -->

### 8.2 RTL Implementation

<!-- Insert Top Module RTL Screenshot Here -->

### 8.3 Testbench Implementation

<!-- Insert Top Module Testbench Screenshot Here -->

### 8.4 Module Interconnection

| Module | Main Responsibility |
|---|---|
| FSM | Control and state transitions |
| Register | Data storage and parity checking |
| Synchronizer | FIFO selection and control |
| FIFO 0 | Output channel 0 storage |
| FIFO 1 | Output channel 1 storage |
| FIFO 2 | Output channel 2 storage |

### 8.5 Input and Output Signals

**Inputs:** `clock`, `resetn`, `pkt_valid`, `data_in`, `read_enb_0`, `read_enb_1`, `read_enb_2`.

**Outputs:** `data_out_0`, `data_out_1`, `data_out_2`, `valid_out_0`, `valid_out_1`, `valid_out_2`, `busy`, `error`.

## 9. Integrated Verification and Simulation Results

### 9.1 Verification Methodology

Each functional block was verified independently using a dedicated Verilog testbench. After individual verification, all modules were integrated and tested using the top-level testbench to validate complete packet transmission.

**Simulation Environment:** ModelSim

**Verification Components:**

- **FIFO:** Packet storage, read/write operations and full/empty conditions.
- **FSM:** State transitions and control signal generation.
- **Register:** Header, payload and parity handling.
- **Synchronizer:** FIFO selection, valid signals and soft reset.
- **Top Module:** Complete packet routing and output verification.

### 9.2 Top-Level Simulation

<!-- Insert Top Module ModelSim Integrated Simulation Waveform Here -->

### 9.3 Observed Simulation Results

The integrated simulation demonstrates the reception of a packet, destination-based FIFO selection and subsequent data retrieval through the corresponding output channel. The waveform also displays the operation of the control signals and packet data flow.

### 9.4 Example Packet Configuration

| Parameter | Value |
|---|---|
| Destination Address | `00` |
| Payload Length | 14 bytes |
| Header | 56 (`8'h38`) |
| Total Packet Size | 16 bytes |
| Selected FIFO | FIFO 0 |

<!-- Insert Enlarged Waveform Showing Packet Transmission and FIFO Output Here -->

## 10. Conclusion

The Router 1x3 RTL design was successfully developed using Verilog HDL with separate FIFO, FSM, register and synchronizer modules. Individual and top-level simulations were performed using ModelSim to examine packet routing, FIFO operations, parity checking and control signal behaviour.

The project provided practical experience in modular RTL design, finite state machine implementation, memory interfacing and digital system verification.

## 11. Tools and Technologies Used

| Tool / Technology | Application |
|---|---|
| Verilog HDL | RTL Design |
| ModelSim | Functional Simulation |
| Testbench | Module Verification |
| Waveform Analysis | Functional Validation |

## 12. References

1. Verilog HDL design and simulation concepts.
2. ModelSim simulation environment and documentation.
3. Digital Design and Finite State Machine concepts.
4. Project RTL source files and individual testbench implementations.
