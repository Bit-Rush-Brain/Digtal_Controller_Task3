`timescale 1ns/1ps

module digital_controller_tb;
    reg  clk = 0;
    reg  reset, enable, input_a, input_b;
    wire expected_output;

    integer i;
    integer fails = 0;
    reg [7:0] tens, ones;

    digital_controller dut (
        .clk(clk), .reset(reset), .enable(enable),
        .input_a(input_a), .input_b(input_b),
        .expected_output(expected_output)
    );

    always #5 clk = ~clk;

    // Drive one case, wait one clock period, compare
    task apply(input [23:0] case_id, input [3:0] in, input exp);
        begin
            {reset, enable, input_a, input_b} = in;
            #10;
            if (expected_output !== exp) fails = fails + 1;
            $display("%s in=%b exp=%b obs=%b %s", case_id, in, exp,
                     expected_output,
                     (expected_output === exp) ? "PASS" : "FAIL");
        end
    endtask

    initial begin
        $dumpfile("dc.vcd");
        $dumpvars(0, digital_controller_tb);

        // T01..T16 from practice data: only T08 (0111) expects 1
        for (i = 0; i < 16; i = i + 1) begin
            tens = "0" + (i + 1) / 10;
            ones = "0" + (i + 1) % 10;
            apply({"T", tens, ones}, i, (i == 7));
        end

        // Missing/unknown input_a
        apply("M01", 4'b01x1, 1'bx);

        // Constraint: reset overrides enable
        apply("C00", 4'b0111, 1'b1);
        apply("C01", 4'b1111, 1'b0);

        $display("Failures: %0d", fails);
        $finish;
    end
endmodule
