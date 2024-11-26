module datapath(clk, readnum, vsel, loada, loadb, shift, asel, bsel, ALUop, loadc, loads, writenum, write, mdata, sximm8, sximm5, pc, c, N, V, Z, datapath_out);
    
    input clk, loada, loadb, asel, bsel, loadc, loads, write;
    input[1:0] vsel;
    input[2:0] readnum, writenum;
    input[1:0] shift, ALUop;
    input[15:0] mdata, sximm8, pc,c, sximm5;
    output[15:0] datapath_out;
    output reg N, V, Z;
    
    reg [15:0] data_in, Ain, Bin;
    wire [15:0] LEA_out, LEB_out, data_out, out, sout;
    wire[2:0] Z_in, Z_out;

    regfile REGFILE (data_in,writenum,write,readnum,clk,data_out); // Register File
    shifter SHIFTER (LEB_out,shift,sout); // Shifter Unit
    ALU alu (Ain,Bin,ALUop,out,Z_in); // Arithimetic Logic Unit

    loadEnable #(16) LEA (data_out, loada, clk, LEA_out); // Load Enable A (3)
    loadEnable #(16) LEB (data_out, loadb, clk, LEB_out); // Load Enable B (4)
    loadEnable #(16) LEC (out, loadc, clk, datapath_out); // Load Enable C (5)
    loadEnable #(3) STATUS (Z_in, loads, clk, Z_out); // Load Enable STATUS (10)

    always_comb begin
        //MULTIPLEXER (9)
        case (vsel)
        2'b00 : data_in = mdata;
        2'b01 : data_in = sximm8;
        2'b10 : data_in = pc;
        2'b11 : data_in = c;
        default: data_in = {16{1'b0}};
        endcase
    end

    
    assign Ain = (asel) ? {16{1'b0}} : LEA_out; //asel mutliplexer
    assign  Bin = (bsel) ? sximm5 : sout; //bsel multiplexer

    assign Z = Z_out[2]; // Z bit of status output
    assign V = Z_out[1]; // V bit of status output
    assign N = Z_out[0]; // N bit of status output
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

