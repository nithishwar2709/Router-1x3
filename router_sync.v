module router_sync(
	input clock, resetn, detect_add, write_enb_reg, read_enb_0, read_enb_1, read_enb_2,
	input empty_0, empty_1, empty_2, full_0, full_1, full_2,
	input [1:0]data_in,
	output vld_out_0, vld_out_1, vld_out_2,
	output reg [2:0] write_enb,
	output reg fifo_full, soft_reset_0, soft_reset_1, soft_reset_2
	);
	
	reg [1:0] temp;
	reg [4:0] count0, count1, count2;
	wire w1, w2, w3;
	
	/// Generating valid output when FIFO is not empty
	assign vld_out_0 = ~empty_0;
	assign vld_out_1 = ~empty_1;
	assign vld_out_2 = ~empty_2;
	
	assign w1 = (count0 == 5'd29);
	assign w2 = (count1 == 5'd29);
	assign w3 = (count2 == 5'd29);
	
	//fetching address and storing it in a temporary variable
	always @(posedge clock)
		begin
			if(!resetn)
				temp <= 2'b11;
			else if(detect_add)
				temp <= data_in;
		end
		
	//fifo full logic
	always @(*)
		begin
			case(temp)
				2'b00 : fifo_full = full_0;
				2'b01 : fifo_full = full_1;
				2'b10 : fifo_full = full_2;
				default: fifo_full = 0;
			endcase
		end
		
	//write logic using one hot encoding - {001 - fifo 0, 010 - fifo 1, 100 fifo 2}
	always @(*)
		begin
			if(write_enb_reg)
				begin
					case(temp)
						2'b00 : write_enb = 3'b001;
						2'b01 : write_enb = 3'b010;
						2'b10 : write_enb = 3'b100;
						default: write_enb = 3'b000;
					endcase
				end
			else
				write_enb = 3'b000;
		end
	
	//counter logic
	always @(posedge clock)
		begin
			if(!resetn)
				count0 <= 5'd0;
			else if(vld_out_0 == 1'b0)
				count0 <= 5'd0;
			else if(read_enb_0)
				count0 <= 5'd0;
			else if(count0 == 5'd29)
				count0 <= 5'd0;
			else
				count0 <= count0 + 5'd1;
		end
		
	always @(posedge clock)
		begin
			if(!resetn)
				count1 <= 5'd0;
			else if(vld_out_1 == 1'b0)
				count1 <= 5'd0;
			else if(read_enb_1)
				count1 <= 5'd0;
			else if(count1 == 5'd29)
				count1 <= 5'd0;
			else
				count1 <= count1 + 5'd1;
		end
			
	always @(posedge clock)
		begin
			if(!resetn)
				count2 <= 5'd0;
			else if(vld_out_2 == 1'b0)
				count2 <= 5'd0;
			else if(read_enb_2)
				count2 <= 5'd0;
			else if(count2 == 5'd29)
				count2 <= 5'd0;
			else
				count2 <= count2 + 5'd1;
		end
			
	//soft reset logic
	always @(posedge clock)
		begin
			if(!resetn)
				soft_reset_0 <= 1'b0;
			else if(vld_out_0 == 1'b0)
				soft_reset_0 <= 1'b0;
			else if(read_enb_0)
				soft_reset_0 <= 1'b0;
			else if(w1)
				soft_reset_0 <= 1'b1;
			else
				soft_reset_0 <= 1'b0;
		end
	
	always @(posedge clock)
		begin
			if(!resetn)
				soft_reset_1 <= 1'b0;
			else if(vld_out_1 == 1'b0)
				soft_reset_1 <= 1'b0;
			else if(read_enb_1)
				soft_reset_1 <= 1'b0;
			else if(w2)
				soft_reset_1 <= 1'b1;
			else
				soft_reset_1 <= 1'b0;
		end
		
	always @(posedge clock)
		begin
			if(!resetn)
				soft_reset_2 <= 1'b0;
			else if(vld_out_2 == 1'b0)
				soft_reset_2 <= 1'b0;
			else if(read_enb_2)
				soft_reset_2 <= 1'b0;
			else if(w3)
				soft_reset_2 <= 1'b1;
			else
				soft_reset_2 <= 1'b0;
		end
		
endmodule

//soft reset
	/*always @(posedge clock)
		begin	
			if(!resetn)
				begin
					soft_reset_0 <= 1'b0;
				end
			else if(vld_out_0)
				begin 
					if(!read_enb_0)
						begin 
							if(w1) // w1 = (count == 29)
								begin
									soft_reset_0 <= 1'b1;
								end
							else 
								begin	
									soft_reset_0 <= 1'b0;
								end 
						end 
					else 
						soft_reset_0 <= 1'b0;
				end 
			else
				soft_reset_0 <= 1'b0;
		end
		
	always @(posedge clock)
		begin	
			if(!resetn)
				begin
					soft_reset_1 <= 1'b0;
				end
			else if(vld_out_1)
				begin 
					if(!read_enb_1)
						begin 
							if(w2) // w2 = (count == 29)
								begin
									soft_reset_1 <= 1'b1;
								end
							else 
								begin
									soft_reset_1 <= 1'b0;
								end 
						end 
					else 
						soft_reset_1 <= 1'b0;
				end 
			else
				soft_reset_1 <= 1'b0;
		end
		
	always @(posedge clock)
		begin	
			if(!resetn)
				begin
					soft_reset_2 <= 1'b0;
				end
			else if(vld_out_2)
				begin 
					if(!read_enb_2)
						begin 
							if(w3) // w3 = (count == 29)
								begin
									soft_reset_2 <= 1'b1;
								end
							else 
								begin
									soft_reset_2 <= 1'b0;
								end 
						end 
					else 
						soft_reset_2 <= 1'b0;
				end 
			else
				soft_reset_2 <= 1'b0;
		end
endmodule*/
	