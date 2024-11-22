typedef enum bit[2:0] { 
    Wait, // 000
    Move_Imm, // 001
    LoadA, // 010
    LoadB, // 011
    LoadC1, // 100
    LoadC2, // 101
    WriteBack, // 110
    Status // 111
 } states;

module controller(s, reset, clk, opcode, op, nsel, w, loada, loadb, loadc, vsel, asel, bsel, loads, write);
    input s, reset, clk;
    input[2:0] opcode;
    input[1:0] op;
    output reg w, loada, loadb, loadc, asel, bsel, loads, write;
    output reg[1:0] nsel, vsel;

    reg[2:0] state, next_state;

    // Setting next state
    always_comb begin

        case(state) 


            Wait: begin
                if (s & (opcode == 3'b110) & (op == 2'b10)) // Wait -> Move_Imm: for MOV Rn,#<im8> (s & opcode = 3'b110 & op = 2'b10)
                    next_state = Move_Imm;
                else if (s & (opcode == 3'b110) & (op == 2'b00)) // Wait -> LoadB: for MOV Rd,Rm{,<sh_op>} (s & (opcode == 3'b110) & (op == 2'b00)
                    next_state = LoadB;
                else if (s & (opcode == 3'b101)) // Wait -> Loada: for ADD, CMP, AND, MVN
                    next_state = LoadA;
                else
                    next_state = Wait;
            end 
            LoadA: next_state = LoadB; // LoadA -> LoadB: will occur for all instructions
            LoadB: begin
                if(opcode == 3'b110) // LoadB -> LoadC1: for MOV Rd,Rm{,<sh_op>} instruction (opcode == 3'b110)
                    next_state = LoadC1;
                else if (opcode == 3'b101 & op == 2'b01) // LoadB -> Status: For CMP instruction (opcode == 3'b101 & op == 2'b01)
                    next_state = Status;
                else 
                    next_state = LoadC2; // LoadB -> LoadC2: for ADD, AND, MVN Instructions
            end
            LoadC1: next_state = WriteBack; // LoadC1 -> WriteBack: always occurs for  MOV Rd,Rm{,<sh_op>}
            LoadC2: next_state = WriteBack; // LoadC2 -> WriteBack: always occurs for  ADD, AND, and MVN Instructions
            WriteBack: next_state = Wait; // WriteBack -> Wait: always occurs for ADD, AND, MVN, and MOV Rd,Rm{,<sh_op>} instructions
            Move_Imm: next_state = Wait;  // Move_Imm -> Wait: always occurs for MOV Rn,#<im8>
            Status: next_state = Wait; // Status -> Wait: always occurs for CMP
            default: next_state = Wait;
        endcase
    end

    // assign state
    always_ff @(posedge clk) begin
        if (reset) begin
            state <= Wait;
        end else
            state <= next_state;  
    end

    // Setting State Outputs
    always_comb begin
        case(state)

            // in Wait state. Waiting for new instruction
            // w = 1
            Wait: begin
                w = 1;
                nsel = 2'b00;
                loada = 0;
                loadb = 0;
                loadc = 0;
                vsel = 2'b00;
                asel = 0;
                bsel = 0;
                loads = 0;
                write = 0;
            end

            // Reads data from active register into load enable A (loada)
            // loada = 1
            LoadA: begin
                w = 0;
                nsel = 2'b00;
                loada = 1;
                loadb = 0;
                loadc = 0;
                vsel = 2'b00;
                asel = 0;
                bsel = 0;
                loads = 0;
                write = 0;
            end

            // Reads data from active register into load enable B (loadb)
            // loadb = 1
            LoadB: begin
                w = 0;
                nsel = 2'b10;
                loada = 0;
                loadb = 1;
                loadc = 0;
                vsel = 2'b00;
                asel = 0;
                bsel = 0;
                loads = 0;
                write = 0;
            end

            // Loads data from ALU output into load enable C (loadc). For LoadC1, asel = 1, meaning ALU output = data from loadb.
            // Used for MOV Rd, Rm {,<sh_op>} instruction
            // loadc, asel = 1
            LoadC1: begin
                w = 0;
                nsel = 2'b00;
                loada = 0;
                loadb = 0;
                loadc = 1;
                vsel = 2'b00;
                asel = 1;
                bsel = 0;
                loads = 0;
                write = 0;
            end

            // Loads data from ALU output into load enable C. For LoadC2, asel = 0, meaning ALU output is determined by loada, loadb, and ALUop.
            // loadc = 1
            LoadC2: begin
                w = 0;
                nsel = 2'b00;
                loada = 0;
                loadb = 0;
                loadc = 1;
                vsel = 2'b00;
                asel = 0;
                bsel = 0;
                loads = 0;
                write = 0;
            end

            // Writes output data into destination regeister
            // vsel = 1'b11, nsel = 2'b01, write = 1
            WriteBack: begin
                w = 0;
                nsel = 2'b01;
                loada = 0;
                loadb = 0;
                loadc = 0;
                vsel = 2'b11;
                asel = 0;
                bsel = 0;
                loads = 0;
                write = 1;
            end

            // Used CMP instruction. Writes ALU output to status load enable.
            // loads = 1
            Status: begin
                w = 0;
                nsel = 2'b00;
                loada = 0;
                loadb = 0;
                loadc = 0;
                vsel = 2'b00;
                asel = 0;
                bsel = 0;
                loads = 1;
                write = 0;
            end


            // Writes immediate value into destination register.
            // vsel = 2'b01, write = 1
            Move_Imm: begin
                w = 0;
                nsel = 2'b00;
                loada = 0;
                loadb = 0;
                loadc = 0;
                vsel = 2'b01;
                asel = 0;
                bsel = 0;
                loads = 0;
                write = 1;
            end

            default: begin
                w = 1;
                nsel = 2'b00;
                loada = 0;
                loadb = 0;
                loadc = 0;
                vsel = 2'b00;
                asel = 0;
                bsel = 0;
                loads = 0;
                write = 0;
            end
        endcase
    end


endmodule