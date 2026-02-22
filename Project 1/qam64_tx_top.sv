module qam64_tx_top #(
    parameter MAPPER_WIDTH = 8,
    parameter FIR_IN_WIDTH = 16,
    parameter COEFF_WIDTH  = 16,
    parameter TAPS         = 33,
    parameter L            = 4
)(
    input  logic clk,
    input  logic rst_n,

    output logic signed [FIR_IN_WIDTH+COEFF_WIDTH+$clog2(TAPS)-1:0] I_out,
    output logic signed [FIR_IN_WIDTH+COEFF_WIDTH+$clog2(TAPS)-1:0] Q_out,
    output logic valid_out
);

    //----------------------------------------
    // Internal Signals
    //----------------------------------------

    // PRBS
    logic [5:0] symbol;
    logic       valid_symbol;

    // Mapper
    logic signed [MAPPER_WIDTH-1:0] I_map;
    logic signed [MAPPER_WIDTH-1:0] Q_map;
    logic        	            valid_map;

    // Oversampler
    logic signed [MAPPER_WIDTH-1:0] I_os;
    logic signed [MAPPER_WIDTH-1:0] Q_os;
    logic                           valid_os;

    // Scaling before FIR
    logic signed [FIR_IN_WIDTH-1:0] I_scaled;
    logic signed [FIR_IN_WIDTH-1:0] Q_scaled;

    // FIR outputs
    logic signed [FIR_IN_WIDTH+COEFF_WIDTH+$clog2(TAPS)-1:0] I_fir;
    logic signed [FIR_IN_WIDTH+COEFF_WIDTH+$clog2(TAPS)-1:0] Q_fir;
    logic                                                    valid_fir;

    //----------------------------------------
    // 1) PRBS7 Generator
    //----------------------------------------
    prbs_7 u_prbs (
        .clk(clk),
        .rst_n(rst_n),
        .enable(1'b1),
        .symbol_out(symbol),
        .valid_out(valid_symbol)
    );

    //----------------------------------------
    // 2) QAM64 Mapper
    //----------------------------------------
    qam64_mapper u_mapper (
        .clk(clk),
        .rst_n(rst_n),
        .symbol_in(symbol),
        .valid_in(valid_symbol),
        .I_out(I_map),
        .Q_out(Q_map),
        .valid_out(valid_map)
    );

    //----------------------------------------
    // 3) Oversampler (I)
    //----------------------------------------
    oversampler #(
        .L(L),
        .WIDTH(MAPPER_WIDTH)
    ) u_oversample_I (
        .clk(clk),
        .rst_n(rst_n),
        .data_in(I_map),
        .valid_in(valid_map),
        .data_out(I_os),
        .valid_out(valid_os)
    );

    //----------------------------------------
    // 4) Oversampler (Q)
    //----------------------------------------
    oversampler #(
        .L(L),
        .WIDTH(MAPPER_WIDTH)
    ) u_oversample_Q (
        .clk(clk),
        .rst_n(rst_n),
        .data_in(Q_map),
        .valid_in(valid_map),
        .data_out(Q_os),
        .valid_out()
    );

    //----------------------------------------
    // 5) Scaling (Left shift 6 bits)
    //----------------------------------------
    assign I_scaled = I_os <<< 6;
    assign Q_scaled = Q_os <<< 6;

    //----------------------------------------
    // 6) RRC FIR (I)
    //----------------------------------------
    fir_rrc #(
        .TAPS(TAPS),
        .DATA_WIDTH(FIR_IN_WIDTH),
        .COEFF_WIDTH(COEFF_WIDTH)
    ) u_fir_I (
        .clk(clk),
        .rst_n(rst_n),
        .data_in(I_scaled),
        .valid_in(valid_os),
        .data_out(I_fir),
        .valid_out(valid_fir)
    );

    //----------------------------------------
    // 7) RRC FIR (Q)
    //----------------------------------------
    fir_rrc #(
        .TAPS(TAPS),
        .DATA_WIDTH(FIR_IN_WIDTH),
        .COEFF_WIDTH(COEFF_WIDTH)
    ) u_fir_Q (
        .clk(clk),
        .rst_n(rst_n),
        .data_in(Q_scaled),
        .valid_in(valid_os),
        .data_out(Q_fir),
        .valid_out()
    );

    //----------------------------------------
    // 8) Output assignment
    //----------------------------------------
    assign I_out    = I_fir;
    assign Q_out    = Q_fir;
    assign valid_out = valid_fir;

endmodule
