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

```
//FIFO 16x9
module router_fifo(
	input clock, resetn, write_enb, soft_reset, read_enb, lfd_state,
	input [7:0] data_in,
	output full, empty,
	output reg [7:0] data_out
	);
	
	integer i;
	reg [8:0] mem [15:0];
	reg [4:0] wr_pointer, rd_pointer;
	reg [6:0] count;
	reg lfd_state_d; 
	
	assign empty = (wr_pointer == rd_pointer);
	assign full  = ((wr_pointer[4] != rd_pointer[4]) && (wr_pointer[3:0] == rd_pointer[3:0]));
	
	//WRITE LOGIC
	always @(posedge clock)
		begin
			if(!resetn)
				begin
					wr_pointer <= 5'b0;
					for(i = 0;i < 16; i = i + 1)
						mem[i] <= 9'b0;
				end
			
			else if(soft_reset)
				begin
					wr_pointer <= 5'b0;
					for(i = 0;i < 16; i = i + 1)
						mem[i] <= 9'b0;
				end
			
			else if(write_enb && !full)
				begin
					{mem[wr_pointer[3:0]][8], mem[wr_pointer[3:0]][7:0]}  <= {lfd_state_d, data_in};
					wr_pointer <= wr_pointer + 1'b1;
				end
		end
		
	//READ LOGIC
	always @(posedge clock)
		begin
			if(!resetn)
				begin
					rd_pointer <= 5'b0;
					data_out <= 8'b0;
			  end
				
			else if(soft_reset)
				begin
					rd_pointer <= 5'b0;
					data_out <= 8'bz;
			  end
			
			else if(count == 0 && data_out != 0)
				begin
					rd_pointer <= 5'b0;
					data_out <= 8'bz;
				end
			
			else if(read_enb && !empty)
				begin
					data_out <= mem[rd_pointer[3:0]][7:0];
					rd_pointer <= rd_pointer + 1'b1;
				end
		end
	
	//COUNTER LOGIC
	always @(posedge clock)
		begin
			if(!resetn)
				count <= 7'd0;
				
			else if(soft_reset)
				count <= 7'd0;
			
			else if(read_enb && !empty)
				begin
					if(mem[rd_pointer[3:0]][8] == 1'b1)
						count <= {1'b0, mem[rd_pointer[3:0]][7:2]} + 1'b1; // plus one is for parity
					else if(count != 7'd0)
						count <= count - 1'b1;
					else 
						count <= count;
				end
				
			else
				count <= count;
		end
	// delay lfd_state
	always @(posedge clock)
		begin
			if(!resetn)
				lfd_state_d <= 7'd0;
				
			else if(soft_reset)
				lfd_state_d <= 7'd0;
				
			else
				lfd_state_d <= lfd_state;
		end
		
endmodule
				
				
```			

### 4.2 Testbench Implementation

```
module router_fifo_tb;
	reg clock, resetn, write_enb, soft_reset, read_enb, lfd_state;
	reg [7:0] data_in;
	wire full, empty;
	wire [7:0] data_out;
	
	integer i;
	parameter cycle = 10;
	
	reg [7:0] header;
	reg [7:0] payload_data;
	reg [7:0] parity;
	
	reg [5:0] payload_len;
	reg [1:0] addr;
	
	router_fifo DUT(.clock(clock), .resetn(resetn), .write_enb(write_enb), .soft_reset(soft_reset), .read_enb(read_enb), 
										.lfd_state(lfd_state), .data_in(data_in), .full(full), .empty(empty), .data_out(data_out));
	
	task initialize;
		begin
			resetn = 1;
			{clock, write_enb, read_enb, soft_reset, lfd_state, data_in} = 0;
		end
	endtask
	
	task reset_dut;
		begin
			@(negedge clock) resetn = 0;
			@(negedge clock) resetn = 1;
		end
	endtask
	
	task pkt_gen;
		begin
			payload_len = 6'd14;
			addr = 2'b00;
			
			header = {payload_len, addr};
			
			//header
			@(negedge clock);
			
			data_in = header;
			lfd_state = 1;
			write_enb = 1;
			
			//payload
			for(i = 0; i < payload_len; i = i + 1)
				begin
					@(negedge clock);
					
					lfd_state = 0;
					payload_data = {$random} % 256;
					data_in = payload_data;
				end
			
			//parity
			@(negedge clock);
			
			parity = $random;
			data_in = parity;
			
			//stop writing
			@(negedge clock);
			
			write_enb = 0;
			lfd_state = 0;
			
		end
	endtask
	
	always #(cycle/2) clock = ~clock;
	
	//MAIN TEST
	initial 
		begin
			initialize;
			reset_dut;
			
			pkt_gen;
			
			//waiting before reading 
			repeat(2)
				@(negedge clock);
				
			//read_enb = 1;
			read_enb = 1;
			
			//Header + 14 payload + parity = 16
			repeat(16)
				@(negedge clock);
			
			read_enb = 0;
			soft_reset = 1;
			repeat(3)
				@(negedge clock);
				
			$finish;
		end
	
	//monitor
	initial
		begin
			$monitor(
					"TIME = %0t RESET = %b LFD = %b FULL = %b EMPTY = %b DIN = %d DOUT = %d READ = %b WRITE = %b",
					$time, resetn, lfd_state, full, empty, data_in, data_out, read_enb, write_enb
			  );
			
		end
endmodule		

```

