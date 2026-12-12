module firf18 # (parameter w = 16 , 
        parameter signed [w-1:0] b0 =1160 ,
        parameter signed [w-1:0] b1 = 0,b2 = -1491,b3 = 0,b4 = 2088,b5 = 0,b6 = -3477, 
        parameter signed [w-1:0] b7 = 0,b8 = 10431,b9 = 16384,b10 = 10431,b11 = 0,b12 = -3477, 
        parameter signed [w-1:0] b13 = 0,b14 = 2088,b15 = 0,b16 = -1491,b17 = 0,b18 = 1160
) (y,in,clk,rst);
input clk,rst;
input signed [w-1:0] in;
output reg signed [w-1:0] y;
reg signed [w-1:0] x_n [0:17];
localparam sh = 15;
wire signed [2*w+3:0] y_n;
assign y_n = b0*(in+x_n[17]) + b2*(x_n[1]+x_n[15]) + b4*(x_n[3]+x_n[13]) + b6*(x_n[5]+x_n[11]) + b8*(x_n[7]+x_n[9]) + b9*(x_n[8]);
integer i;
always @ (posedge clk) begin
        if(rst) begin
                for(i=0;i<18;i=i+1)begin
                        x_n[i] <= 0;
                end
                y <= 0;
        end else begin
                for(i=1;i<18;i=i+1)begin
                        x_n[i]<=x_n[i-1];
                end
                x_n[0]<=in;
                y<=y_n>>>sh;
        end
end
endmodule