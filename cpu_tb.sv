typedef enum bit[2:0] { 
    REG0,
    REG1,
    REG2,
    REG3,
    REG4,
    REG5,
    REG6,
    REG7
 } registers;

module cpu_tb();

    reg clk, reset, s, load, err;
    reg [15:0] in;
    wire [15:0] out;
    wire N, V, Z, w;

    cpu DUT (clk,reset,s,load,in,out,N,V,Z,w);

    task check;
        input[2:0] exp_reg; // register
        input[15:0] exp_value; // value inside register
        input[15:0] exp_out; // output from datapath
        
        case (exp_reg)
        REG0 : begin
            if (cpu_tb.DUT.DP.REGFILE.R0 !== exp_value) begin
                $display("Wrong value in R0: %d, expected: %d",cpu_tb.DUT.DP.REGFILE.R0, exp_value );
                err = 1'b1;
            end
        end
        REG1 : begin
            if (cpu_tb.DUT.DP.REGFILE.R1 !== exp_value) begin
                $display("Wrong value in R1: %d, expected: %d",cpu_tb.DUT.DP.REGFILE.R1, exp_value );
                err = 1'b1;
            end

        end
        REG2 : begin
            if (cpu_tb.DUT.DP.REGFILE.R2 !== exp_value) begin
                $display("Wrong value in R2: %d, expected: %d",cpu_tb.DUT.DP.REGFILE.R2, exp_value );
                err = 1'b1;
            end

        end
        REG3 : begin
            if (cpu_tb.DUT.DP.REGFILE.R3 !== exp_value) begin
                $display("Wrong value in R3: %d, expected: %d",cpu_tb.DUT.DP.REGFILE.R3, exp_value );
                err = 1'b1;
            end

        end
        REG4 : begin
            if (cpu_tb.DUT.DP.REGFILE.R4 !== exp_value) begin
                $display("Wrong value in R4: %d, expected: %d",cpu_tb.DUT.DP.REGFILE.R4, exp_value );
                err = 1'b1;

            end
        end
        REG5 : begin
            if (cpu_tb.DUT.DP.REGFILE.R5 !== exp_value) begin
                $display("Wrong value in R5: %d, expected: %d",cpu_tb.DUT.DP.REGFILE.R5, exp_value );
                err = 1'b1;
            end
        end
        REG6 : begin
            if (cpu_tb.DUT.DP.REGFILE.R6 !== exp_value) begin
                $display("Wrong value in R6: %d, expected: %d",cpu_tb.DUT.DP.REGFILE.R6, exp_value );
                err = 1'b1;

            end
        end
        REG7 : begin
            if (cpu_tb.DUT.DP.REGFILE.R7 !== exp_value) begin
                $display("Wrong value in R7: %d, expected: %d",cpu_tb.DUT.DP.REGFILE.R7, exp_value );
                err = 1'b1;
            end
        end
        endcase

        if (out !== exp_out) begin
            $display("Wrong output: %d, expected: %d", out,exp_out);
                err = 1'b1;
        end
    endtask
        
        

    initial begin
        clk = 1'b0;
        #5;
        forever begin
            clk = 1'b1;
            #5;
            clk = 1'b0;
            #5;
        end
    end

    initial begin
        err = 0;
        reset = 1; s = 0; load = 0; in = 16'b0;
        #10;
        reset = 0; 
        #10;

        $display("=========== MOV Rn,#<im8>  ===========");
        // MOV R0, #48
        in = 16'b110_10_000_001_10_000;
        load = 1;
        #10;
        load = 0;
        s = 1;
        #10
        s = 0;
        @(posedge w); // wait for w to go high again
        #10;
        $display("Test 1 - MOV R0, #48"); // MOV R0, #48: Expect R4 = 16'd48, out = x
        if (cpu_tb.DUT.DP.REGFILE.R0 !== 16'd48) begin
                $display("Wrong value in R0: %d, expected: %d",cpu_tb.DUT.DP.REGFILE.R0, 16'd48 );
                err = 1'b1;
        end


        @(negedge clk); // wait for falling edge of clock before changing inputs
        // MOV R1, #2
        in = 16'b110_10_001_000_00_010;
        load = 1;
        #10;
        load = 0;
        s = 1;
        #10
        s = 0;
        @(posedge w); // wait for w to go high again
        #10;
        $display("Test 2 - MOV R1, #2"); // MOV R1, #2: Expect R1 = 16'b0000000000000010, out = x
        check(REG1, 16'b0000000000000010, {16{1'bx}});


        @(negedge clk); // wait for falling edge of clock before changing inputs
        // MOV R3, #-2
        in = 16'b110_10_011_11111110;
        load = 1;
        #10;
        load = 0;
        s = 1;
        #10
        s = 0;
        @(posedge w); // wait for w to go high again
        #10;
        $display("Test 3 - MOV R3, #-2"); // MOV R3, #-2: Expect R3 = 16'b1111111111111110, out = x
        check(REG3, 16'b1111111111111110, {16{1'bx}});


        $display("=========== MOV Rd, Rm {,<sh_op>} ===========");

        @(negedge clk); // wait for falling edge of clock before changing inputs
        // MOV R4, R1
        in = 16'b110_00_000_100_00_001;
        load = 1;
        #10;
        load = 0;
        s = 1;
        #10
        s = 0;
        @(posedge w); // wait for w to go high again
        #10;
        $display("Test 1 - MOV R4, R1"); //MOV R4, R1: Expect R4 = R1 = 16'b0000000000000010 = out
        check(REG4, 16'b0000000000000010, 16'b0000000000000010);

        @(negedge clk); // wait for falling edge of clock before changing inputs
        //MOV R5, R1, LSL #1
        in = 16'b1100000010101001;
        load = 1;
        #10;
        load = 0;
        s = 1;
        #10
        s = 0;
        @(posedge w); // wait for w to go high again
        #10;
        $display("Test 2 - MOV R5, R1, LSL #1"); //MOV R5, R1, LSL #1: Expect R5 = R1 * 2 = 16'b0000000000000100 = out
        check(REG5, 16'b0000000000000100, 16'b0000000000000100);

        @(negedge clk); // wait for falling edge of clock before changing inputs
        //MOV R5, R1, LSR #1
        in = 16'b1100000001010001;
        load = 1;
        #10;
        load = 0;
        s = 1;
        #10
        s = 0;
        @(posedge w); // wait for w to go high again
        #10;
        $display("Test 3 - MOV R2, R1, LSR #1");  //MOV R5, R1, LSR #1: Expect R2 = R1 / 2 = 16'b0000000000000001 = out
        check(REG2, 16'b0000000000000001, 16'b0000000000000001);

        @(negedge clk); // wait for falling edge of clock before changing inputs
        // MOV R6, R3, ASR #1
        in = 16'b110_00_000_110_11_011;
        load = 1;
        #10;
        load = 0;
        s = 1;
        #10
        s = 0;
        @(posedge w); // wait for w to go high again
        #10;
        $display("Test 4 - MOV R6, R3, ASR #1"); // MOV R6, R3, ASR #1: Expect R6 = 16'b1111111111111111 = out
        check(REG6, 16'b1111111111111111, 16'b1111111111111111);


        $display("==========ADD Rd,Rn,Rm{,<sh_op>}==========");

        @(negedge clk); 
        // Add R2, R1, R0 -> R2 = 48 + 2 = 50
        in = 16'b101_00_001_010_00_000;
        load = 1;
        #10;
        load = 0;
        s = 1;
        #10
        s = 0;
        @(posedge w);
        #10;
        $display("Test 1 - Add R2, R1, R0"); // Add R2, R1, R0: Expect R2 = 48 + 2 = d'50 = out
        check(REG2, 16'd50, 16'd50);

        @(negedge clk); 
        // Add R7, R1, R3 -> R7 = 2 + (-2) = 0
        in = 16'b101_00_001_111_00_011;
        load = 1;
        #10;
        load = 0;
        s = 1;
        #10
        s = 0;
        @(posedge w);
        #10;
        $display("Test 2 - Add R7, R1, R3"); // Add R7, R1, R3: Expect R7 = 2 + (-2) = 0 = out
        check(REG7, 16'b0, 16'b0);

        @(negedge clk); // wait for falling edge of clock before changing inputs
        // Add R4, R0, R3, LSL #1 -> R4 = 48 + 2(-2) = 44
        in = 16'b101_00_000_100_01_011;
        load = 1;
        #10;
        load = 0;
        s = 1;
        #10
        s = 0;
        @(posedge w); // wait for w to go high again
        #10;
        $display("Test 3 - Add R4, R0, R3, LSL #1"); // ADD R4, R0, R3, LSL #1: Expect R4 = 48 - 2*2 = 16'd44 = out
        check(REG4, 16'd44, 16'd44);


        $display("=========CMP Rn,Rm{,<sh_op>}==========");

        @(negedge clk); // wait for falling edge of clock before changing inputs
        //CMP R1 (2), R3 (-2) -> 2 - (-2) = 4
        in = 16'b101_01_001_000_00_011;
        load = 1;
        #10;
        load = 0;
        s = 1;
        #10
        s = 0;
        @(posedge w); // wait for w to go high again
        #10;
        $display("Test 1 - CMP R1, R3"); // CMP R1 (2), R3 (-2): Expect Z = 0, N = 0, V = 0 (ALU output = 4)

        if (Z !== 0) begin $display("Z = %b, expected: %b",Z, 1'b0); err = 1; end
        if (N !== 0) begin $display("N = %b, expected: %b",N, 1'b0); err = 1; end
        if (V !== 0) begin $display("V = %b, expected: %b",V, 1'b0); err = 1; end


        //MOV R4, #2
        in = 16'b110_10_100_00000010;
        load = 1;
        #10;
        load = 0;
        s = 1;
        #10
        s = 0;
        @(posedge w); // wait for w to go high again
        #10;

        @(negedge clk); // wait for falling edge of clock before changing inputs
        // CMP R1, R4 (same value) -> 2 - 2 = 0
        in = 16'b101_01_001_000_00_100;
        load = 1;
        #10;
        load = 0;
        s = 1;
        #10
        s = 0;
        @(posedge w); // wait for w to go high again
        #10;
        $display("Test 2 - CMP R1, R4"); // CMP R1, R4: Expect Z = 1, N = 0, V = 0 (ALU output = 0)
        if (Z !== 1) begin $display("Z = %b, expected: %b",Z, 1'b1); err = 1; end
        if (N !== 0) begin $display("N = %b, expected: %b",N, 1'b0); err = 1; end
        if (V !== 0) begin $display("V = %b, expected: %b",V, 1'b0); err = 1; end

        @(negedge clk); // wait for falling edge of clock before changing inputs
        //CMP R1 (2), R0 (48) -> 2 - 48 = -46
        in = 16'b101_01_001_000_00_000;
        load = 1;
        #10;
        load = 0;
        s = 1;
        #10
        s = 0;
        @(posedge w); // wait for w to go high again
        #10;
        $display("Test 3 - CMP R1, R0"); //CMP R1 (2), R0 (48): Expect Z = 0, N = 1, V = 1 (ALU output = 2 - 48 = -46) 

        if (Z !== 0) begin $display("Z = %b, expected: %b",Z, 1'b0); err = 1; end
        if (N !== 1) begin $display("N = %b, expected: %b",N, 1'b1); err = 1; end
        if (V !== 1) begin $display("V = %b, expected: %b",V, 1'b1); err = 1; end


        $display("==========AND Rd,Rn,Rm{,<sh_op>}==========");


        @(negedge clk); // wait for falling edge of clock before changing inputs
        // AND R5, R4, R1 (same value)
        in = 16'b101_10_100_101_00_001;
        load = 1;
        #10;
        load = 0;
        s = 1;
        #10
        s = 0;
        @(posedge w); // wait for w to go high again
        #10;
        $display("Test 1 - AND R5, R4, R1"); // AND R5, R4, R1: Expect R5 = 16'b...0010 & 16'b...0010 = 16'b...0010 = out
        check(REG5, 16'd2, 16'd2);


        @(negedge clk); // wait for falling edge of clock before changing inputs
        // AND R6, R4, R2 (diff value)
        in = 16'b101_10_100_110_00_010;
        load = 1;
        #10;
        load = 0;
        s = 1;
        #10
        s = 0;
        @(posedge w); // wait for w to go high again
        #10;
        $display("Test 2 - AND R6, R4, R2"); // AND R6, R4, R2: Expect R6 = 16'b...111 & 16'b...0010 = 16'b..0010 = out
        check(REG6, 16'd2, 16'd2);

        @(negedge clk); // wait for falling edge of clock before changing inputs
        // AND R6, R4, R4 (Same value with shift)
        in = 16'b101_10_100_110_01_100;
        load = 1;
        #10;
        load = 0;
        s = 1;
        #10
        s = 0;
        @(posedge w); // wait for w to go high again
        #10;
        $display("Test 3 - AND R6, R4, R4, LSL #1"); // AND R6, R4, R4, LSL #1: Expect R6 = 16'b...0010 & 16'b...0100 = 16'b...0000 = out
        check(REG6, 16'd0, 16'd0);

        
        $display("==========MVN Rd,Rm{,<sh_op>}==========");

        @(negedge clk); // wait for falling edge of clock before changing inputs
        // MVN R4, R4
        in = 16'b101_11_000_100_00_100;
        load = 1;
        #10;
        load = 0;
        s = 1;
        #10
        s = 0;
        @(posedge w); // wait for w to go high again
        #10;
        $display("Test 1 - MVN R4, R4");
        check(REG4, 16'b1111111111111101, 16'b1111111111111101); //  MVN R4, R4: Expect R6 = ~16'b...0010 = 16'b...11101 = out

        @(negedge clk); // wait for falling edge of clock before changing inputs
        // MVN R4, R1, LSL#1 
        in = 16'b101_11_000_100_01_001;
        load = 1;
        #10;
        load = 0;
        s = 1;
        #10
        s = 0;
        @(posedge w); // wait for w to go high again
        #10;
        $display("Test 2 - MVN R4, R1, LSL #1");
        check(REG4, 16'b1111111111111011, 16'b1111111111111011); // MVN R4, R1, LSL #1: Expect R4 = ~16'b...0100 = 16'b...1011 = out

        @(negedge clk); // wait for falling edge of clock before changing inputs
        // MVN R4, R3, LSR#1 
        in = 16'b101_11_000_100_10_011;
        load = 1;
        #10;
        load = 0;
        s = 1;
        #10
        s = 0;
        @(posedge w); // wait for w to go high again
        #10;
        $display("Test 3 - MVN R4, R3, LSR #1");
        check(REG4, 16'b1000000000000000, 16'b1000000000000000); // MVN R4, R3, LSR #1: Expect R4 = 16'b1000... = out

   
        if (err) $display("******FAILED******");
        else $display("*******PASSED*******");
        $stop;
        
    end



endmodule