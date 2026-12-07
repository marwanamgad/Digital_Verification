/* verilator coverage_off */ 

module priority_enc_tb();

logic clk, rst;
logic [3:0] D;
logic [1:0] Y;
logic  valid;

logic [1:0] Y_exp;
logic valid_exp;

int pass_count = 0;
int fail_count = 0;



priority_enc DUT(
    .clk(clk),
    .rst(rst),
    .D(D),
    .Y(Y),
    .valid(valid)
);

golden_model REF(
    .clk(clk),
    .rst(rst),
    .D(D),
    .Y(Y_exp),
    .valid(valid_exp)
);

initial begin
    clk = 0;
    forever begin
        #1 clk = ~clk;
    end
end

initial begin

    $dumpfile("priority_enc.vcd");
    $dumpvars(0,priority_enc_tb);

    D = 15;
    rst = 0;
    assert_reset;

    for(int i = 0; i < 16; i++) begin
        D = i;
        check_result;
    end

    assert_reset;

    $display("PASSED: %0d | FAILED: %0d", pass_count, fail_count);
    $finish;

    assert_reset;

    
end

task check_result();
    @(negedge clk);
    if(valid !== valid_exp || ( valid && (Y !== Y_exp))) begin
        $display("FAIL D=%b | DUT: Y=%b valid=%b | EXP: Y=%b valid=%b",
                  D, Y, valid, Y_exp, valid_exp);
        fail_count++;
    end else begin
        $display("PASS D=%b | Y=%b valid=%b", D, Y, valid);
        pass_count++;
    end
    
    
endtask


task assert_reset;
    rst = 1;
    check_result();
    rst = 0;
endtask

endmodule


module golden_model(
    input  logic        clk,
    input  logic        rst,
    input  logic [3:0]  D,
    output logic [1:0]  Y,
    output logic        valid
);
    always @(posedge clk) begin
        if (rst) begin
            Y     <= 2'b00;
            valid <= 1'b0;
        end else begin
            casex (D)
                4'b0000: begin valid <= 1'b0; end  
                4'b1000: begin Y <= 2'b00; valid <= 1'b1; end
                4'bx100: begin Y <= 2'b01; valid <= 1'b1; end
                4'bxx10: begin Y <= 2'b10; valid <= 1'b1; end
                4'bxxx1: begin Y <= 2'b11; valid <= 1'b1; end
            endcase
        end
    end
endmodule
/* verilator coverage_on */