module router_top(
	input clock, resetn, read_enb_0, read_enb_1, read_enb_2, pkt_valid,
	input [7:0] data_in,
	output [7:0] data_out_0, data_out_1, data_out_2,
	output valid_out_0, valid_out_1, valid_out_2, error, busy
	);
	
	wire [2:0] write_enb;
	wire [7:0] dout;
	
	router_fsm FSM( clock, resetn, pkt_valid, fifo_full, empty_0, empty_1, empty_2,
										parity_done, soft_reset_2, soft_reset_1, soft_reset_0, low_pkt_valid,data_in,
										busy, detect_add, ld_state, lfd_state, laf_state, full_state, write_enb_reg, rst_int_reg
								);
								
	router_reg REG(	clock, resetn, pkt_valid, fifo_full, lfd_state, ld_state, laf_state, full_state, detect_add, rst_int_reg, data_in,
										dout, parity_done, low_pkt_valid, error
								);
								
	router_sync SYNC( clock, resetn, detect_add, write_enb_reg, read_enb_0, read_enb_1, read_enb_2, empty_0, empty_1, empty_2, full_0, full_1, full_2, data_in,
											valid_out_0, valid_out_1, valid_out_2,	write_enb,	fifo_full, soft_reset_0, soft_reset_1, soft_reset_2
									);
									
	router_fifo FIFO_0( clock, resetn, write_enb[0], soft_reset_0, read_enb_0, lfd_state, dout,
												full_0, empty_0, data_out_0
										);
										
	router_fifo FIFO_1( clock, resetn, write_enb[1], soft_reset_1, read_enb_1, lfd_state, dout,
												full_1, empty_1, data_out_1
										);
	
	router_fifo FIFO_2( clock, resetn, write_enb[2], soft_reset_2, read_enb_2, lfd_state, dout,
												full_2, empty_2, data_out_2
										);
										
endmodule