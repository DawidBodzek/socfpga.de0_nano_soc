module sck_generator #(
	DIVIDER = 2	
)(
	input logic 	   clk,
	input logic 	   rst_n,
	
	output logic 	   rising_edge,
	output logic 	   falling_edge,

	output logic 	   spi_sck,
	input  logic 	   spi_sck_en
);

/* User defined types and constants */

typedef enum logic {
	IDLE,
	ACTIVE
} state_t;

/* Local variables and signals */

state_t state, state_nxt;

logic [3:0] counter, counter_nxt;
logic 		sck_nxt, sck_buf;

localparam HALF_DIVIDER = (DIVIDER >> 1) - 1;

/* Signals assignments */

assign rising_edge = (spi_sck & ~sck_buf);
assign falling_edge = (~spi_sck & sck_buf);

/* Module internal logic */

always_ff @(posedge clk or negedge rst_n) begin
	if (!rst_n) begin
		state <= IDLE;
		counter <= 4'h0;
	end else begin
		state <= state_nxt;
		counter <= counter_nxt;
	end
end

always_comb begin
	state_nxt = state;
	counter_nxt = counter;
	
	case (state)
		IDLE: begin
			if (spi_sck_en) begin
				state_nxt = ACTIVE;
			end
		end
		
		ACTIVE: begin
			if (counter == HALF_DIVIDER) begin
				counter_nxt = 4'h0;
				
				if (!spi_sck_en) begin
					state_nxt = IDLE;
				end
			end else begin
				counter_nxt = counter + 1;
			end
		end
	endcase
end

always_ff @(posedge clk or negedge rst_n) begin
	if (!rst_n) begin
		spi_sck <= 1'b0;
		sck_buf <= 1'b0;
	end else begin
		spi_sck <= sck_nxt;
		sck_buf <= spi_sck;
	end
end

always_comb begin
	sck_nxt = spi_sck;
	
	case (state)
		IDLE: begin
			if (spi_sck_en) begin
				sck_nxt = ~spi_sck;
			end
		end
			
		ACTIVE: begin
			if (counter == HALF_DIVIDER) begin
				if (spi_sck_en || spi_sck) begin
					sck_nxt = ~spi_sck;
				end
			end
		end
	endcase
end

endmodule
