module qam64_top(
    input logic clk,
    input logic rst_n,

    output logic signed [7:0] I_out,
    output logic signed [7:0] Q_out
);

    logic [5:0] symbol;
    logic valid;

    prbs7 prbs_inst (
        .clk(clk),
        .rst_n(rst_n),
        .enable(1'b1),
        .symbol_out(symbol),
        .valid_out(valid)
    );

    qam64_mapper mapper_inst (
        .clk(clk),
        .rst_n(rst_n),
        .symbol_in(symbol),
        .valid_in(valid),
        .I_out(I_out),
        .Q_out(Q_out),
        .valid_out()
    );

endmodule