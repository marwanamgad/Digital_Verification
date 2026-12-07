module fsm_tb;
    import fsm_pkg::*;

    logic       x, rst, clk;
    logic       y;
    logic [9:0] count;

    int error_count   = 0;
    int correct_count = 0;

    fsm_transaction f_txn = new();

    FSM_010 dut (.x(x), .clk(clk), .rst(rst), .y(y), .users_count(count));

    // clock generation
    initial begin
        clk = 0;
        forever #1 clk = ~clk;
    end

    // waveform dump for GTKWave (needs --trace when compiling)
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, fsm_tb);
    end

    initial begin
        x = 0;
        assert_rst();

        // Phase 1: random stimulus, reset asserted occasionally
        repeat (20000) begin
            assert (f_txn.randomize() != 0) else $fatal(1, "Randomization failed");
            x   = f_txn.x;
            rst = f_txn.rst;
            check_result(f_txn);
        end

        // Phase 2: reset held low -> the 10-bit counter passes 512 and wraps
        // (needed for 100% toggle coverage of count[9])
        repeat (20000) begin
            assert (f_txn.randomize() != 0) else $fatal(1, "Randomization failed");
            f_txn.rst = 0;
            x   = f_txn.x;
            rst = 0;
            check_result(f_txn);
        end

        $display("%0t: Error_count = %0d, Correct_count = %0d", $time, error_count, correct_count);
        $finish;
    end

    // Golden model: cs/ns are static, so the state survives between calls.
    // It also handles reset, so every cycle (reset or not) can be compared.
    task golden_model(input fsm_transaction f_txn_g);
        static state_e cs = IDLE;
        static state_e ns = IDLE;

        if (f_txn_g.rst) begin
            cs = IDLE;
            f_txn_g.user_count_exp = 0;
        end else begin
            case (cs)
                IDLE: begin
                    if (f_txn_g.x) ns = IDLE;
                    else           ns = ZERO;
                end
                ZERO: begin
                    if (f_txn_g.x) ns = ONE;
                    else           ns = ZERO;
                end
                ONE: begin
                    if (f_txn_g.x) ns = IDLE;
                    else           ns = STORE;
                end
                STORE: begin
                    if (f_txn_g.x) ns = IDLE;
                    else           ns = ZERO;
                end
            endcase
            // count increments at the clock edge while the FSM is in STORE
            // (so it updates one cycle after y goes high), then the state moves on
            if (cs == STORE)
                f_txn_g.user_count_exp = f_txn_g.user_count_exp + 1;
            cs = ns;
        end

        // Moore output
        f_txn_g.y_exp = (cs == STORE);
    endtask

    // Checker: evaluate expected values, let one clock cycle pass, compare
    task check_result(input fsm_transaction f_txn_c);
        golden_model(f_txn_c);
        @(negedge clk);
        if ((f_txn_c.y_exp !== y) || (f_txn_c.user_count_exp !== count)) begin
            error_count++;
            $display("%0t: ERROR: x=%b rst=%b | y=%b (exp %b) | count=%0d (exp %0d)",
                     $time, f_txn_c.x, f_txn_c.rst, y, f_txn_c.y_exp, count, f_txn_c.user_count_exp);
        end else
            correct_count++;
    endtask

    task assert_rst();
        rst = 1;
        check_rst();
        rst = 0;
    endtask

    task check_rst();
        @(negedge clk);
        if ((count !== 0) || (y !== 0)) begin
            error_count++;
            $display("%0t: ERROR - Reset is asserted and the outputs are not low", $time);
        end else
            correct_count++;
    endtask
endmodule