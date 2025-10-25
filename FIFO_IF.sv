interface FIFO_IF(clk);
    input clk;
    parameter FIFO_WIDTH = 16;
    parameter FIFO_DEPTH = 8; 
    localparam max_fifo_addr = $clog2(FIFO_DEPTH);
    logic [max_fifo_addr-1:0] wr_ptr, rd_ptr;
    logic [max_fifo_addr:0] count;
    logic [FIFO_WIDTH-1:0] data_in;
    logic rst_n, wr_en, rd_en;
    logic [FIFO_WIDTH-1:0] data_out;
    logic wr_ack, overflow, underflow;          
    logic full, empty, almostfull, almostempty;

    modport DUT(
    	input clk, rst_n, wr_en, rd_en, data_in,
        output wr_ptr, rd_ptr, count,
    	output wr_ack, full, empty, almostfull, almostempty, underflow, overflow, data_out
    );

    modport TEST(
    	input clk, wr_ack, full, empty, almostfull, almostempty, underflow, overflow, data_out,
        input wr_ptr, rd_ptr, count,
    	output rst_n, wr_en, rd_en, data_in
    );

    modport MON (
        input clk,
        input wr_ptr, rd_ptr, count,
        input data_in, rst_n, wr_en, rd_en,
        input data_out, wr_ack, overflow, underflow, full, empty, almostfull, almostempty
    );
endinterface