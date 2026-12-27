`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04.06.2026 14:29:00
// Design Name: 
// Module Name: top
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////




module top (
    input  logic       clk,
    input  logic       rst,
    input  logic [7:0] a_in,
    input  logic [7:0] b_in,
    output logic [7:0] gcd
);

logic [7:0] a, b, c;
logic [2:0] shift_count;
logic load;
always_ff @(posedge clk or posedge rst) begin

    if (rst) begin
        a <= 0;
        b <= 0;
        gcd <= 0;
        shift_count <= 0;
        load <= 1;
    end

    else begin

        if (load) begin
            a <= a_in;
            b <= b_in;
            shift_count <= 0;
            load <= 0;
        end

        else if (~a[0] && ~b[0]) begin
            a <= a >> 1;
            b <= b >> 1;
            shift_count <= shift_count + 1;
        end

        else if (~a[0])
            a <= a >> 1;

        else if (~b[0])
            b <= b >> 1;

        else begin

            c = a - b;

            if (~c[7])
                a <= c >> 1;

            else
                b <= (-c) >> 1;

        end

        if (a == b) begin
            gcd <= a << shift_count;
            load <= 1;
        end
    end

end

///ila_0 ila_inst (
///#    .clk(clk),
///#    .probe0(gcd)/
///#);

endmodule
