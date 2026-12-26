`timescale 1ns/1ps
module digital_controller (
    input wire clk, reset, enable, input_a, input_b,
    output reg expected_output
);
    always @(posedge clk)
        if (reset) expected_output <= 1'b0;
        else       expected_output <= enable & input_a & input_b;
endmodule
