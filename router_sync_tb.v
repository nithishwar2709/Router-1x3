module router_sync_tb;

	reg clock, resetn, detect_add, write_enb_reg, read_enb_0, read_enb_1, read_enb_2;
	reg empty_0, empty_1, empty_2, full_0, full_1, full_2;
	reg [1:0] data_in;
	
	wire vld_out_0, vld_out_1, vld_out_2;
	wire [2:0] write_enb;
	wire fifo_full, soft_reset_0, soft_reset_1, soft_reset_2;
	
	router_sync DUT	(.clock(clock), .resetn(resetn), .detect_add(detect_add), .write_enb_reg(write_enb_reg), 
										.read_enb_0(read_enb_0), .read_enb_1(read_enb_1), .read_enb_2(read_enb_2), 
										.empty_0(empty_0), .empty_1(empty_1), .empty_2(empty_2), .full_0(full_0), 
										.full_1(full_1), .full_2(full_2), .data_in(data_in), .vld_out_0(vld_out_0), 
										.vld_out_1(vld_out_1), .vld_out_2(vld_out_2), .write_enb(write_enb), .fifo_full(fifo_full), 
										.soft_reset_0(soft_reset_0), .soft_reset_1(soft_reset_1), .soft_reset_2(soft_reset_2)
									);
									
	always #5 clock = ~clock;
	
	task initialize;
		begin
			resetn = 1'b1;
			{empty_0, empty_1, empty_2} = 3'b111;
			{clock, detect_add, write_enb_reg, read_enb_0, read_enb_1, read_enb_2, full_0, full_1, full_2, data_in} = 0;
		end
	endtask
	
	task reset_dut;
		begin
			@(negedge clock) resetn = 1'b0;
			@(negedge clock) resetn = 1'b1;
		end
	endtask
	
	task detect_address(input address_signal);
		begin
			detect_add = address_signal;
		end
	endtask
	
	task address(input [1:0]rx_address);
		begin
			data_in = rx_address;
		end
	endtask
	
	task empty_status(input e0, e1, e2);
		begin
			empty_0 = e0;
			empty_1 = e1;
			empty_2 = e2;
		end
	endtask
	
	task read_signal(input r0, r1, r2);
		begin 
			{read_enb_0, read_enb_1, read_enb_2} = {r0, r1, r2};
		end 
	endtask 
	
	task write_signal;
		begin
			write_enb_reg = 1'b1;
		end 
	endtask
	
	initial
		begin 
			initialize;
			reset_dut;
			
			@(negedge clock);
			detect_address(1'b1);
			address(2'b10);
			
			@(negedge clock);
			write_signal;
			empty_status(1, 1, 0);
			
			repeat(40)
				@(negedge clock);
				
			read_signal(0, 0, 1);
			
		end
endmodule

/*
initial
		begin
			initialize;
			reset_dut;
			
			@(negedge clock);
			detect_address(1'b1);
			address(2'b10);
			
			@(negedge clock);
			write_signal;
			detect_address(1'b0);
			
			@(negedge clock);
			empty_status(1, 1, 0);
			read_signal(0, 0, 0);
			@(negedge clock);
			
			repeat(20)
				@(negedge clock);
			read_signal(0, 0, 1);
			{full_0, full_1, full_2} = 3'b001;
			
			@(negedge clock);
			@(negedge clock);
			$finish;
			
		end
*/