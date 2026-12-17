`timescale 1ns/1ps

module tb_pe;

    localparam int DATA_WIDTH = 8;
    localparam int ACC_WIDTH = 24;

    logic clk;
    logic reset;
    logic load;

    logic signed [DATA_WIDTH-1:0] w_in;
    logic signed [DATA_WIDTH-1:0] a_in;
    logic signed [ACC_WIDTH-1:0] ps_in;

    logic signed [DATA_WIDTH-1:0] a_out;
    logic signed [ACC_WIDTH-1:0] ps_out;

    processing_element #(
        .DATA_WIDTH(DATA_WIDTH), 
        .ACC_WIDTH(ACC_WIDTH)
    ) dut(
        .clk(clk), 
        .reset(reset),
        .load(load), 
        .w_in(w_in),
        .a_in(a_in),
        .ps_in(ps_in),
        .a_out(a_out),
        .ps_out(ps_out)
    );

    //10 ns clock 
    initial clk = 0;
    always #5 clk = ~clk; 
    
    int errors = 0;

    // helper tasks

    task automatic reset_dut();
        reset = 1;
        load = 0;

        w_in = 0;
        a_in = 0;
        ps_in = 0;

        repeat (2) @(negedge clk);
        reset = 0;

    endtask

    task automatic check_val(
        input string name, 
        input logic signed [ACC_WIDTH-1:0] actual, 
        input logic signed [ACC_WIDTH-1:0] expected
    );
        if (actual !== expected) begin
            $display("FAIL [%0t] %s = %0d, expected %0d", $time, name, actual, expected);
            errors++;
        end

    endtask

    task automatic load_weight(
        input logic signed [DATA_WIDTH-1:0] w
    );
        load = 1;
        w_in = w;
        @(negedge clk);
        load = 0;

    endtask

    // tests

    task automatic test_reset();

        reset_dut();

        // load up the registers 
        load_weight(3);
        a_in = 5;
        ps_in = 100;

        repeat (2) @(negedge clk);

        check_val("before reset: a_out", ACC_WIDTH'(a_out), 5);
        check_val("before reset: weight", ACC_WIDTH'(dut.weight), 3);
        check_val("before reset: product", ACC_WIDTH'(dut.product), 15);
        check_val("before reset: ps_out", ACC_WIDTH'(ps_out), 115);

        // checking reset priority. load and data inputs still active 
        reset = 1;
        load = 1;
        @(negedge clk);

        check_val("after reset: a_out", ACC_WIDTH'(a_out), 0);
        check_val("after reset: weight", ACC_WIDTH'(dut.weight), 0);
        check_val("after reset: product", ACC_WIDTH'(dut.product), 0);
        check_val("after reset: ps_out", ACC_WIDTH'(ps_out), 0);

    endtask


    task automatic run_mac(
        input logic signed [DATA_WIDTH-1:0] w, 
        input logic signed [DATA_WIDTH-1:0] a,
        input logic signed [ACC_WIDTH-1:0] ps
    );

        logic signed [ACC_WIDTH-1:0] expected;
        expected = ps + a * w;

        load_weight(w);

        // multiply stage
        a_in = a; 
        @(negedge clk);
        check_val("a_out", ACC_WIDTH'(a_out), ACC_WIDTH'(a));

        // add stage - one cycle later
        ps_in = ps;
        @(negedge clk);
        check_val("ps_out", ps_out, expected);

    endtask

    task automatic test_mac();
        reset_dut();
        run_mac( 3, 5, 100); // 115
        run_mac( -3, 5, 100); // 85
        run_mac( -3, -5, -100); // -85
        run_mac( -128, -128, 0); // 16384
        run_mac( -128, 127, 0); // -16256
        run_mac( 127, 127, 0);  // 16129

        repeat (500)
            run_mac(DATA_WIDTH'($urandom), DATA_WIDTH'($urandom), ACC_WIDTH'($urandom));
    endtask


    task automatic test_streaming_mac();
        localparam int N = 200;

        logic signed [DATA_WIDTH-1:0] w;
        logic signed [DATA_WIDTH-1:0] a;
        logic signed [ACC_WIDTH-1:0] ps;
        logic signed [ACC_WIDTH-1:0] ps_q[$]; // ps_in values skewed
        logic signed [ACC_WIDTH-1:0] exp_q[$]; // results to be checked 

        w = -7;
        reset_dut();
        load_weight(w);
        w_in = 55;

        for (int i = 0; i < N + 2; i++) begin
            
            //begin MAC
            if (i < N) begin
                a = DATA_WIDTH'($urandom);
                ps = ACC_WIDTH'($urandom);
                a_in = a;
                ps_q.push_back(ps);
                exp_q.push_back(ps + a * w);
            end

            // drive ps_in (1 cycle delay)
            if(i >= 1 && i <= N) ps_in = ps_q.pop_front();

            // check the MAC that started two cycles ago
            if (i >= 2) check_val("stream ps_out", ps_out, exp_q.pop_front());

            @(negedge clk);
        end
    endtask
        


    //main

    initial begin
        $dumpfile("tb_pe.vcd");
        $dumpvars(0, tb_pe);

        test_reset();
        test_mac();
        test_streaming_mac();

        if (errors == 0) $display("PASS: all tests");
        else             $display("FAIL: %0d error(s)", errors);
        $finish;
    end
    
endmodule