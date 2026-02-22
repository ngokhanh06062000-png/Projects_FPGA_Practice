module tb_64qam_mapper;
	logic clk = 0;
	always #5 clk = ~clk; // 100MHz
	
	logic rst_n;
	logic [5:0] symbol;
	logic valid;

	logic signed [7:0] I, Q;
	logic valid_o;
	
	qam64_mapper dut (
		.clk(clk),
		.rst_n(rst_n),
		.symbol_in(symbol),
		.valid_in(valid),
		.I_out(I),
		.Q_out(Q),
		.valid_out(valid_o)	
	);
	
	initial begin
		rst_n = 0;
		valid = 0;
		#20;
		rst_n = 1;
	
		repeat (64) begin
			@(posedge clk);
			symbol = $urandom_range(0,63);
			valid = 1;
		end
		
		#100
		$finish;
	end	

endmodule

