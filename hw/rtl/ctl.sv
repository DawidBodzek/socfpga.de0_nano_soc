module ctl 
    import csr_pkg::*;
(
    input logic         clk,
    input logic         rst_n,

    output logic                      t_en,
    output logic [ltc2308_pkg::TIMER_CNT_LOG2-1:0] t_ticks,
    input  logic                      t_done,

    output logic        spi_en,
    input  logic        spi_done,

    output logic		irq,
    output logic        convst,
    input  logic        en,

    input  logic [11:0] spi_rx_data,
    input  logic        swacc,

    output csr__in_t    csr_in,
	input  csr__out_t   csr_out
);

import ltc2308_pkg::*;

/* User defined types and constants */

typedef enum logic [2:0] {
    IDLE,
    TRIGGER,
    DELAY,
    SPI_ACTIVE,
    WAIT
} state_t;

/* Local variables and signals */

state_t   state, state_nxt;
csr__in_t csr_in_nxt;

logic t_en_nxt;
logic spi_en_nxt, convst_nxt;

logic [TIMER_CNT_LOG2-1:0] t_ticks_nxt;

/* Signals assignments */

assign csr_in.status.cycle_done.hwset = (state == WAIT) & (t_done); /* End of conversion cycle */
assign csr_in.status.cycle_done.hwclr = swacc;
assign irq = csr_out.status.cycle_done.value;

/* Module internal logic */

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        state <= IDLE;
    end else begin
        state <= state_nxt;
    end
end

always_comb begin
    state_nxt = state;

    case (state)
        IDLE: begin
            if (en) begin
                state_nxt = TRIGGER;
            end
        end

        TRIGGER: begin
            if (t_done) begin
                state_nxt = DELAY;
            end
        end

        DELAY: begin 
            if (t_done) begin
                state_nxt = SPI_ACTIVE;
            end
        end

        SPI_ACTIVE: begin 
            if (spi_done) begin
                state_nxt = WAIT;
            end
        end

        WAIT: begin
            if (t_done) begin
                state_nxt = IDLE;
            end
        end
    endcase
end

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        spi_en <= 1'b0;
        t_en <= 1'b0;
        t_ticks <= '0;
        convst <= 1'b0;
        csr_in.data.result.next <= 12'b0;
    end else begin
        spi_en <= spi_en_nxt;
        t_en <= t_en_nxt;
        t_ticks <= t_ticks_nxt;
        convst <= convst_nxt;
        csr_in.data.result.next <= csr_in_nxt.data.result.next;
    end
end

always_comb begin
    spi_en_nxt = 1'b0;
    t_en_nxt = 1'b0;
    t_ticks_nxt = t_ticks;
    convst_nxt = convst;
    csr_in_nxt.data.result.next = csr_in.data.result.next;

    case (state)
        IDLE: begin
            if (en) begin
                convst_nxt = 1'b1;
                t_en_nxt = 1'b1;
                t_ticks_nxt = TWHCONV - 1;
            end
        end

        TRIGGER: begin
            if (t_done) begin
                t_en_nxt = 1'b1;
                t_ticks_nxt = TCONV - 1;
                convst_nxt = 1'b0;
            end
        end

        DELAY: begin
            if (t_done) begin
                spi_en_nxt = 1'b1;
            end
        end

        SPI_ACTIVE: begin
            if (spi_done) begin
                t_en_nxt = 1'b1;
                t_ticks_nxt = THCONVST;
                csr_in_nxt.data.result.next = spi_rx_data;
            end
        end
        
        WAIT: ;
    endcase
end

endmodule
