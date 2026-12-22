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
			
		
			
		
	/*
	task soft_rst(input sft_rst);
		begin
			@(negedge clock);
			soft_reset = sft_rst;
		end
	endtask
	
	task lfd_st(input lfd);
		begin
			lfd_state = lfd;
		end
	endtask
	
	task write_enable(input wr_en);
		begin
			write_enb = wr_en;
		end
	endtask
	
	task write_data(input [7:0] data);
		begin
			data_in = data;
		end
	endtask
	
	task read_enable(input rd_en);
		begin
			read_enb = rd_en;
		end
	endtask
	*/