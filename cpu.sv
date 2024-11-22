module cpu(clk,reset,s,load,in,out,N,V,Z,w); // !! Need to add these? mem_cmd, mem_addr, read_data 
    input clk, reset, s, load;
    input [15:0] in;
    output [15:0] out;
    output N, V, Z, w;

    wire [2:0] opcode, readnum, writenum;
    wire [1:0] op, nsel, vsel, ALUop, shift;

    wire loada, loadb, loadc, asel, bsel, write, loads;

    wire [15:0] mdata, pc, sximm5, sximm8, c;
    assign c = out;
    assign mdata = {16{1'b0}};
    assign pc = {16{1'b0}};

    // fsm controller
    controller CONTROLLER (s, reset, clk, opcode, op, nsel, w, loada, loadb, loadc, vsel, asel, bsel, loads, write);
    // instruction load and decoder
    instruction INSTRUCTION (in, load, clk, nsel, opcode, op, ALUop, sximm5, sximm8, shift, readnum, writenum);
    // datapath module
    datapath DP (clk, readnum, vsel, loada, loadb, shift, asel, bsel, ALUop, loadc, loads, writenum, write, mdata, sximm8, sximm5, pc, c, N, V, Z, out);



    //LAB 7:
    loadEnable #(9) PC (next_pc, load_pc, clk, pc_out); //Program Counter Load Enable

    always_comb begin

    //PC Multiplexer
    next_pc = reset_pc ? {9{1'b0}} : pc_out + 1; //Will this like not work

    //Multiplexer (5)
    mem_addr = addr_sel ? pc_out : {9{1'b0}}; // Disconnected when addr_sel = 0?

    end

endmodule

module loadEnable(in, load, clk, out);
    parameter m = 16;
    input[m - 1:0] in;
    input load, clk;
    output reg[m - 1:0] out;

    // updates output on rising edge of clock
    always_ff @(posedge clk) begin
        out <= (load) ? in : out ;
    end
endmodule