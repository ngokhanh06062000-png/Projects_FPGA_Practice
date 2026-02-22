`timescale 1ns/1ps

module tb_fir_rrc;

    localparam CLK_PERIOD = 10;
    localparam TAPS = 33;
    localparam DATA_WIDTH = 16;
    localparam COEFF_WIDTH = 16;

    logic clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    logic rst_n;
    logic signed [DATA_WIDTH-1:0] data_in;
    logic valid_in;

    logic signed [DATA_WIDTH+COEFF_WIDTH+$clog2(TAPS)-1:0] data_out;
    logic valid_out;

    fir_rrc #(
        .TAPS(TAPS),
        .DATA_WIDTH(DATA_WIDTH),
        .COEFF_WIDTH(COEFF_WIDTH)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .data_in(data_in),
        .valid_in(valid_in),
        .data_out(data_out),
        .valid_out(valid_out)
    );

    integer file;

    initial begin
        rst_n = 0;
        valid_in = 0;
        data_in = 0;

        file = $fopen("fir_impulse_output.txt","w");

        repeat(5) @(posedge clk);
        rst_n = 1;

        //------------------------------------
        // Impulse input
        //------------------------------------
        @(posedge clk);
        data_in  <= 16'sd16384;   // = 1.0 in Q1.14
        valid_in <= 1;

        @(posedge clk);
        data_in  <= 0;
        valid_in <= 1;

        //------------------------------------
        // Continue zeros
        //------------------------------------
        repeat(40) begin
            @(posedge clk);
            data_in  <= 0;
            valid_in <= 1;

            if (valid_out)
                $fwrite(file,"%0d\n", data_out);
        end

        $fclose(file);

        $display("FIR impulse test finished.");
        $stop;
    end

endmodule
