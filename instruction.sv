module instruction(in, load, clk, nsel, opcode, op, ALUop, sximm5, sximm8, shift, readnum, writenum);
    input[15:0] in;
    input load, clk;
    input[1:0] nsel;

    reg[15:0] inst;

    /* Instruction Register Load */
    always_ff @(posedge clk) begin
        inst <= (load) ? in : inst;
    end

    /* Instruction Decoder */
    output[2:0] opcode;
    output reg[2:0] writenum, readnum;
    output[1:0] op, ALUop, shift;
    output[15:0] sximm5, sximm8;

    wire[2:0] Rn, Rd, Rm;
    wire[4:0] imm5;
    wire[7:0] imm8;

    
    assign ALUop = inst[12:11]; // Assigning ALUop to bits 12:11 of encoded instruction
    assign shift = inst[4:3]; // Assigning shift to bits 4:3 of encoded instruction

    assign opcode = inst[15:13]; // Assigning opcode to bits 15:13 of encoded instruction
    assign op = inst[12:11];  // Assigning op to bits 12:11 of encoded instruction
    
    
    assign imm5 = inst[4:0];  // Assigning imm5 to bits 4:0 of encoded instruction
    assign sximm5 = {{11{inst[4]}}, imm5}; // sign extending 5 bits

    
    assign imm8 = inst[7:0]; // Assigning imm8 to bits 7:0 of encoded instruction
    assign sximm8 = {{8{inst[7]}}, imm8}; // sign extending 8 bits

    // registers
    assign Rn = inst[10:8]; // Assigning Rn Register to bits 10:8 of encoded instruction
    assign Rd = inst[7:5]; // Assigning Rd Register to bits 7:5 of encoded instruction
    assign Rm = inst[2:0]; // Assigning Rm Register to bits 2:0 of encoded instruction

    // register selection
    always_comb begin
        case(nsel)
        2'b00: begin // Sets active register to Rn
            writenum = Rn;
            readnum = Rn;
        end
        2'b01: begin // Sets active register to Rd
            writenum = Rd;
            readnum = Rd;
        end
        2'b10: begin // Sets active register to Rm
            writenum = Rm;
            readnum = Rm;
        end
        default: begin
            writenum = 3'b000;
            readnum = 3'b000;
        end
        endcase
    end
endmodule