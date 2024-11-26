typedef enum bit[4:0] { 
    RST, 
    IF1, 
    IF2, 
    UpdatePC,
    Move_Imm, 
    LoadA,
    LoadB,
    LoadB2,
    LoadC1,
    LoadC2,
    LoadC3,
    LoadC4,
    WriteBack,
    Status,
    Halt,
    LoadAddr,
    WriteAddr,
    StoreAddr,
    WaitRAM1,
    WaitRAM2
 } states;

`define MREAD 2'b01
`define MWRITE 2'b10
`define MNONE 2'b00

module controller(reset, clk, opcode, op, nsel, loada, loadb, loadc, vsel, asel, bsel, loads, write, reset_pc, load_pc, addr_sel, mem_cmd, load_ir, load_addr);
    input reset, clk;
    input[2:0] opcode;
    input[1:0] op;
    output reg loada, loadb, loadc, asel, bsel, loads, write, load_ir, load_pc, reset_pc, addr_sel, load_addr;
    output reg[1:0] mem_cmd;
    output reg[1:0] nsel, vsel;

    reg[4:0] state, next_state;

    // Setting next state
    always_comb begin

        case(state) 
            RST: next_state = IF1; //RST -> IF1
            IF1: next_state = IF2; // IF1 -> IF2
            IF2: next_state = UpdatePC; // IF2 -> UpdatePC
            UpdatePC: begin
                if ((opcode == 3'b110) & (op == 2'b10)) // Wait -> Move_Imm: for MOV Rn,#<im8> (s & opcode = 3'b110 & op = 2'b10)
                    next_state = Move_Imm;
                else if ((opcode == 3'b110) & (op == 2'b00)) // Wait -> LoadB: for MOV Rd,Rm{,<sh_op>} (s & (opcode == 3'b110) & (op == 2'b00)
                    next_state = LoadB;
                else if ((opcode == 3'b101)|| (opcode == 3'b011) || (opcode == 3'b100)) // Wait -> Loada: for ADD, CMP, AND, MVN, LDR, STR
                    next_state = LoadA;
                else if((opcode == 3'b111)) // go to halt stage to not upgrade PC and wait for reset
                    next_state = Halt;
                else
                    next_state = RST;
            end 
            LoadA: begin
                if (opcode == 3'b101)
                    next_state = LoadB; // LoadA -> LoadB: will occur for all instructions
                else    
                    next_state = LoadC3; // LoadA -> LoadC: for LDR and STR instructions
            end
            LoadB: begin
                if(opcode == 3'b110) // LoadB -> LoadC1: for MOV Rd,Rm{,<sh_op>} instruction (opcode == 3'b110)
                    next_state = LoadC1;
                else if (opcode == 3'b101 & op == 2'b01) // LoadB -> Status: For CMP instruction (opcode == 3'b101 & op == 2'b01)
                    next_state = Status;
                else 
                    next_state = LoadC2; // LoadB -> LoadC2: for ADD, AND, MVN Instructions
            end
            LoadB2: next_state = LoadC4;
            LoadC1: next_state = WriteBack; // LoadC1 -> WriteBack: always occurs for  MOV Rd,Rm{,<sh_op>}
            LoadC2: next_state = WriteBack; // LoadC2 -> WriteBack: always occurs for  ADD, AND, and MVN Instructions
            LoadC3: begin
                if (opcode == 3'b011) 
                    next_state = LoadAddr; // LoadC3 -> LoadAddr: for LDR instruction
                else
                    next_state = StoreAddr; // LoadC3 -> StoreAddr: for STR instruction
            end
            LoadC4: next_state = WaitRAM2; // LoadC4 -> WaitRAM2
            LoadAddr: next_state = WaitRAM1; // LoadAddr -> WaitRAM1
            WaitRAM1: next_state = WriteAddr; // WaitRAM1 -> WriteAddr
            StoreAddr: next_state = LoadB2;// StoreAddr -> LoadB2
            
            WaitRAM2: next_state = IF1; // WaitRAM2 -> IF1
            WriteAddr: next_state = IF1; // WriteAddr -> IF1
            WriteBack: next_state = IF1; // WriteBack -> IF1: always occurs for ADD, AND, MVN, and MOV Rd,Rm{,<sh_op>} instructions
            Move_Imm: next_state = IF1;  // Move_Imm -> IF1: always occurs for MOV Rn,#<im8>
            Status: next_state = IF1; // Status -> IF1: always occurs for CMP
            Halt: next_state = Halt; // Halt loops back on itself until reset
            default: next_state = IF1;
        endcase
    end

    // assign state
    always_ff @(posedge clk) begin
        if (reset) begin
            state <= RST;
        end else
            state <= next_state;  
    end

    // Setting State Outputs
    always_comb begin
        nsel = 2'b00;
        loada = 0;
        loadb = 0;
        loadc = 0;
        vsel = 2'b00;
        asel = 0;
        bsel = 0;
        loads = 0;
        write = 0;
        reset_pc = 0;
        load_pc = 0;
        addr_sel = 0;
        load_ir = 0;
        mem_cmd = `MNONE;
        load_addr = 0;

        case(state)

            // Resets PC to 0.
            RST: begin
                reset_pc = 1;
                load_pc = 1;
            end

            //mem_addr = PC 
            IF1: begin
                addr_sel = 1;
                mem_cmd = `MREAD;
            end
            
            // Changes instruction module input
            IF2: begin
                addr_sel = 1;
                load_ir = 1;
                mem_cmd = `MREAD;
            end

            UpdatePC: load_pc = 1;

            // Reads data from active register into load enable A (loada)
            // loada = 1, nsel = 2'b00 (Rn)
            LoadA: begin
                loada = 1;
            end

            // Reads data from active register into load enable B (loadb)
            // loadb = 1, nsel = 2'b10 (Rm)
            LoadB: begin
                nsel = 2'b10;
                loadb = 1;
            end

            // Reads data from active register into load enable B (loadb)
            // loadb = 1, nsel = 2'b10 (Rd)
            LoadB2: begin
                nsel = 2'b01;
                loadb = 1;
            end

            // Loads data from ALU output into load enable C (loadc). For LoadC1, asel = 1, meaning ALU output = data from loadb.
            // Used for MOV Rd, Rm {,<sh_op>} instruction
            // loadc, asel = 1
            LoadC1: begin
                loadc = 1;
                asel = 1;
            end

            // Loads data from ALU output into load enable C. For LoadC2, asel = 0, meaning ALU output is determined by loada, loadb, and ALUop.
            // loadc = 1
            LoadC2: begin
                loadc = 1;
            end

            // Loads data from ALU output into load enable C using sximm5 input. 
            //bsel = 1, loadc = 1
            LoadC3: begin
                bsel = 1;
                loadc = 1;
            end

            //  Loads data from ALU output into load enable C. Aout = 16'd0.
            LoadC4: begin
                loadc = 1;
                asel = 1;
            end

            // Enables Address load enable
            StoreAddr: begin 
                load_addr = 1;
            end

            // Sets mem_cmd to read and writes data from memory into register
            WriteAddr: begin
                write = 1;
                nsel = 2'b01;
                mem_cmd = `MREAD;
            end
            
            // Enables Address load enable
            LoadAddr: begin
                load_addr = 1;
            end

            // Writes output data into destination register
            // vsel = 1'b11, nsel = 2'b01 (Rd), write = 1
            WriteBack: begin
                nsel = 2'b01;
                vsel = 2'b11;
                write = 1;
            end

            // Used CMP instruction. Writes ALU output to status load enable.
            // loads = 1
            Status: begin
                loads = 1;
            end

            // Writes immediate value into destination register.
            // vsel = 2'b01, write = 1
            Move_Imm: begin
                vsel = 2'b01;
                write = 1;
            end
            
            // Sets mem_cmd to write.
            WaitRAM2: begin
                mem_cmd = `MWRITE;
            end

    
        endcase
    end


endmodule