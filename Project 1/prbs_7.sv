module prbs_7 (
	input logic clk,
	input logic rst_n,
	input logic enable,
	
	output logic [5:0] symbol_out,
	output logic	   valid_out
);

	logic [6:0] lfsr;
	logic feedback;
	
	assign feedback = lfsr[6] ^ lfsr[5];
	
	always_ff @(posedge clk or negedge rst_n) begin
		if (!rst_n) begin
			lfsr <= 7'b0000001;
		end
		else if (enable) begin
			lfsr <= {lfsr[5:0], feedback};
		end
	end
	
	assign symbol_out = lfsr[5:0];
	assign valid_out = enable;

endmodule
