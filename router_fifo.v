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
				