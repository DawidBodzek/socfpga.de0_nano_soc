module csr_wrapper 
    import csr_pkg::*;
(
    input logic         clk,
    input logic         rst_n,

    output logic [31:0] avalon_mm_readdata,
    output logic        avalon_mm_readdatavalid,
    input  logic        avalon_mm_read,

    input  logic [31:0] avalon_mm_writedata,
    input  logic        avalon_mm_write,

    output logic [1:0]  avalon_mm_response,
    output logic        avalon_mm_writeresponsevalid,

    output logic        avalon_mm_waitrequest,
    input  logic [3:0]  avalon_mm_byteenable,
    input  logic [1:0]  avalon_mm_address,
        
    output csr__out_t   csr_out,
    input  csr__in_t    csr_in
);

/* Local variables and signals */

logic [31:0] avalon_mm_readdata_nxt;
logic        avalon_mm_writeresponsevalid_nxt;
logic        avalon_mm_readdatavalid_nxt;

/* Submodules placement */

csr u_csr (
	.clk,
	.arst_n(rst_n),

	.avalon_readdata(avalon_mm_readdata_nxt),
    .avalon_readdatavalid(avalon_mm_readdatavalid_nxt),
	.avalon_read(avalon_mm_read),

    .avalon_writedata(avalon_mm_writedata),
	.avalon_write(avalon_mm_write),

    .avalon_response(avalon_mm_response),
	.avalon_writeresponsevalid(avalon_mm_writeresponsevalid_nxt),

	.avalon_waitrequest(avalon_mm_waitrequest),
	.avalon_byteenable(avalon_mm_byteenable),
    .avalon_address(avalon_mm_address),

    .hwif_out(csr_out),
	.hwif_in(csr_in)
);

/* Module internal logic */

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        avalon_mm_readdata <= 32'b0;
        avalon_mm_readdatavalid <= 1'b0;
        avalon_mm_writeresponsevalid <= 1'b0;
    end else begin
        avalon_mm_readdata <= avalon_mm_readdata_nxt;
        avalon_mm_readdatavalid <= avalon_mm_readdatavalid_nxt;
        avalon_mm_writeresponsevalid <= avalon_mm_writeresponsevalid_nxt;
    end
end

endmodule
