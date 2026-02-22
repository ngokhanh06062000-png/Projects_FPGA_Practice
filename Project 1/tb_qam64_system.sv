`timescale 1ns/1ps

module tb_qam64_system;

    //------------------------------------------
    // Clock
    //------------------------------------------
    localparam CLK_PERIOD = 10; // 100 MHz

    logic clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    //------------------------------------------
    // Signals
    //------------------------------------------
    logic rst_n;
    logic enable;

    logic [5:0] symbol;
    logic valid_symbol;

    logic signed [7:0] I_out;
    logic signed [7:0] Q_out;
    logic valid_out;

    //------------------------------------------
    // Instantiate PRBS
    //------------------------------------------
    prbs_7 u_prbs (
        .clk(clk),
        .rst_n(rst_n),
        .enable(enable),
        .symbol_out(symbol),
        .valid_out(valid_symbol)
    );

    //------------------------------------------
    // Instantiate Mapper
    //------------------------------------------
    qam64_mapper u_mapper (
        .clk(clk),
        .rst_n(rst_n),
        .symbol_in(symbol),
        .valid_in(valid_symbol),
        .I_out(I_out),
        .Q_out(Q_out),
        .valid_out(valid_out)
    );

    //------------------------------------------
    // File dump for constellation plot
    //------------------------------------------
    integer file;
    integer symbol_count = 0;

    //------------------------------------------
    // Test sequence
    //------------------------------------------
    initial begin
        $display("==== QAM64 System Simulation Start ====");

        file = $fopen("qam_output.txt", "w");

        rst_n  = 0;
        enable = 0;

        repeat (5) @(posedge clk);
        rst_n  = 1;
        enable = 1;

        //--------------------------------------
        // Run for 500 cycles
        //--------------------------------------
        repeat (500) begin
            @(posedge clk);

            if (valid_out) begin
                symbol_count++;
                $fwrite(file, "%0d %0d\n", I_out, Q_out);

                // Assertion: check valid constellation levels
                assert (I_out inside {-7,-5,-3,-1,1,3,5,7})
                    else $fatal("Invalid I_out value!");

                assert (Q_out inside {-7,-5,-3,-1,1,3,5,7})
                    else $fatal("Invalid Q_out value!");
            end
        end

        $display("Total valid symbols = %0d", symbol_count);

        $fclose(file);

        $display("==== Simulation Finished ====");
        $stop;
    end

endmodule