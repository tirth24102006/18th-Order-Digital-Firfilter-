`timescale 1ns / 1ps
`define Q15(v) ((v)*32768.0)
`define D15(v) ((v)/32768.0)
module tb_firfilter18;
localparam w = 16;
localparam sh = 15;
reg signed [w-1:0] x;
reg clk,rst;
wire signed [w-1:0] y;
firf18 f1 (y,x,clk,rst);
real y_dec,x_low,x_high;
always @ (*) begin
        y_dec=`D15(y);
end
initial begin
        clk=1'b0;
        rst=1'b0;
end
always #5 clk=~clk;
integer k,fd;
always @(posedge clk)
        if (!rst)
        #1 $fdisplay(fd, "%0d %.15f %.15f", $time,`D15(x),y_dec);
initial begin
        fd = $fopen("fir_out.txt","w");
        $dumpfile("dump.vcd");
        $dumpvars(0,tb_firfilter18);
        $monitor("at time : %t | clk = %b | rst = %b | x = %d | y = %d | y=%f ", $time,clk,rst,x,y,y_dec);
                rst = 1'b1 ; #10 ; 
                rst = 1'b0 ;
                for (k = 0; k < 64; k = k + 1) begin
                        x_low = (0.4 * $sin(2.0 * 3.14159265 * k / 16.0));
                        x_high = (0.4 * $sin(2.0 * 3.14159265 * 0.375  * k));
                        x = `Q15(x_low+x_high);
                        @(negedge clk);
                end
                x = 0;
                repeat (25) @(negedge clk);
        $fclose(fd);
        $finish;
end
endmodule

`ifdef __ICARUS__
module XADC #(
    parameter INIT_40 = 16'h0000,
    parameter INIT_41 = 16'h0000,
    parameter INIT_42 = 16'h0000
) (
    input         DCLK,
    input         RESET,
    input         DEN,
    input         DWE,
    input  [6:0]  DADDR,
    input  [15:0] DI,
    output [15:0] DO,
    output        DRDY,
    output        EOC,
    output        EOS,
    output        BUSY,
    output [4:0]  CHANNEL,
    output [7:0]  ALM,
    output        OT,
    input         CONVST,
    input         CONVSTCLK,
    input         VP,
    input         VN,
    input  [15:0] VAUXP,
    input  [15:0] VAUXN,
    output        JTAGBUSY,
    output        JTAGLOCKED,
    output        JTAGMODIFIED,
    output [4:0]  MUXADDR
);

    assign DO   = 16'h0000;
    assign DRDY = 1'b0;
    assign EOC  = 1'b0;

endmodule
`endif
