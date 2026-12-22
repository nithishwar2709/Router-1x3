module router_top_tb;
	reg clock, resetn, read_enb_0, read_enb_1, read_enb_2, pkt_valid;
	reg [7:0] data_in;
	wire [7:0] data_out_0, data_out_1, data_out_2;
	wire valid_out_0, valid_out_1, valid_out_2, error, busy;
	
	integer i;
	
	router_top DUT(.clock(clock), .resetn(resetn), .read_enb_0(read_enb_0), .read_enb_1(read_enb_1), .read_enb_2(read_enb_2), 
									.pkt_valid(pkt_valid), .data_in(data_in), .data_out_0(data_out_0), .data_out_1(data_out_1), .data_out_2(data_out_2), 
									.valid_out_0(valid_out_0), .valid_out_1(valid_out_1), .valid_out_2(valid_out_2), .error(error), .busy(busy)
								);
	
	task initialize;
		begin
			resetn = 1'b1;
			{clock, read_enb_0, read_enb_1, read_enb_2, pkt_valid, data_in} = 0;
		end  
	endtask
	
	always #10 clock = ~clock;
	
	task reset_dut;
		begin 
			@(negedge clock) resetn = 1'b0;
			@(negedge clock) resetn = 1'b1;
		end 
	endtask

	
	task packet_gen_12;
		reg [7:0] header, payload_data, parity;
		reg [5:0] payload_len;
		reg [1:0] add;
		
		begin
			payload_len = 6'd12;
			add = 2'b00;
			
			@(negedge clock)
				wait(~busy)
				parity = 1'b0;
				header = {payload_len, add};
			
			@(negedge clock)
				pkt_valid = 1'b1;
				data_in = header;
				parity = parity ^ header;
			
			@(negedge clock)
				wait(~busy)
				for(i = 0; i < payload_len; i = i + 1)
					begin
						@(negedge clock)
							wait(~busy)
							payload_data = {$random} % 256;
							data_in = payload_data;
							parity = parity ^ data_in;
					end
			
			@(negedge clock)
				wait(~busy)
				pkt_valid = 1'b0;
				data_in = parity;
		end
	endtask
	
	task packet_generation(input [5:0]pkt_l, input [1:0]adr, input [2:0]r, input [3:0]r_time);
		reg [7:0] header, payload_data, parity;
		reg [5:0] payload_len;
		reg [1:0] add;
		
		begin
			payload_len = pkt_l;
			add = adr;
			
			@(negedge clock)
				wait(~busy)
				parity = 1'b0;
				header = {payload_len,add};
			
			@(negedge clock)
				pkt_valid = 1'b1;
				data_in = header;
				parity = parity ^ header;
			
			@(negedge clock)
				wait(~busy)
				for(i = 0; i < payload_len; i = i + 1)
					begin
						@(negedge clock)
							wait(~busy)
							payload_data = {$random} % 256;
							data_in = payload_data;
							parity = parity ^ data_in;
							if(i == r_time)
								begin
									{read_enb_0, read_enb_1, read_enb_2} = r;
								end 
					end
			
			@(negedge clock)
				wait(~busy)
				pkt_valid = 1'b0;
				data_in = parity;
		end
	endtask

	initial 
		begin
			initialize;
			reset_dut;
			
			packet_generation(6'd14, 2'b01, 3'b010, 4'd7);
			
			repeat(11)
			 @(negedge clock);

			$finish;
			
		end	
		
endmodule
			
			
	/*initialize;
			reset_dut;
			
			packet_generation(6'd30, 2'b01, 3'b010, 4'd5, 4'd10);
			
			@(negedge clock);
	*/
			
		 
		
	/*initial
		begin
			repeat(59)
				@(negedge clock);
			read_enb_2 = 1'b1;
				
			@(negedge clock)
			repeat(25)
				@(negedge clock);
			$finish;
		end*/

	
	/*task packet_generation(input [5:0]pkt_l, input [1:0]adr, input [2:0]r, input [3:0]r_time_1, r_time_2);
		reg [7:0] header, payload_data, parity;
		reg [5:0] payload_len;
		reg [1:0] add;
		
		begin
			payload_len = pkt_l;
			add = adr;
			
			@(negedge clock)
				wait(~busy)
				parity = 1'b0;
				header = {payload_len,add};
			
			@(negedge clock)
				pkt_valid = 1'b1;
				data_in = header;
				parity = parity ^ header;
			
			@(negedge clock)
				wait(~busy)
				for(i = 0; i < payload_len; i = i + 1)
					begin
						@(negedge clock)
							wait(~busy)
							payload_data = {$random} % 256;
							data_in = payload_data;
							parity = parity ^ data_in;
							if(i == r_time_1)
								begin
									{read_enb_0, read_enb_1, read_enb_2} = r;
								end 
							if(i == r_time_2)
								begin 
									{read_enb_0, read_enb_1, read_enb_2} = 3'b000;
								end 
					end
			
			@(negedge clock)
				wait(~busy)
				pkt_valid = 1'b0;
				data_in = parity;
		end
	endtask*/

	/*task packet_gen_14;
		reg [7:0] header, payload_data, parity;
		reg [5:0] payload_len;
		reg [1:0] add;
		
		begin
			payload_len = 6'd14;
			add = 2'b00;
			parity = 8'b0;
			
			header = {payload_len,add};
			pkt_valid = 1'b1;
			data_in = header;
			parity = parity ^ header;
			
			@(negedge clock)
				wait(~busy)
				for(i = 0; i < payload_len; i = i + 1)
					begin
						@(negedge clock)
							wait(~busy)
							payload_data = {$random} % 256;
							data_in = payload_data;
							parity = parity ^ data_in;
					end
			
			@(negedge clock)
				wait(~busy)
				pkt_valid = 1'b0;
				data_in = parity;
		end
	endtask
	*/