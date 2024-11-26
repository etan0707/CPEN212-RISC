
typedef enum bit[7:0] { 
    REG0 = 8'b00000001,
    REG1 = 8'b00000010,
    REG2 = 8'b00000100,
    REG3 = 8'b00001000,
    REG4 = 8'b00010000,
    REG5 = 8'b00100000,
    REG6 = 8'b01000000,
    REG7 = 8'b10000000
 } registers;

module regfile(data_in,writenum,write,readnum,clk,data_out);
    input [15:0] data_in;
    input [2:0] writenum, readnum;
    input write, clk;
    output [15:0] data_out;

    reg [15:0] data_out;

    reg [15:0] R0, R1, R2, R3, R4, R5, R6, R7;
    wire [7:0] decWriteOut, decReadOut;



    //Decodes 3-bit writenum binary value to 8-bit decWriteOut one hot value
    decoder d0 (writenum, decWriteOut);

    //Decodes 3-bit readnum binary value to 8-bit decWriteOut one hot value
    decoder d1 (readnum, decReadOut);
    
    // Reading register values: Assigns data_out to register value
    always_comb begin
        case(decReadOut)
            REG0 : data_out = R0;
            REG1 : data_out = R1;
            REG2 : data_out = R2;
            REG3 : data_out = R3;
            REG4 : data_out = R4;
            REG5 : data_out = R5;
            REG6 : data_out = R6;
            REG7 : data_out = R7;
            default : data_out = {16{1'b0}}; 
        endcase
    end

    // Writing data into register: Assigning register value to data_in, only occurs on positive clock edge
    always_ff @(posedge clk) begin
        case({write, decWriteOut})
       {1'b1, REG0} : R0 <= data_in;
       {1'b1, REG1} : R1 <= data_in;
       {1'b1, REG2} : R2 <= data_in;
       {1'b1, REG3} : R3 <= data_in;
       {1'b1, REG4} : R4 <= data_in;
       {1'b1, REG5} : R5 <= data_in;
       {1'b1, REG6} : R6 <= data_in;
       {1'b1, REG7} : R7 <= data_in;
       default : begin
           R0 <= R0;
           R1 <= R1;
           R2 <= R2;
           R3 <= R3;
           R4 <= R4;
           R5 <= R5;
           R6 <= R6;
           R7 <= R7;
       end
       endcase
    end
endmodule

// Decoder module: Converts 3-bit binary value to 8-bit one hot code
module decoder(in, out);
    input [2:0] in;
    output reg[7:0] out;
    always_comb begin
        //Shifts 1 value by "in" places
        out = 1 << in;
    end
endmodule