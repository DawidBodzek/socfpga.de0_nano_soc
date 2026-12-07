module timer 
    import ltc2308_pkg::*;
(
    input  logic                      clk,
    input  logic                      rst_n,

    output logic                      t_done,
    input  logic                      t_en,
    input  logic [TIMER_CNT_LOG2-1:0] t_ticks
);

/* User defined types and constants */

typedef enum logic {
    IDLE,
    ACTIVE
} state_t;

/* Local variables and signals */

state_t state, state_nxt;

logic [TIMER_CNT_LOG2-1:0] counter, counter_nxt;

/* Signals assignments */

assign t_done = (state == ACTIVE) && (counter == t_ticks - 1);

/* Module internal logic */

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        state <= IDLE;
        counter <= '0;
    end else begin
        state <= state_nxt;
        counter <= counter_nxt;
    end
end

always_comb begin
    counter_nxt = counter;
    state_nxt = state;

    case (state)
        IDLE: begin
            if (t_en) begin
                state_nxt = ACTIVE;
            end
        end

        ACTIVE: begin
            counter_nxt = counter + 1;

            if (counter == t_ticks - 1) begin
                counter_nxt = '0;
                state_nxt = IDLE;
            end
        end
    endcase
end

endmodule