### 4.3 Simulation Results

<img width="1917" height="1137" alt="router_fifo" src="https://github.com/user-attachments/assets/75a7f65d-dfb3-496c-8390-0dd69cde0e56" />

## 5. Register Block

The register block temporarily stores the header, internal parity, received parity and the data byte that arrives when the FIFO is full. It generates the output data and performs parity comparison to detect transmission errors.

**Key Signals:** `header`, `int_reg`, `internal_parity`, `packet_parity`, `dout`, `parity_done`, `err`.

### 5.1 RTL Implementation

```
module router_reg(
	input clock, resetn, pkt_valid, fifo_full, lfd_state, ld_state, laf_state, full_state, detect_add, rst_int_reg,
	input [7:0] data_in,
	output reg [7:0] dout,
	output reg parity_done, low_pkt_valid, err
	);
	
	reg [7:0] header, int_reg, internal_parity, packet_parity;
	
	//dout logic
	always @(posedge clock)
		begin 
			if(!resetn)
				dout <= 8'b0;
			else if(detect_add && pkt_valid && (data_in[1:0] != 2'b11))
				dout <= dout;
			else if(lfd_state)
				dout <= header;
			else if(ld_state && !fifo_full)
				dout <= data_in;
			else if(ld_state && fifo_full)
				dout <= dout;
			else if(laf_state)
				dout <= int_reg;
		end
		
	// Header logic
	always @(posedge clock)
		begin
			if(!resetn)
				header <= 8'b0;
			else if(detect_add && pkt_valid && (data_in[1:0] != 2'b11))
				header <= data_in;
		end
		
	//byte that arrived while the fifo was full (payload or parity)
	always @(posedge clock)
		begin
			if(!resetn)
				int_reg <= 8'b0;
			else if(ld_state && fifo_full)
				int_reg <= data_in; // this implies the FIFO Full State from the FSM transition diagram
		end
				
	/*low packet valid, when low_packet_valid is low , then we shall load data , 
			if the low_packet_valid is high we can load parity*/
	always @(posedge clock)
		begin
			if(!resetn)
				low_pkt_valid <= 1'b0;
			else if(rst_int_reg)
				low_pkt_valid <= 1'b0; // load data
			else if(ld_state && !pkt_valid)
				low_pkt_valid <= 1'b1; // load parity
		end
	
	//parity byte has been captured
	always @(posedge clock)
		begin
			if(!resetn)
				parity_done <= 1'b0;
			else if(detect_add)
				parity_done <= 1'b0;
			else if((ld_state && !fifo_full && !pkt_valid) || (laf_state && !low_pkt_valid && !parity_done))
				parity_done <= 1'b1;
		end
		
	
	//internal parity calculation
	always @(posedge clock)
		begin 
			if(!resetn)
				internal_parity <= 8'b0;
			else if(detect_add)
				internal_parity <= 8'b0;
			else if(lfd_state && pkt_valid)
				internal_parity <= internal_parity ^ header;
			else if(pkt_valid && ld_state && !full_state)
				internal_parity <= internal_parity ^ data_in;
		end
		
	//packet_parity calculation
	always @(posedge clock)
		begin 
			if(!resetn)
				packet_parity <= 8'b0;
			else if(detect_add)
				packet_parity <= 8'b0;
			else if(ld_state && !pkt_valid)
				packet_parity <= data_in;
		end
		
	//error flag
	always @(posedge clock)
		begin
			if(!resetn)
				err <= 1'b0;
			else if(parity_done)
				err <= (internal_parity != packet_parity);
			else
				err <= 1'b0;
		end
		
endmodule

```

