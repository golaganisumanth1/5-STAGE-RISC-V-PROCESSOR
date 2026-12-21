module test_bench;
reg [31:0]a,b;
reg [3:0]op;
wire [31:0]y;
alu alu_dut(
.a(a),
.b(b),
.op(op),
.y(y)
);
initial 
begin
a = 10;b=20;op=4'b0000;
#5
$display("ADD: a = %d b = %d op = %b y = %d ",a,b,op,y);
a = 30;b=10;op=4'b0001;
#5
$display(" SUB: a = %d b = %d op = %b y = %d ",a,b,op,y);
a = 10;b=12;op=4'b0010;
#5
$display(" AND : a = %d b = %d op = %b y = %d ",a,b,op,y);
 a = 10;b=12;op=4'b0011;
#5
$display("OR : a = %d b = %d op = %b y = %d ",a,b,op,y);
a = 10;b=12;op=4'b0100;
#5
$display("XOR: a = %d b = %d op = %b y = %d ",a,b,op,y);
 a = 10;b=2;op=4'b0101;
#5
$display("DIV : a = %d b = %d op = %b y = %d ",a,b,op,y);
a = 5;b=2;op=4'b0110;
#5
$display("SLL: a = %d b = %d op = %b y = %d ",a,b,op,y);
 a = 20;b=2;op=4'b0111;
#5
$display("SRL: a = %d b = %d op = %b y = %d ",a,b,op,y);
 a = 5;b=10;op=4'b1000;
#5
$display("SLT: a = %d b = %d op = %b y = %d ",a,b,op,y);
 a = 5;b=5;op=4'b1000;
#5
$display("SLT: a = %d b = %d op = %b y = %d ",a,b,op,y);
 a = -16;b=2;op=4'b1001;
#5
$display("SRA: a = %d b = %d op = %b y = %d ",$signed(a),b,op,$signed(y));
$finish;
end
endmodule
 