/* verilator coverage_off */ 
module DSP_tb();

parameter OPERATION = "ADD";

logic clk, rst_n;
logic [17:0] A, B, D, adder_out;
logic [47:0] C;
logic [47:0] P;
logic [47:0] P_exp, mult_out;

int pass_count = 0;
int fail_count = 0;

DSP DUT(
    .clk  (clk),
    .rst_n(rst_n),
    .A    (A),
    .B    (B),
    .C    (C),
    .D    (D),
    .P    (P)
);


initial begin
    clk = 0;
    forever #1 clk = ~clk;
end

task check_result();
    if(!rst_n) begin
        P_exp = 0;
    end 
    repeat(4) @(negedge clk);
    if(P !== P_exp) begin
        $display("FAIL | A=%0d B=%0d D=%0d C=%0d | DUT P=%0d | EXP P=%0d",
                A, B, D, C, P, P_exp);
        fail_count++;
    end else begin
         $display("PASS | A=%0d B=%0d D=%0d C=%0d | P=%0d", A, B, D, C, P);
         pass_count++;
    end 
endtask


task assert_reset();
    rst_n = 0;
    check_result();
    rst_n = 1;
endtask

initial begin
    $dumpfile("DSP.vcd");
    $dumpvars(0,DSP_tb);

    A = 0; B = 0; C = 0; D = 0; rst_n = 0; 

    assert_reset;

    $display("\n--- Randomized inputs ---");
    repeat(1000) begin
        A = $random;
        B = $random;
        C = $random;
        D = $random;

        // A = 5;
        // B = 2;
        // C = 1;
        // D = 3;

        // Golden Model
        adder_out = B + D;
        mult_out = A * adder_out;
        P_exp = mult_out + C;
        check_result;
    end

    assert_reset;

    $display("\n=================================================");
    $display("  PASSED: %0d | FAILED: %0d", pass_count, fail_count);
    $display("=================================================");

    $finish;
end

endmodule

/* verilator coverage_on */
