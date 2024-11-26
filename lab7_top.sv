`define MREAD 2'b01
`define MWRITE 2'b10
`define MNONE 2'b00

module lab7_top(KEY,SW,LEDR,HEX0,HEX1,HEX2,HEX3,HEX4,HEX5);
    input [3:0] KEY;
    input [9:0] SW;
    output reg[9:0] LEDR;
    output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;

    wire [1:0] mem_cmd;
    wire [15:0] read_data;
    wire [8:0] mem_addr;
    wire write;

    wire enable, msel, rsel, wsel;
    wire [8:0] write_address, read_address;
    wire [15:0] din;
    wire [15:0] dout;

    assign read_address = mem_addr[7:0]; //Assigning read address to bits [7:0] of mem_addr
    assign write_address = mem_addr[7:0]; ////Assigning write address to bits [7:0] of mem_addr
    wire[15:0] write_data;

    cpu CPU (KEY[0],~KEY[1], mem_cmd, mem_addr, read_data, write_data); // CPU block
    RAM MEM (KEY[0],read_address,write_address,write,din,dout); // RAM / MEMORY block

    assign din = write_data; // Input of RAM block

    assign read_data = enable ? dout : {16{1'bz}}; //16-bit tri-state driver (7)
    assign read_data[15:8] = (mem_cmd == `MREAD && mem_addr == 9'h140) ? 8'h00 : {16{1'bz}}; //DE1 Input
    assign read_data[7:0] = (mem_cmd == `MREAD && mem_addr == 9'h140) ? SW[7:0] : {16{1'bz}}; //DE1 Input


    // DE1 LoadEnable output
    always_ff @(posedge KEY[0]) begin 
        LEDR[7:0] <= (mem_cmd == `MWRITE && mem_addr == 9'h100) ? write_data[7:0] : LEDR[7:0];
    end

    assign msel = (mem_addr[8] == 1'b0) ? 1'b1 : 1'b0; // msel (8) (equality compare 1)
    assign rsel = (`MREAD == mem_cmd) ? 1'b1 : 1'b0;// MREAD (equality compare 2)
    assign enable = (msel && rsel) ? 1'b1 : 1'b0; // tri-state inverter enable

    assign wsel = (`MWRITE == mem_cmd) ? 1'b1 : 1'b0; // MWRITE (equailty compare 3)
    assign write = (wsel && msel) ? 1'b1 : 1'b0; // AND (write input)

endmodule

