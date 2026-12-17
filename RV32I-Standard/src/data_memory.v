module data_memory(
input clk,mem_read,mem_write,
input [2:0]load,
input [1:0]store,
input [31:0]address,write_data,
output reg [31:0]read_data
);
reg [31:0] memory [0:255];
always@(posedge clk)
begin
if(mem_write&&!mem_read)
begin
case(store)
2'b00:
case(address[1:0])
2'b00:memory[address[9:2]][7:0]<=write_data[7:0];
2'b01:memory[address[9:2]][15:8]<=write_data[7:0];
2'b10:memory[address[9:2]][23:16]<=write_data[7:0];
2'b11:memory[address[9:2]][31:24]<=write_data[7:0];
endcase

2'b01:
if(address[0]==1'b0)
begin
case(address[1])
1'b0:memory[address[9:2]][15:0]<=write_data[15:0];
1'b1:memory[address[9:2]][31:16]<=write_data[15:0];
endcase
end
2'b10:
if(address[1:0]==2'b00)
begin
memory[address[9:2]]<=write_data;
end
default:;
endcase
end
end
always@(*)
begin
read_data=32'b0;
if(mem_read&&!mem_write)
begin
case(load)
3'b000:
case(address[1:0])
2'b00:read_data={{24{memory[address[9:2]][7]}},memory[address[9:2]][7:0]};
2'b01:read_data={{24{memory[address[9:2]][15]}},memory[address[9:2]][15:8]};
2'b10:read_data={{24{memory[address[9:2]][23]}},memory[address[9:2]][23:16]};
2'b11:read_data={{24{memory[address[9:2]][31]}},memory[address[9:2]][31:24]};
endcase

3'b001:
if(address[0]==1'b0)
begin
case(address[1])
1'b0:
read_data={{16{memory[address[9:2]][15]}},memory[address[9:2]][15:0]};
1'b1:
read_data={{16{memory[address[9:2]][31]}},memory[address[9:2]][31:16]};
endcase
end
else
read_data=32'b0;

3'b010:
if(address[1:0]==2'b00)
begin
read_data=memory[address[9:2]];
end
else
read_data=32'b0;

3'b100:
case(address[1:0])
2'b00:read_data={{24{1'b0}},memory[address[9:2]][7:0]};
2'b01:read_data={{24{1'b0}},memory[address[9:2]][15:8]};
2'b10:read_data={{24{1'b0}},memory[address[9:2]][23:16]};
2'b11:read_data={{24{1'b0}},memory[address[9:2]][31:24]};
endcase

3'b101:
if(address[0]==1'b0)
begin
case(address[1])
1'b0:read_data={{16{1'b0}},memory[address[9:2]][15:0]};
1'b1:read_data={{16{1'b0}},memory[address[9:2]][31:16]};
endcase
end
else
read_data=32'b0;

default:read_data=32'b0;
endcase
end
else
read_data=32'b0;
end
endmodule
