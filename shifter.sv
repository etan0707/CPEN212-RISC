typedef enum bit[1:0] { NC, LSL, LSR, ASR} shifts;

module shifter(in,shift,sout);
    input [15:0] in;
    input [1:0] shift;
    output reg[15:0] sout;
    

    // Applys appropriate bit shift operation on in depending on value of shift
    always_comb begin
        case(shift)
            // no change - 00
            NC : sout = in;
            // shift left - 01
            LSL : sout = in << 1;
            // shift right - 10
            LSR : sout = in >> 1;
            // shift right with MSB kept - 11
            ASR : begin
                sout = in >> 1;
                sout[15] = in[15];
            end
        endcase
    end
endmodule