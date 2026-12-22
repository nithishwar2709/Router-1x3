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