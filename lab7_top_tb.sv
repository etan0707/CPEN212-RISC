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
    StoreAddr
 } states;

module lab7_top_tb();

    reg [3:0] KEY;
    reg [9:0] SW;
    wire [9:0] LEDR; 
    wire [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;
    reg err;

    lab7_top DUT(KEY,SW,LEDR,HEX0,HEX1,HEX2,HEX3,HEX4,HEX5);

    initial forever begin
        KEY[0] = 0; #5;
        KEY[0] = 1; #5;
    end 

    initial begin
        err = 0;
        KEY[1] = 1'b0; // reset asserted

        if (DUT.MEM.mem[0] !== 16'b1101000000000111) begin err = 1; $display("FAILED: mem[0] wrong; T1"); $stop; end //MOV R0, #7
        if (DUT.MEM.mem[1] !== 16'b1101000100000010) begin err = 1; $display("FAILED: mem[1] wrong; T2"); $stop; end //MOV R1, #2
        if (DUT.MEM.mem[2] !== 16'b1010000101001000) begin err = 1; $display("FAILED: mem[2] wrong; T3"); $stop; end //ADD R2, R1, R0, LSL#1

        @(negedge KEY[0]); // wait until next falling edge of clock

        KEY[1] = 1'b1; // reset de-asserted, PC still undefined if as in Figure 4

        #10; // waiting for RST state to cause reset of PC

        // NOTE: your program counter register output should be called PC and be inside a module with instance name CPU
        if (DUT.CPU.PC !== 9'b0) begin err = 1; $display("FAILED: PC is not reset to zero. PC = %d and next_pc = %d", DUT.CPU.PC, DUT.CPU.next_pc); $stop;end

        @(posedge DUT.CPU.PC or negedge DUT.CPU.PC);  // wait here until PC changes; autograder expects PC set to 1 *before* executing MOV R0, #7

        if (DUT.CPU.PC !== 9'h1) begin err = 1; $display("FAILED: PC should be 1."); $stop;end

        @(posedge DUT.CPU.PC or negedge DUT.CPU.PC);  // wait here until PC changes; autograder expects PC set to 2 *after* executing MOV R0, #7

        if (DUT.CPU.PC !== 9'h2) begin err = 1; $display("FAILED: PC should be 2."); $stop;end
        if (DUT.CPU.DP.REGFILE.R0 !== 16'h7) begin err = 1; $display("FAILED: R0 should be 7."); $stop;end  // because MOV R0, X should have occurred

        @(posedge DUT.CPU.PC or negedge DUT.CPU.PC);  // wait here until PC changes; autograder expects PC set to 3 *after* executing MOV R1, #2

        if (DUT.CPU.PC !== 9'h3) begin err = 1; $display("FAILED: PC should be 3."); $stop;end
        if (DUT.CPU.DP.REGFILE.R1 !== 16'h2) begin err = 1; $display("FAILED: R1 should be 2."); $stop;end

        @(posedge DUT.CPU.PC or negedge DUT.CPU.PC);  // wait here until PC changes; autograder expects PC set to 4 *after* executing ADD R2, R1, R0, LSL#1

        if (DUT.CPU.PC !== 9'h4) begin err = 1; $display("FAILED: PC should be 4."); $stop;end
        if (DUT.CPU.DP.REGFILE.R2 !== 16'd16) begin err = 1; $display("FAILED: R2 should be 16. R2 = %d", DUT.CPU.DP.REGFILE.R2 );$stop; end

        if (err) $display ("FAIL");
        else $display ("PASS");

        $stop;
    end
endmodule


module lab7_top_tb2;
  reg [3:0] KEY;
  reg [9:0] SW;
  wire [9:0] LEDR; 
  wire [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;
  reg err;

  lab7_top DUT(KEY,SW,LEDR,HEX0,HEX1,HEX2,HEX3,HEX4,HEX5);

  initial forever begin
    KEY[0] = 0; #5;
    KEY[0] = 1; #5;
  end

  initial begin
    err = 0;
    KEY[1] = 1'b0; // reset asserted
    // check if program from Figure 6 in Lab 7 handout can be found loaded in memory
    if (DUT.MEM.mem[0] !== 16'b1101000000000101) begin err = 1; $display("FAILED: mem[0] wrong; please set data.txt using Figure 6"); $stop; end
    if (DUT.MEM.mem[1] !== 16'b0110000000100010) begin err = 1; $display("FAILED: mem[1] wrong; please set data.txt using Figure 6"); $stop; end
    if (DUT.MEM.mem[2] !== 16'b1101001000000110) begin err = 1; $display("FAILED: mem[2] wrong; please set data.txt using Figure 6"); $stop; end
    if (DUT.MEM.mem[3] !== 16'b1000001000100000) begin err = 1; $display("FAILED: mem[3] wrong; please set data.txt using Figure 6"); $stop; end
    if (DUT.MEM.mem[4] !== 16'b1110000000000000) begin err = 1; $display("FAILED: mem[4] wrong; please set data.txt using Figure 6"); $stop; end
    if (DUT.MEM.mem[7] !== 16'b1010101111001101) begin err = 1; $display("FAILED: mem[4] wrong; please set data.txt using Figure 6"); $stop; end

    @(negedge KEY[0]); // wait until next falling edge of clock

    KEY[1] = 1'b1; // reset de-asserted, PC still undefined if as in Figure 4

    #10; // waiting for RST state to cause reset of PC

    // NOTE: your program counter register output should be called PC and be inside a module with instance name CPU
    if (DUT.CPU.PC !== 9'b0) begin err = 1; $display("FAILED: PC is not reset to zero."); $stop; end

    @(posedge DUT.CPU.PC or negedge DUT.CPU.PC);  // wait here until PC changes; autograder expects PC set to 1 *before* executing MOV R0, X

    if (DUT.CPU.PC !== 9'h1) begin err = 1; $display("FAILED: PC should be 1."); $stop; end

    @(posedge DUT.CPU.PC or negedge DUT.CPU.PC);  // wait here until PC changes; autograder expects PC set to 2 *after* executing MOV R0, X

    if (DUT.CPU.PC !== 9'h2) begin err = 1; $display("FAILED: PC should be 2."); $stop; end
    if (DUT.CPU.DP.REGFILE.R0 !== 16'h5) begin err = 1; $display("FAILED: R0 should be 5."); $stop; end  // because MOV R0, X should have occurred


    // check the state transitions for LDR instruction
    @(posedge KEY[0]);
    if (DUT.CPU.CONTROLLER.state !== LoadA) begin err =1; $display("FAILED: State should be LoadA (%d), state = %d", LoadA, DUT.CPU.CONTROLLER.state); $stop; end

    @(posedge KEY[0]);
    if (DUT.CPU.CONTROLLER.state !== LoadC3) begin err =1; $display("FAILED: State should be LoadC3 (%d), state = %d", LoadC3, DUT.CPU.CONTROLLER.state); $stop; end

    @(posedge KEY[0]);
    if (DUT.CPU.CONTROLLER.state !== LoadAddr) begin err =1; $display("FAILED: State should be LoadAddr (%d), state = %d", LoadAddr, DUT.CPU.CONTROLLER.state); $stop; end

    @(posedge KEY[0]);
    
    @(posedge KEY[0]);
    if(DUT.enable !== 1) begin err = 1; $display("Enable not set :(, %b, mem_addr = %b, msel = %b, DA_out = %b, datapath_out = %b, mem_cmd = %b, rsel = %b", DUT.enable, DUT.mem_addr, DUT.msel, DUT.CPU.DA_out, DUT.CPU.datapath_out, DUT.mem_cmd, DUT.rsel); $stop; end

    if (DUT.CPU.CONTROLLER.state !== WriteAddr) begin err =1; $display("FAILED: State should be WriteAddr (%d), state = %d", WriteAddr, DUT.CPU.CONTROLLER.state); $stop; end
    if (DUT.CPU.mdata !== 16'hABCD) begin err = 1; $display("Failed: mdata should be = 0xABCD, but mdata = %d, read_data = %d, dout = %d, MEM.read_address = %d", DUT.CPU.mdata, DUT.read_data, DUT.dout, DUT.MEM.read_address); $stop; end;
    
    @(posedge KEY[0]);
    
    if (DUT.CPU.CONTROLLER.state !== IF1) begin err =1; $display("FAILED: State should be IF1 (%d), state = %d", IF1, DUT.CPU.CONTROLLER.state); $stop; end

    @(posedge DUT.CPU.PC or negedge DUT.CPU.PC);  // wait here until PC changes; autograder expects PC set to 3 *after* executing LDR R1, [R0]

    if (DUT.CPU.PC !== 9'h3) begin err = 1; $display("FAILED: PC should be 3."); $stop; end

    if (DUT.CPU.DP.REGFILE.R1 !== 16'hABCD) begin err = 1; $display("FAILED: R1 should be 0xABCD. Looks like your LDR isn't working. R1 = %d", DUT.CPU.DP.REGFILE.R1); $stop; end

    @(posedge DUT.CPU.PC or negedge DUT.CPU.PC);  // wait here until PC changes; autograder expects PC set to 4 *after* executing MOV R2, Y

    if (DUT.CPU.PC !== 9'h4) begin err = 1; $display("FAILED: PC should be 4."); $stop; end
    if (DUT.CPU.DP.REGFILE.R2 !== 16'h6) begin err = 1; $display("FAILED: R2 should be 6."); $stop; end

    @(posedge DUT.CPU.PC or negedge DUT.CPU.PC);  // wait here until PC changes; autograder expects PC set to 5 *after* executing STR R1, [R2]
   
    if (DUT.CPU.PC !== 9'h5) begin err = 1; $display("FAILED: PC should be 5."); $stop; end
    if (DUT.MEM.mem[6] !== 16'hABCD) begin err = 1; $display("FAILED: mem[6] wrong; looks like your STR isn't working"); $stop; end

    // NOTE: if HALT is working, PC won't change again...

    if (~err) $display("========PASSED========");
    $stop;
  end
endmodule


