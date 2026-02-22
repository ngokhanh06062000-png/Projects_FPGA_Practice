`timescale 1ns/1ps

module tb_oversampler;

    localparam CLK_PERIOD = 10;
    localparam L = 4;

    logic clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    logic rst_n;
    logic signed [7:0] data_in;
    logic valid_in;

    logic signed [7:0] data_out;
    logic valid_out;

    // Instantiate DUT
    oversampler #(
        .L(L),
        .WIDTH(8)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .data_in(data_in),
        .valid_in(valid_in),
        .data_out(data_out),
        .valid_out(valid_out)
    );

    //------------------------------------------
    // Test stimulus
    //------------------------------------------
    initial begin
        rst_n = 0;
        valid_in = 0;
        data_in = 0;

        repeat(5) @(posedge clk);
        rst_n = 1;

        //--------------------------------------
        // Send 3 test symbols: 3, -5, 7
        //--------------------------------------

        send_symbol(8'sd3);
        send_symbol(-8'sd5);
        send_symbol(8'sd7);

        repeat(10) @(posedge clk);

        $display("Oversampler test finished.");
        $stop;
    end

    //------------------------------------------
    // Task: send one symbol
    //------------------------------------------
    task send_symbol(input signed [7:0] val);
        begin
            @(posedge clk);
            data_in  <= val;
            valid_in <= 1;

            @(posedge clk);
            valid_in <= 0;

            // Wait L-1 cycles
            repeat(L-1) @(posedge clk);
        end
    endtask

endmodule
