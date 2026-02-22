module qam64_mapper (
	input logic 		clk,
	input logic     	rst_n,
	input logic [5:0]	symbol_in,
	input logic 		valid_in,

	output logic signed [7:0] I_out,
	output logic signed [7:0] Q_out,
	output logic 		  valid_out
);

	logic signed [7:0] I_level, Q_level;

	function automatic signed [7:0] map_3bit(input logic [2:0] bits);
		case (bits)
			3'b000:  map_3bit = -8'sd7;
			3'b001:  map_3bit = -8'sd5;
			3'b010:  map_3bit = -8'sd3;
			3'b011:  map_3bit = -8'sd1;
			3'b100:  map_3bit =  8'sd1;
			3'b101:  map_3bit =  8'sd3;
			3'b110:  map_3bit =  8'sd5;
			3'b111:  map_3bit =  8'sd7;
			default: map_3bit =  8'sd0;
		endcase
	endfunction

	always_comb begin
		I_level = map_3bit(symbol_in[2:0]);
		Q_level = map_3bit(symbol_in[5:3]);
	end	

	always_ff @(posedge clk or negedge rst_n) begin
		if (!rst_n) begin
			I_out     <= '0;
			Q_out 	  <= '0;
			valid_out <= '0;
		end
		else begin
			I_out     <= I_level;
			Q_out     <= Q_level;
			valid_out <= valid_in;
		end 
	end	

endmodule