### 5.2 Testbench Implementation

```
module router_reg_tb;
	reg clock, resetn, pkt_valid, fifo_full, lfd_state, ld_state, laf_state, full_state, detect_add, rst_int_reg;
	reg [7:0] data_in;
	wire [7:0] dout;
	wire parity_done, low_pkt_valid, err;
	
	integer i; 
	reg [7:0] header, payload_data, parity;
	reg [5:0] payload_len;
	reg [1:0] addr;
	
	router_reg DUT(.clock(clock), .resetn(resetn), .pkt_valid(pkt_valid), .fifo_full(fifo_full), .lfd_state(lfd_state), 
									.ld_state(ld_state), .laf_state(laf_state), .full_state(full_state), .detect_add(detect_add), 
									.rst_int_reg(rst_int_reg), .data_in(data_in), .dout(dout), .parity_done(parity_done), .low_pkt_valid(low_pkt_valid), 
									.err(err)
								);
	
	task initialize;
		begin 
			resetn = 1'b1;
			{clock, pkt_valid, fifo_full, lfd_state, ld_state, laf_state, full_state, detect_add, rst_int_reg, data_in} = 0;
		end 
	endtask
	
	task reset_dut;
		begin 
			@(negedge clock) resetn = 1'b0;
			@(negedge clock) resetn = 1'b1;
		end 
	endtask
	
	task packet_generation;
		begin
			//header
			@(negedge clock)
			payload_len = 6'd13;
			addr = 2'b10; 
			parity = 1'b0;
			detect_add = 1'b1;
			pkt_valid = 1'b1;
			
			header = {payload_len, addr};

			data_in = header;
			parity = parity ^ data_in;
			
			@(negedge clock)
			detect_add = 1'b0;
			lfd_state = 1'b1;
			
			//payload
			for(i = 0; i < payload_len; i = i + 1)
				begin 
					@(negedge clock)
					
					fifo_full = 1'b0;
					lfd_state = 1'b0;
					ld_state = 1'b1;
					payload_data = {$random} % 255;
					data_in = payload_data;
					parity = parity ^ data_in;
				end
			
			//parity
			@(negedge clock)
			pkt_valid = 1'b0;
			ld_state = 1'b1;
			data_in = parity;
			
			@(negedge clock)
			fifo_full = 1'b1;
			data_in = 8'd77;
			laf_state = 1'b1;
			@(negedge clock);
			
		end 
	endtask
	
	task pkt_gen_10;
		begin 
			//header
			@(negedge clock)
			payload_len = 6'd10;
			addr = 2'b01;
			parity = 1'b0;
			
			detect_add = 1'b1;
			pkt_valid = 1'b1;
			
			header = {payload_len, addr};
			
			data_in = header;
			parity = parity ^ data_in;
			
			@(negedge clock)
			lfd_state = 1'b1;
			detect_add = 1'b0;
			
			//payload
			for(i = 0; i < payload_len; i = i + 1)
				begin
					@(negedge clock)
						lfd_state = 1'b0;
						ld_state = 1'b1;
						fifo_full = 1'b0;
						
						payload_data = {$random} % 250;
						data_in = payload_data;
						parity = parity ^ data_in;
				end

			//parity
			@(negedge clock)
			ld_state = 1'b1;
			pkt_valid = 1'b0;
			
			data_in = parity;
			
			//full state
			@(negedge clock)
			fifo_full = 1'b1;
			
			data_in = 8'd27;
			
			
			laf_state = 1'b1;
			@(negedge clock);
		end 
	endtask
	
	always #10 clock = ~clock;
	
	initial 
		begin 
			initialize;
			reset_dut;
			
			packet_generation;
			
			initialize;
			reset_dut;
			pkt_gen_10;
			
		end
endmodule

```

### 5.3 Simulation Results

<img width="1917" height="1140" alt="router_reg" src="https://github.com/user-attachments/assets/ebd454da-cd6b-42d4-b7b9-eacac778f19b" />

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
