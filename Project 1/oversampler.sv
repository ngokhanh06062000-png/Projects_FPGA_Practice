module oversampler # (
parameter L = 4, 
parameter WIDTH = 8
)(
	input logic clk,
	input logic rst_n,
	
	input logic signed [WIDTH-1:0] data_in,
	input logic valid_in,
	
	output logic signed [WIDTH-1:0] data_out,
	output logic valid_out
);
	logic [$clog2(L)-1:0] sample_cnt;
	logic signed [WIDTH-1:0] hold_reg;
	logic active;
	
	always_ff @(posedge clk or negedge rst_n) begin
		if(!rst_n) begin
			sample_cnt <= '0;
			hold_reg   <= '0;
			data_out   <= '0;
			valid_out  <= '0;
			active	   <= '0;
		end
		else begin
			if(valid_in) begin	
				hold_reg    <= data_in;
				sample_cnt  <= '0;
				active      <= 1'b1;			end
			else if (sample_cnt == L - 1) begin
				active <= 1'b0;
			end

			if (active) begin
				if (sample_cnt == 0) begin
					data_out <= hold_reg;
				end
				else begin
					data_out <= '0;
				end
				
				sample_cnt <= sample_cnt + 1;
				valid_out  <= 1;
			end
			else begin
				data_out   <= '0;
				valid_out  <= '0;
			end
		end
	end

endmodule