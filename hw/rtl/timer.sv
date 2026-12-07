module timer #(
    TICKS = 60    
)(
    input  logic clk,
    input  logic rst_n,

    output logic t_done,
    input  logic t_en
);

/* User defined types and constants */

typedef enum logic {
    IDLE,
    ACTIVE
} state_t;

localparam TICKS_CLOG2 = $clog2(TICKS);

/* Local variables and signals */

state_t state, state_nxt;

logic [TICKS_CLOG2-1:0] counter, counter_nxt;
logic                   t_done_nxt;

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
                counter_nxt = counter + 1;
            end
        end

        ACTIVE: begin
            counter_nxt = counter + 1;

            if (counter == TICKS - 1) begin
                counter_nxt = '0;
                state_nxt = IDLE;
            end
        end
    endcase
end

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        t_done <= 1'b0;
    end else begin
        t_done <= t_done_nxt;
    end
end

always_comb begin
    t_done_nxt = 1'b0;

    case (state)
        IDLE: ;

        ACTIVE: begin
            if (counter == TICKS - 1) begin
                t_done_nxt = 1'b1;
            end
        end
    endcase
end

endmodule
