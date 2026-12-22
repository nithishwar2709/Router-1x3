module router_fsm_tb;
	reg clock, resetn, pkt_valid, fifo_full, fifo_empty_0, fifo_empty_1, fifo_empty_2, parity_done, soft_reset_2, soft_reset_1, soft_reset_0, low_pkt_valid;
	reg [1:0] data_in;
	wire busy, detect_add, ld_state, lfd_state, laf_state, full_state, write_enb_reg, rst_int_reg;
	
	router_fsm DUT (.clock(clock), .resetn(resetn), .pkt_valid(pkt_valid), .fifo_full(fifo_full), 
										.fifo_empty_0(fifo_empty_0), .fifo_empty_1(fifo_empty_1), .fifo_empty_2(fifo_empty_2), 
										.parity_done(parity_done), .soft_reset_2(soft_reset_2), .soft_reset_1(soft_reset_1), 
										.soft_reset_0(soft_reset_0), .low_pkt_valid(low_pkt_valid), .data_in(data_in), .busy(busy), 
										.detect_add(detect_add), .ld_state(ld_state), .lfd_state(lfd_state), .laf_state(laf_state), 
										.full_state(full_state), .write_enb_reg(write_enb_reg), .rst_int_reg(rst_int_reg)
									);
									
	task initialize;
		begin
			resetn = 1'b1;
			{fifo_empty_0, fifo_empty_1, fifo_empty_2} = 3'b111;
			{clock, data_in, pkt_valid, soft_reset_0, fifo_full, soft_reset_1, soft_reset_2, parity_done, low_pkt_valid} = 0;
		end
	endtask
	
	task reset_dut;
		begin
			@(negedge clock) resetn = 1'b0;
			@(negedge clock) resetn = 1'b1;
		end
	endtask
	
	/*based on the fsm state transition diagram ,give appropriate values to the inputs and check whether 
			the transitions are undergoing correctly*/
	
	//Example 1:
	
	//task t1: DA - LFD - LD - LP - CPE - DA;(based on the negedge of clock)
	
	task t1;
		begin
			@(negedge clock) 
			pkt_valid = 1'b1;
			data_in = 2'b00;
			fifo_empty_0 = 1'b1;
			@(negedge clock)
			@(negedge clock)
			fifo_full = 0;
			pkt_valid = 0;
			@(negedge clock)
			@(negedge clock)
			fifo_full = 0;
			@(negedge clock);
		end
	endtask
	
	
	//task t2: DA - LFD - LD - FFS - LAF - LP - CPE - DA;(based on the negedge of clock)
	
	task t2;
		begin
			@(negedge clock) // DA
			pkt_valid = 1'b1;
			data_in = 2'b01;
			fifo_empty_1 = 1'b1;
			@(negedge clock) // LFD
			
			@(negedge clock) // LD
			fifo_full = 1'b1;
			@(negedge clock) // FFS
			fifo_full = 1'b0;
			pkt_valid = 1'b0;
			low_pkt_valid = 1'b1;
			@(negedge clock) // LAF
			parity_done = 1'b0;
			@(negedge clock) // LP
			@(negedge clock) // CPE
			fifo_full = 0;
			@(negedge clock);// DA
		end 
	endtask
	
	//task t3: DA - LFD - LD - FFS - LAF - LD - LP - CPE - DA;(based on the negedge of clock)

	task t3;
		begin
			@(negedge clock)
			pkt_valid = 1'b1;
			data_in = 2'b10;
			fifo_empty_2 = 1'b1;
			@(negedge clock)
			@(negedge clock)
			fifo_full = 1'b1;
			@(negedge clock)
			fifo_full = 1'b0;
			@(negedge clock)
			parity_done = 1'b0;
			low_pkt_valid = 1'b0;
			@(negedge clock)
			fifo_full = 1'b0;
			pkt_valid = 1'b0;
			@(negedge clock)
			@(negedge clock)
			fifo_full = 1'b0;
			@(negedge clock);
		end 
	endtask
	
	//task t4: DA - LFD - LD - LP - CPE - FFS - LAF - DA;(based on the negedge of clock)
	
	task t4;
		begin
			@(negedge clock) // DA
			pkt_valid = 1'b1;
			data_in = 2'b00;
			fifo_empty_0 = 1'b1;
			@(negedge clock) // LFD
			@(negedge clock) // LD
			fifo_full = 1'b0;
			pkt_valid = 1'b0;
			@(negedge clock) // LP
			fifo_full = 1'b1;
			@(negedge clock) // CPE
			fifo_full = 1'b1;
			@(negedge clock) // FFS
			fifo_full = 1'b0;
			
			parity_done = 1'b1;
			@(negedge clock) // LAF
			@(negedge clock); // DA
		end 
	endtask

	always #10 clock = ~clock;
	
	initial 
		begin
			initialize;
			reset_dut;
			
			t1;
			
			initialize;
			reset_dut;
			t2;
			
			initialize;
			reset_dut;
			t3;
			
			initialize;
			reset_dut;
			t4;
			
			#50 $finish;
		end
endmodule

	/*
	task pkt_gen_20;
		begin
			pkt_valid = 1'b1;
			data_in = 2'b10;
			fifo_full = 1'b0;
			{fifo_empty_0, fifo_empty_1, fifo_empty_2} = 3'b111;
			{soft_reset_0, soft_reset_1, soft_reset_2, parity_done, low_pkt_valid} = 0;
			
			@(negedge clock); // lfd
			@(negedge clock); // ld
			fifo_full = 1'b1;
			
			@(negedge clock); // ffs
			fifo_full = 1'b0;
			
			@(negedge clock); // LAF
			pkt_valid = 1'b0;
			low_pkt_valid = 1'b1;
			
			@(negedge clock);
			@(negedge clock);
			fifo_full = 1'b1;
			
			@(negedge clock);
			fifo_full = 1'b0;
			
			@(negedge clock);
			parity_done = 1'b1;
			
			@(negedge clock);
		
		end
	endtask
	*/
	