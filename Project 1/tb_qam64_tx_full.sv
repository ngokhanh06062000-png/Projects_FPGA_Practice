`timescale 1ns/1ps

module tb_qam64_tx_full;

    localparam CLK_PERIOD = 10;
    localparam L = 4;

    logic clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    logic rst_n;

    logic signed [31:0] I_out;
    logic signed [31:0] Q_out;
    logic valid_out;

    //----------------------------------------
    // Instantiate DUT
    //----------------------------------------
    qam64_tx_top dut (
        .clk(clk),
        .rst_n(rst_n),
        .I_out(I_out),
        .Q_out(Q_out),
        .valid_out(valid_out)
    );

    //----------------------------------------
    // File handles
    //----------------------------------------
    integer file_all;
    integer file_symbol;

    integer sample_count = 0;

    //----------------------------------------
    // Test sequence
    //----------------------------------------
    initial begin
        rst_n = 0;

        file_all    = $fopen("tx_all_samples.txt","w");
        file_symbol = $fopen("tx_symbol_samples.txt","w");

        repeat(10) @(posedge clk);
        rst_n = 1;

        //------------------------------------
        // Run simulation
        //------------------------------------
        repeat(2000) begin
            @(posedge clk);

            if (valid_out) begin
                sample_count++;

                // Dump all samples
                $fwrite(file_all,"%0d %0d\n", I_out, Q_out);

                // Dump symbol timing sample
                if (((sample_count - 18) % L) == 0)
                    $fwrite(file_symbol,"%0d %0d\n", I_out, Q_out);
            end
        end

        $fclose(file_all);
        $fclose(file_symbol);

        $display("Full TX simulation finished.");
        $stop;
    end

endmodule
