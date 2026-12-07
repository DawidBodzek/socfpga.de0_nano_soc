module ltc2308_ctl 
    import csr_pkg::*; 
    import ltc2308_pkg::TIMER_CNT_LOG2;
(
    input logic         clk,
    input logic         rst_n,

    output logic 	    irq,
	 
    output logic        sck,
    output logic        sdi,
    output logic        convst,
    input  logic        sdo,

    output logic [31:0] avalon_mm_readdata,
    output logic        avalon_mm_readdatavalid,
    input  logic        avalon_mm_read,

    input  logic [31:0] avalon_mm_writedata,
    input  logic        avalon_mm_write,

    output logic [1:0]  avalon_mm_response,
    output logic        avalon_mm_writeresponsevalid,

    output logic        avalon_mm_waitrequest,
    input  logic [3:0]  avalon_mm_byteenable,
    input  logic [1:0]  avalon_mm_address
);

/* Local variables and signals */

csr__out_t csr_out;
csr__in_t  csr_in;

logic [11:0] spi_rx_data;
logic        spi_en, spi_done;

logic [TIMER_CNT_LOG2-1:0] t_ticks;
logic                      t_done, t_en;

/* Submodules placements */

spi u_spi (
    .clk,
    .rst_n,

    .spi_en,
    .spi_done,

    .spi_rx_data,
    .spi_tx_data({csr_out.cfg.signal_mode.value, 
                  csr_out.cfg.sign.value, 
                  csr_out.cfg.channel.value,
                  csr_out.cfg.polarity.value,
                  csr_out.cfg.sleep.value}),
    .spi_sck(sck),

    .spi_mosi(sdi),
    .spi_miso(sdo)
);

ctl u_ctl (
    .clk,
    .rst_n,

    .en(csr_out.ctrl.start_conv.value),
    .convst,
    
    .swacc(csr_out.data.result.swacc),
    .spi_rx_data,

    .t_done,
    .t_en,
    .t_ticks,

	.irq,
	 
    .spi_done,
    .spi_en,

    .csr_in,
	.csr_out
);

timer u_timer (
    .clk,
    .rst_n,

    .t_done,
    .t_en,

    .t_ticks
);

csr_wrapper u_csr_wrapper (
	.clk,
	.rst_n,

	.avalon_mm_readdata,
    .avalon_mm_readdatavalid,
	.avalon_mm_read,

    .avalon_mm_writedata,
	.avalon_mm_write,

    .avalon_mm_response,
	.avalon_mm_writeresponsevalid,

	.avalon_mm_waitrequest,
	.avalon_mm_byteenable,
    .avalon_mm_address,

	.csr_out,
    .csr_in
);

endmodule
