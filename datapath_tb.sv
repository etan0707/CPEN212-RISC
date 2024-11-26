module datapath_tb();

    reg clk, loada, loadb, asel, bsel, loadc, loads, write, err;
    reg[1:0] vsel;
    reg[2:0] readnum, writenum;
    reg[1:0] shift, ALUop;
    reg[15:0] mdata, sximm8, pc,c, sximm5;
    wire[15:0] datapath_out;
    wire N, V, Z;

    assign pc = {16{1'b0}};
    
    datapath DUT (clk, readnum, vsel, loada, loadb, shift, asel, bsel, ALUop, loadc, loads, writenum, write, mdata, sximm8, sximm5, pc, c, N, V, Z, datapath_out);
    

    initial begin
        clk = 1'b0; #5;
        // rising edge on 5, 15, 25, ...
        forever begin
            clk = 1'b1; #5;
            clk = 1'b0; #5;
        end
    end

    initial begin
        err = 1'b0;

        // Load an immediate value into R0 (48)
        sximm8 = 16'b0000000000110000;
        write = 1; vsel= 2'b01; loada=0; loadb=0; asel=0; bsel=0; loadc=0; loads=0;
        readnum = 0; writenum= 3'b000;
        shift = 0; ALUop=0; c = 0;
        #10;

        $display("Mov R0, #48");
        if (datapath_tb.DUT.REGFILE.R0 !== 16'd48) begin
            $display("Wrong value in R0: %d, expected: %d",datapath_tb.DUT.REGFILE.R0, 16'd48);
                err = 1'b1;
        end

        //Load an imm value into R1 (2)
        #10;
        sximm8 = 16'b0000000000000010;
        writenum = 3'b001;
        vsel = 2'b01; 
        write = 1;    
        #10;
        write = 0;
        $display("Mov R1, #2");
        if (datapath_tb.DUT.REGFILE.R1 !== 16'd2) begin
            $display("Wrong value in R1: %d, expected: %d",datapath_tb.DUT.REGFILE.R1, 16'd2);
                err = 1'b1;
        end

        // Load R0 value into loada
        #10;
        readnum = 3'b000;
        loada = 1;
        #10;
        loada = 0;

        // Load R1 value into loadb
        #10;
        readnum = 3'b001;
        loadb = 1;
        #10;
        loadb = 0;
        
        // shift + alu operation
        bsel = 0;
        asel = 0;
        shift = 2'b01; // LSL#1
        ALUop = 2'b00; // ADD
        loadc = 1;
        #10;
        loadc = 0;

        // Check output  -> 48 + 2(2) = 52
        $display("Checking output: ADD R3, R0, R1, LSL#1");
        if (datapath_out !== 16'd52) begin
            $display("Wrong value out: %d, expected: %d",datapath_out, 16'd52);
                err = 1'b1;
        end
    

        // Check status flags (N = 0, V = 0, Z = 0)
        #10;
        loads = 1;
        #10;
        loads = 0;
        $display("Check N flag");
        if (N !== 1'b0) begin
            $display("Wrong value N: %d, expected: %d",N, 1'b0);
                err = 1'b1;
        end
        $display("Check V flag");
        if (V !== 1'b0) begin
            $display("Wrong value V: %d, expected: %d",V, 1'b0);
                err = 1'b1;
        end
        $display("Check Z flag");
        if (Z!== 1'b0) begin
            $display("Wrong value Z: %d, expected: %d",Z, 1'b0);
                err = 1'b1;
        end
        #10;

        // Load output into register R3
        write = 1; vsel= 2'b11; loada=0; loadb=0; asel=0; bsel=0; loadc=0; loads=0;
        readnum = 0; writenum= 3'b011;
        shift = 0; ALUop=0;
        c = datapath_out;
        #10;
        $display("Writing to reg: ADD R3, R0, R1, LSL#1");
        if (datapath_tb.DUT.REGFILE.R3 !== 16'd52) begin
            $display("Wrong value in R3: %d, expected: %d",datapath_tb.DUT.REGFILE.R3, 16'd52);
                err = 1'b1;
        end

    
        //Load an imm value into R4 (-2)
        #10;
        sximm8 = 16'b1111111111111110;
        writenum = 3'b100;
        vsel = 2'b01; 
        write = 1;    
        #10;
        write = 0;
        $display("MOV R4, #-2");
        if (datapath_tb.DUT.REGFILE.R4 !== 16'b1111111111111110) begin
            $display("Wrong value in R4: %d, expected: %d",datapath_tb.DUT.REGFILE.R4, 16'b1111111111111110);
                err = 1'b1;
        end

        // Load R4 value into loada
        #10;
        readnum = 3'b100;
        loada = 1;
        #10;
        loada = 0;

        // Load R0 value into loadb
        #10;
        readnum = 3'b000;
        loadb = 1;
        #10;
        loadb = 0;

        // shift + alu operation
        bsel = 0;
        asel = 0;
        shift = 2'b10; // LSR#1
        ALUop = 2'b01; // SUB/CMP
        loadc = 1;
        #10;
        loadc = 0;

        // Check output  -> -2 - (48)/2 = -26
        $display("Checking output: SUB R5, R4, R0,LSR#1");
        if (datapath_out !== 16'b1111111111100110) begin
            $display("Wrong value out: %d, expected: %d",datapath_out, 16'b1111111111100110);
                err = 1'b1;
        end

        // Check status flags (N = 1, V = 0, Z = 0)
        #10;
        loads = 1;
        #10;
        loads = 0;
        $display("Check N flag");
        if (N !== 1'b1) begin
            $display("Wrong value N: %d, expected: %d",N, 1'b1);
                err = 1'b1;
        end
        $display("Check V flag");
        if (V !== 1'b0) begin
            $display("Wrong value V: %d, expected: %d",V, 1'b0);
                err = 1'b1;
        end
        $display("Check Z flag");
        if (Z!== 1'b0) begin
            $display("Wrong value Z: %d, expected: %d",Z, 1'b0);
                err = 1'b1;
        end
        #10;

        // Load output into register R5
        write = 1; vsel= 2'b11; loada=0; loadb=0; asel=0; bsel=0; loadc=0; loads=0;
        readnum = 0; writenum= 3'b101;
        shift = 0; ALUop=0;
        c = datapath_out;
        #10;
        $display("Writing to reg: SUB R5, R4, R0,LSR#1");
        if (datapath_tb.DUT.REGFILE.R5 !== 16'b1111111111100110) begin
            $display("Wrong value in R5: %d, expected: %d",datapath_tb.DUT.REGFILE.R5, 16'b1111111111100110);
                err = 1'b1;
        end

        // Load R1 value into loada
        #10;
        readnum = 3'b001;
        loada = 1;
        #10;
        loada = 0;

        // Load R1 value into loadb
        #10;
        readnum = 3'b001; 
        loadb = 1;
        #10;
        loadb = 0;
        

        // shift + alu operation
        bsel = 0;
        asel = 0;
        shift = 2'b00; 
        ALUop = 2'b01; // SUB/CMP
        loadc = 1;
        #10;
        loadc = 0;

        // Check status flags (N = 0, V = 0, Z = 1)
        #10;
        loads = 1;
        #10;
        loads = 0;
        $display("Check N flag");
        if (N !== 1'b0) begin
            $display("Wrong value N: %d, expected: %d",N, 1'b0);
                err = 1'b1;
        end
        $display("Check V flag");
        if (V !== 1'b0) begin
            $display("Wrong value V: %d, expected: %d",V, 1'b0);
                err = 1'b1;
        end
        $display("Check Z flag");
        if (Z!== 1'b1) begin
            $display("Wrong value Z: %d, expected: %d",Z, 1'b1);
                err = 1'b1;
        end
        #10;

        // shift + alu operation
        bsel = 0;
        asel = 0;
        shift = 2'b00; 
        ALUop = 2'b10; // AND
        loadc = 1;
        #10;
        loadc = 0;

        // Check output
        $display("Checking output: AND R1, R1");
        if (datapath_out !== 16'd2) begin
            $display("Wrong value out: %d, expected: %d",datapath_out, 16'd2);
                err = 1'b1;
        end


        // shift + alu operation
        bsel = 0;
        asel = 1;
        shift = 2'b00; 
        ALUop = 2'b11; // NOT
        loadc = 1;
        #10;
        loadc = 0;

        // Check output
        $display("Checking output: NOT R1");
        if (datapath_out !== 16'b1111111111111101) begin
            $display("Wrong value out: %d, expected: %d",datapath_out, 16'b1111111111111101);
                err = 1'b1;
        end

        // Load output into register R7
        write = 1; vsel= 2'b11; loada=0; loadb=0; asel=0; bsel=0; loadc=0; loads=0;
        readnum = 0; writenum= 3'b111;
        shift = 0; ALUop=0;
        c = datapath_out;
        #10;
        $display("Writing to reg: MVN R7, R1");
        if (datapath_tb.DUT.REGFILE.R7 !== 16'b1111111111111101) begin
            $display("Wrong value in R7: %d, expected: %d",datapath_tb.DUT.REGFILE.R7, 16'b1111111111111101);
                err = 1'b1;
        end


        //LAB 7 ADDITIONS:

        mdata = 16'h1;
        writenum = 3'b111;

        #10;

        vsel = 00; write = 1;

        #10;
        $display("Writing to reg from mdata");
        if (datapath_tb.DUT.REGFILE.R7 !== 16'h1) begin
            $display("Wrong value in R7: %d, expected: %d",datapath_tb.DUT.REGFILE.R7, 16'h1);
                err = 1'b1;
        end

        readnum = 3'b111;
        loada = 1;
        #10;
        ALUop = 2'b00;
        bsel = 1;
        loadc = 1;
        sximm5 = 16'd5;

        #10; $display("Adding <#imm5>");
        if (datapath_out !== 16'd6) begin $display("Wrong output: %d, expected:", datapath_out, 16'd6); err = 1; end


        if (err) $display("======FAILED=======");
        else $display ("=======PASSED=======");
	
        $stop;
    end
endmodule