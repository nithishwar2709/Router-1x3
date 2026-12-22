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