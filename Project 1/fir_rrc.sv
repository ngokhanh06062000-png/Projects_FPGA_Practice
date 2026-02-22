module fir_rrc #(
	parameter TAPS = 33,
	parameter DATA_WIDTH = 16,
	parameter COEFF_WIDTH = 16
)(
	input logic clk,
	input logic rst_n,
	
	input logic signed [DATA_WIDTH-1:0] data_in,
	input logic valid_in,
	
	output logic signed [DATA_WIDTH+COEFF_WIDTH:0] data_out,
	output logic valid_out
);
	
	logic signed [DATA_WIDTH-1:0] shift_reg [0:TAPS-1];

	localparam ACC_WIDTH = DATA_WIDTH + COEFF_WIDTH + $clog2(TAPS);
	logic signed [ACC_WIDTH-1:0] acc;
	
	// Coeff ROM (Load from file)
	logic signed [COEFF_WIDTH-1:0] coeff [0:TAPS-1];
	

	initial $readmemh("rrc_coeff.mem", coeff);
	
	integer i;
	always_ff @(posedge clk or negedge rst_n) begin
		if(!rst_n) begin
			for (i = 0; i < TAPS; i++) begin
				shift_reg[i] <= '0;
			end
		end
		else if (valid_in) begin
			shift_reg[0] <= data_in;
			for (i = 1; i < TAPS; i++) begin
				shift_reg[i] <= shift_reg[i-1];
			end
		end
	end
	
	integer k;
	always_comb begin
		acc = 0;
		for (k = 0; k < TAPS; k++) begin
			acc += shift_reg[k] * coeff[k];
		end
	end
	
	// Register output
	always_ff @(posedge clk or negedge rst_n) begin
		if(!rst_n) begin
			data_out  <= '0;
			valid_out <= '0;
		end
		else begin
			data_out  <= acc;
			valid_out <= valid_in;
		end
	end

endmodule
