/* verilator coverage_off */ 
module ALU_tb();

logic        clk, rst;
logic signed [3:0] A, B;
logic        [1:0] opcode;
logic signed [4:0] C;

logic signed [4:0] C_exp;

int pass_count = 0;
int fail_count = 0;

ALU DUT(
    .clk   (clk),
    .reset   (rst),
    .A     (A),
    .B     (B),
    .Opcode(opcode),
    .C     (C)
);

alu_golden_model REF(
    .clk   (clk),
    .rst   (rst),
    .A     (A),
    .B     (B),
    .opcode(opcode),
    .C     (C_exp)
);

initial begin
    clk = 0;
    forever #1 clk = ~clk;
end


// ─── Check Task ─────────────────
task check_result();
    @(negedge clk);
    if(C !== C_exp) begin
        $display("FAIL | A=%0d B=%0d op=%b | DUT C=%0d | EXP C=%0d",
                  A, B, opcode, C, C_exp);
        fail_count++;
    end else begin
        $display("PASS | A=%0d B=%0d op=%b | C=%0d", A, B, opcode, C);
        pass_count++;
    end
endtask


// ─── Reset Task ──────────────────────────────────────────────────────────────
task assert_reset();
    rst = 1;
    check_result();
    rst = 0;
endtask

// ─── Main Stimulus ───────────────────────────────────────────────────────────
initial begin
    $dumpfile("Alu.vcd");
    $dumpvars(0,Alu_tb);

    A = 0; B = 0; rst = 0; opcode = 0;

    // ── Reset check ──────────────────────────────────────────────────────
    assert_reset;

    // ── ADD boundary cases ───────────────────────────────────────────────
    $display("\n--- ADD boundary cases ---");
    opcode = 2'b00;
    A = 7;  B = 7;    // max + max =  14
    check_result;
    A = 7;  B = -8;   // max + min =  -1
    check_result;
    A =-8;  B =  7;   // min + min =  -16
    check_result;
    A =-8;  B = -8;   // min + max = -1
    check_result;
    A = 0;  B =  0;   // zero + zero =  0
    check_result;

    
    // ── SUB boundary cases ───────────────────────────────────────────────
    $display("\n--- SUB boundary cases ---");
    opcode = 2'b01;
    A = 7;  B = 7;    // max - max =  0
    check_result;
    A = 7;  B = -8;   // max - min =  15
    check_result;
    A =-8;  B =  7;   // min - min =  -15
    check_result;
    A =-8;  B = -8;   // min - max = 0
    check_result;
    A = 0;  B =  0;   // zero - zero =  0
    check_result;

    // ── Bitwise Invert A ─────────────────────────────────────────────────
    $display("\n--- Bitwise Invert A ---");
    opcode = 2'b10;
    A = 4'b0000;    // ~0000 = 1111
    check_result;
    A = 4'b1111;    // ~1111 = 0000
    check_result;
    A = 4'b1010;    // ~1010 = 0101
    check_result;
    A = 4'b0101;    // ~0101 = 1010
    check_result;
  

    // ── Reduction OR B ───────────────────────────────────────────────────
    $display("\n--- Reduction OR B ---");
    opcode = 2'b11;
    B = 4'b0000;   
    check_result;
    B = 4'b1111;    
    check_result;
    B = 4'b1010;    
    check_result;
    B = 4'b0101;    
    check_result;


    $display("\n--- A=5 B=-3, all opcodes ---");
    A = 5; B = -3;
    opcode = 2'b00;
    check_result;
    opcode = 2'b01;
    check_result;
    opcode = 2'b10;
    check_result;
    opcode = 2'b11;
    check_result;
    opcode = 2'bxx;
    check_result;

    assert_reset;

    $display("\n=================================================");
    $display("  PASSED: %0d | FAILED: %0d", pass_count, fail_count);
    $display("=================================================");
    $finish;
end

endmodule


module alu_golden_model(          // fixed: moved outside alu_tb
    input  logic             clk, rst,
    input  logic signed [3:0] A, B,
    input  logic        [1:0] opcode,
    output logic signed [4:0] C
);
    always @(*) begin  // fixed: wrapped in always_ff with reset
        if (rst) begin
            C = 5'b0;
        end else begin
            case(opcode)
                2'b00: C = A + B;
                2'b01: C = A - B;
                2'b10: C = ~A;
                2'b11: C = |B;
                default: C = 5'b0; 
            endcase
        end
    end
endmodule
/* verilator coverage_on */