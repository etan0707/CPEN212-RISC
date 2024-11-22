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

module controller_tb();

    reg s, reset, clk, err;
    reg[2:0] opcode;
    reg[1:0] op;
    wire w, loada, loadb, loadc, asel, bsel, loads, write;
    wire[1:0] nsel, vsel;

    task check;
    input exp_w;
    input [1:0] exp_nsel;
    input exp_loada, exp_loadb, exp_loadc;
    input [1:0] exp_vsel;
    input exp_asel, exp_bsel, exp_loads, exp_write;

    input [2:0] exp_state;
    

    begin
      if( w !== exp_w) begin
        $display("Error w is %b, expected %b", w, exp_w);
        err = 1'b1;
      end

      if( loada !== exp_loada) begin
        $display("Error loada is %b, expected %b", loada, exp_loada);
        err = 1'b1;
      end

      if( loadb !== exp_loadb) begin
        $display("Error loadb is %b, expected %b", loadb, exp_loadb);
        err = 1'b1;
      end

      if( loadc !== exp_loadc) begin
        $display("Error loadc is %b, expected %b", loadc, exp_loadc);
        err = 1'b1;
      end

      if( asel !== exp_asel) begin
        $display("Error asel is %b, expected %b", asel, exp_asel);
        err = 1'b1;
      end

      if( bsel !== exp_bsel) begin
        $display("Error bsel is %b, expected %b", bsel, exp_bsel);
        err = 1'b1;
      end

      if( loads !== exp_loads) begin
        $display("Error loads is %b, expected %b", loads, exp_loads);
        err = 1'b1;
      end

      if( write !== exp_write) begin
        $display("Error write is %b, expected %b", write, exp_write);
        err = 1'b1;
      end

      if( nsel !== exp_nsel) begin
        $display("Error nsel is %b, expected %b", nsel, exp_nsel);
        err = 1'b1;
      end

      if( vsel !== exp_vsel) begin
        $display("Error vsel is %b, expected %b", vsel, exp_vsel);
        err = 1'b1;
      end

      if (controller_tb.DUT.state !== exp_state) begin
        $display("Error state is %b, expected %b", controller_tb.DUT.state, exp_state);
      end
    end
  endtask : check

    controller DUT(s, reset, clk, opcode, op, nsel, w, loada, loadb, loadc, vsel, asel, bsel, loads, write);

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
        reset = 1'b1;
        #10;
        reset = 1'b0;
        // check if in wait state
        $display("TEST 1 - Checking Intial State (Wait)"); // Checking in Wait after reset (w = 1)
        check(1,0,0,0,0,0,0,0,0,0, Wait);
            
        // set Mov <im8>
        s = 1;
        opcode = 3'b110;
        op = 2'b10;
        #10;
        $display("TEST 2 - Checking in Move_Imm"); // Wait -> Move_Imm (vsel = 2'b01, write = 1)
        check(0,0,0,0,0,2'b01,0,0,0,1, Move_Imm); 
        
        // reset
        reset = 1;
        s = 0;
        #10;
        reset = 0;
        $display("TEST 3 - Checking Reset State (Wait)"); // Checking in Wait after reset (w = 1)
        check(1,0,0,0,0,0,0,0,0,0, Wait);

        // set to LoadA
        s = 1;
        opcode = 3'b101;
        op = 2'b01;
        #10;
        $display("TEST 4 - Checking in LoadA"); //Wait -> LoadA (loada = 1)
        check(0,0,1,0,0,0,0,0,0,0, LoadA);

        #10;

        //Check in Loadb
        $display("TEST 5 - Checking LoadA to LoadB"); // LoadA -> LoadB (loadb = 1)
        check(0,2'b10,0,1,0,0,0,0,0,0, LoadB);

        #10;
        $display("TEST 6 - Checking LoadB to Status"); // LoadB -> Status (loads = 1)
        check(0,0,0,0,0,0,0,0,1,0,Status);

        // reset
        reset = 1'b1;
        s = 0;
        #10;
        reset = 0;

        // set to LoadB
        s = 1;
        opcode = 3'b110;
        op = 00;
        #10;
        $display("TEST 7 - Checking in LoadB"); // Wait -> LoadB (loadb = 1)
        check(0,2'b10,0,1,0,0,0,0,0,0, LoadB);

        #10;

        $display("TEST 8 - Checking LoadB to LoadC1"); // LoadB -> LoadC1 (loadc, asel = 1)
        check(0,0,0,0,1,0,1,0,0,0,LoadC1);

        #10;
        $display("TEST 9 - Checking LoadC1 to WriteBack"); // LoadC -> WriteBack (vsel = 1'b11, nsel = 2'b01, write = 1)
        check(0,2'b01,0,0,0,2'b11,0,0,0,1, WriteBack);

        #10;
        $display("TEST 10 - Checking Reset State (Wait)"); // WriteBack -> Wait (w = 1)
        check(1,0,0,0,0,0,0,0,0,0, Wait);

        // set to LoadA
        s = 1;
        opcode = 3'b101;
        op = 00;
        #10;
        $display("TEST 11 - Checking in LoadA"); // Write -> LoadA (loada = 1)
        check(0,0,1,0,0,0,0,0,0,0, LoadA);

        #10;

        //Should be in load B

        #10;

        $display("TEST 12 - Checking LoadB to LoadC2"); // LoadB -> LoadC2 (loadc = 1)
        check(0,0,0,0,1,0,0,0,0,0, LoadC2);

        #10;

        $display("TEST 13 - Checking LoadC2 to WriteBack"); // LoadC2 -> WriteBack (vsel = 1'b11, nsel = 2'b01, write = 1)
        check(0,2'b01,0,0,0,2'b11,0,0,0,1, WriteBack);

        if (err) $display("**FAILED**");
        else $display("*PASSED**");

        $stop;
    end
endmodule