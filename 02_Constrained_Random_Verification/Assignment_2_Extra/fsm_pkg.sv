package fsm_pkg;
 
    typedef enum logic [1:0] {IDLE = 2'd0, ZERO = 2'd1, ONE = 2'd2, STORE = 2'd3} state_e;
 
    class fsm_transaction;
        rand bit       x, rst;
             bit       y_exp;
             bit [9:0] user_count_exp;
 
        // reset is deactivated most of the time (95% / 5%)
        constraint rst_c { rst dist {0 := 98, 1 := 2}; }
 
        // x = 0 for 67% of the time
        constraint x_c   { x   dist {0 := 67, 1 := 33}; }
    endclass
 
endpackage
 