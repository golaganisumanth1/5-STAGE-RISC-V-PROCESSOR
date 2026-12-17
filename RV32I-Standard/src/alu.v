module alu(
input [31:0]a,b,
input [3:0]op,
output reg [31:0]y
);
always@(*)
begin
case(op)
4'b0000: y = a+b;
4'b0001: y = a-b;
4'b0010:y=a&b;
4'b0011:y=a|b;
4'b0100:y=a^b;
4'b0101:
begin 
if(b!=0)
y=a/b;
else
y=32'b0;
end
4'b0110:y=a<<b[4:0];
4'b0111:y=a>>b[4:0];
4'b1000:
begin
if($signed(a)>$signed(b)||$signed(a)==$signed(b))
y = 0;
else
y = 1;
end
4'b1001:y=$signed(a)>>>b[4:0];
4'b1010: y = (a < b) ? 32'd1 : 32'd0;
default : y=32'b0;
endcase
end
endmodule
