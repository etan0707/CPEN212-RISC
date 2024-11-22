module lab7_top(KEY,SW,LEDR,HEX0,HEX1,HEX2,HEX3,HEX4,HEX5);
input [3:0] KEY;
input [9:0] SW;
output [9:0] LEDR;
output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;

cpu CPU (clk,reset,s,load,in,out,N,V,Z,w); // Change later
RAM MEM (clk,read_address,write_address,write,din,dout);



//16-bit tri-state driver (7)
assign read_data = enable ? dout : {16{1’bz}};

always_comb begin

    //msel (8) (equality compare 1)
    msel = (mem_addr[8:8] == 1'b0) ? 1'b1 : 1'b0;

    //(equality compare 2)
    eq2 = (`MREAD == mem_cmd) ? 1'b1 : 1'b0;

    //AND
    enable = (msel && eq2) ? 1'b1 : 1'b0;

end


endmodule

