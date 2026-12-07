module tb_timer();

/* Local variables and signals */

logic clk, rst_n;

logic t_en, t_done;

/* Submodules placement */

timer #(60) dut (
    .clk,
    .rst_n,

    .t_done,
    .t_en
);

/* Tasks and functions definitions */

task reset();
    for (int i = 0; i < 2; i++) begin
        @(negedge clk);
        rst_n = i[0];
    end
endtask

task test_timer();
    reset();

    fork
        begin
            @(posedge clk);
            t_en = 1'b1;

            @(posedge clk);
            t_en = 1'b0;
        end

        begin 
            @(negedge clk);

            for (int i = 0; i < 60; i++) begin
                @(negedge clk);
                assert (dut.counter == i) else
                    $error("timer counter: exp: %0d, rcv: %0d", i, dut.counter);
            end
        end
    join

    @(negedge clk);
        assert (t_done) else
            $error("t_done: exp: %0d, rcv: %0d", 1'b1, t_done);

    repeat(10)
        @(negedge clk);

endtask

/* Clock generarion */

initial begin
    clk = 1'b0;
    
    forever
        clk = #10ns ~clk;	/* 50 MHz clock */
end

/* Test */

initial begin
    rst_n = 1'b1;
    t_en = 1'b0;
    
    test_timer();
    
    $finish();
end

endmodule
