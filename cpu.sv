module cpu(clk,reset, mem_cmd, mem_addr, read_data, write_data ); 
    input clk, reset;

    output [1:0] mem_cmd;
    output [8:0] mem_addr;

    input[15:0] read_data;
    output [15:0] write_data;

    wire N, V, Z; 

    wire[15:0] in;
    assign in = read_data;

    wire[15:0] datapath_out;
    assign write_data = datapath_out;

    wire [2:0] opcode, readnum, writenum;
    wire [1:0] op, nsel, vsel, ALUop, shift, mem_cmd;

    wire loada, loadb, loadc, asel, bsel, write, loads, reset_pc, load_pc, addr_sel, load_ir, load_addr;
    wire [15:0] mdata, pc, sximm5, sximm8, c;

    wire [8:0] next_pc, DA_out, PC;

    assign c = datapath_out; // Assigning c (datapath input) to datapath_out
    assign mdata = read_data; //assigning mdata (datapath input) to read data
    assign pc = {16{1'b0}}; 

    // fsm controller
    controller CONTROLLER ( reset, clk, opcode, op, nsel, loada, loadb, loadc, 
    vsel, asel, bsel, loads, write, reset_pc, load_pc, addr_sel, mem_cmd, load_ir, load_addr);
    // instruction load and decoder
    instruction INSTRUCTION (in, load_ir, clk, nsel, opcode, op, ALUop, sximm5, 
    sximm8, shift, readnum, writenum);
    // datapath module
    datapath DP (clk, readnum, vsel, loada, loadb, shift, asel, bsel, ALUop, loadc, 
    loads, writenum, write, mdata, sximm8, sximm5, pc, c, N, V, Z, datapath_out);

    loadEnable2 #(9) Program_Counter (next_pc, load_pc, clk, PC); //Program Counter Load Enable
    loadEnable2 #(9) Data_Address (datapath_out[8:0], load_addr, clk, DA_out); //Data Address Load Enable


    //PC Multiplexer
    assign next_pc = reset_pc ? {9{1'b0}} : PC + 1; 

    //Data Address 
    assign mem_addr = addr_sel ? PC : DA_out;
endmodule

module loadEnable2(in, load, clk, out);
    parameter m = 16;
    input[m - 1:0] in;
    input load, clk;
    output reg[m - 1:0] out;

    // updates output on rising edge of clock
    always_ff @(posedge clk) begin
        out <= (load) ? in : out ;
    end
endmodule