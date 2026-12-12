`timescale 1ns / 1ps

module top (
    input  CLK100MHZ,
    input  CPU_RESETN,
    input  XA_P,
    input  XA_N,
    output reg JA1
);

    localparam W        = 16;
    localparam HALF_DIV = 12_500;

    reg [1:0] rst_sync;

    always @(posedge CLK100MHZ) begin
        rst_sync <= {rst_sync[0], ~CPU_RESETN};
    end

    wire rst = rst_sync[1];

    reg [13:0] div_count = 0;
    reg        fir_clk   = 1'b0;

    wire half_done = (div_count == HALF_DIV - 1);

    always @(posedge CLK100MHZ) begin
        if (half_done) begin
            div_count <= 0;
            fir_clk   <= ~fir_clk;
        end else begin
            div_count <= div_count + 1'b1;
        end
    end

    wire        eoc;
    wire        drdy;
    wire [15:0] adc_data;

    XADC #(
        .INIT_40(16'h0013),
        .INIT_41(16'h3FFF),
        .INIT_42(16'h0400)
    ) u_xadc (
        .DCLK        (CLK100MHZ),
        .RESET       (rst),
        .DEN         (eoc),
        .DWE         (1'b0),
        .DADDR       (7'h13),
        .DI          (16'h0000),
        .DO          (adc_data),
        .DRDY        (drdy),
        .EOC         (eoc),
        .EOS         (),
        .BUSY        (),
        .CHANNEL     (),
        .ALM         (),
        .OT          (),
        .CONVST      (1'b0),
        .CONVSTCLK   (1'b0),
        .VP          (1'b0),
        .VN          (1'b0),
        .VAUXP       ({12'b0, XA_P, 3'b0}),
        .VAUXN       ({12'b0, XA_N, 3'b0}),
        .JTAGBUSY    (),
        .JTAGLOCKED  (),
        .JTAGMODIFIED(),
        .MUXADDR     ()
    );

    reg [11:0] code;

    always @(posedge CLK100MHZ) begin
        if (rst) begin
            code <= 12'h800;
        end else if (drdy) begin
            code <= adc_data[15:4];
        end
    end

    reg signed [W-1:0] sample;

    always @(posedge CLK100MHZ) begin
        if (rst) begin
            sample <= 0;
        end else if (half_done && fir_clk) begin
            sample <= $signed({~code[11], ~code[11], code[10:0], 3'b000});
        end
    end

    wire signed [W-1:0] filtered;

    firf18 #(
        .w(W)
    ) u_fir (
        .y  (filtered),
        .in (sample),
        .clk(fir_clk),
        .rst(rst)
    );

    reg signed [W-1:0] limited;

    always @(*) begin
        if (filtered > 16'sd16383) begin
            limited = 16'sd16383;
        end else if (filtered < -16'sd16384) begin
            limited = -16'sd16384;
        end else begin
            limited = filtered;
        end
    end

    wire [W-1:0] level = limited + 16'sd16384;

    reg [7:0] pwm_count;
    reg [7:0] duty;

    always @(posedge CLK100MHZ) begin
        if (rst) begin
            pwm_count <= 0;
            duty      <= 8'h80;
            JA1       <= 1'b0;
        end else begin
            pwm_count <= pwm_count + 1'b1;
            JA1       <= (pwm_count < duty);
            if (&pwm_count) begin
                duty <= level[14:7];
            end
        end
    end

endmodule
