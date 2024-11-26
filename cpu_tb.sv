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

    reg clk, reset, err;
    wire [15:0] mem_addr, write_data;
    wire[1:0] mem_cmd;
    reg[15:0] read_data;
 
    cpu DUT (clk,reset, mem_cmd, mem_addr, read_data, write_data ); 
   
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
        reset = 1;  read_data = 16'b0;
        #10;
        reset = 0; 
        #10;

        // PC        Binary                             Instruction                             
        // 00        1101000000000111                   MOV R0, #7                              
        // 01        1101000100000010                   MOV R1, #2                              
        // 02        1010000101001000                   ADD R2, R1, R0, LSL#1   

        read_data = 16'b1101000000000111; // first instruction

        #50;
        read_data = 16'b1101000100000010; // second instruction

        #50;
        read_data = 16'b1010000101001000; // third instruction

        #50;
        read_data = 16'b1110000000000000; // halt
        #100;

        // stored 7 in R0
        if (DUT.DP.REGFILE.R0 !== 16'd7) begin
            $display("Wrong value in R0: %d, expected: %d", DUT.DP.REGFILE.R0, 16'd7);
            err = 1'b1;
        end
        // stored 2 in R1
        if (DUT.DP.REGFILE.R1 !== 16'd2) begin
            $display("Wrong value in R1: %d, expected: %d", DUT.DP.REGFILE.R1, 16'd2);
            err = 1'b1;
        end
        // stored (2 + 2(7)) = 16 in R2
        if (DUT.DP.REGFILE.R2 !== 16'd16) begin
            $display("Wrong value in R2: %d, expected: %d", DUT.DP.REGFILE.R2, 16'd16);
            err = 1'b1;
        end


    if (err) $display("******FAILED******");
    else $display("*******PASSED*******");
    $stop;
        
    end



endmodule