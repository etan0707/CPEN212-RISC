typedef enum bit[1:0] { ADD, SUB, AND, NOT } op;

module ALU(Ain,Bin,ALUop,out,status);
    input [15:0] Ain, Bin;
    input [1:0] ALUop;
    output [15:0] out;
    output reg[2:0] status;
    reg [15:0] out;

    // Select Operation on Ain and Bin. Performs specifc operation on inputs to Arithimetic Logic Unit.
    always_comb begin
        case(ALUop)
        ADD : out = Ain + Bin;
        SUB : out = Ain - Bin;
        AND : out = Ain & Bin;
        NOT : out = ~Bin;
	    default : out = {16{1'b0}};
        endcase

        //Z
        if (out == {16{1'b0}}) begin
            status[2] = 1;
        end else
            status[2] = 0;

        //V
        if ((Ain[15] == Bin[15])) begin
            if (out[15] != Ain[15])
                status[1] = 1;
            else
                status[1] = 0;
        end else begin
            status[1] = 0;
        end
        
        //N
        if (out[15] == 1'b1) begin
            status[0] = 1;
        end else
            status[0] = 0;
    end

endmodule

