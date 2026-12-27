`timescale 1ns/1ps

module tb_St;

logic clk;
logic rst;


logic [7:0] a_in;
logic [7:0] b_in;
logic [7:0] gcd;

St dut(
    .clk(clk),
    .rst(rst),
    .a_in(a_in),
    .b_in(b_in),
    .gcd(gcd)
);

always #5 clk = ~clk;

initial begin

    clk = 0;
    rst = 1;
    a_in = 0;
    b_in = 0;

    #15;
    rst = 0;
    
    

    a_in = 48;
    b_in = 18;
    #200;

    a_in = 40;
    b_in = 24;
    #200;

    a_in = 21;
    b_in = 15;
    #200;

    a_in = 255;
    b_in = 255;
    #200;

    a_in = 100;
    b_in = 25;
    #200;

    a_in = 7;
    b_in = 13;
    #200;

    $finish;

end

endmodule