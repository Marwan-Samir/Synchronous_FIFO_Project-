module FIFO(FIFO_IF.DUT FIFO);
    parameter FIFO_WIDTH = 16;
    parameter FIFO_DEPTH = 8;  
    logic [FIFO_WIDTH-1:0] mem [FIFO_DEPTH-1:0];
    assign FIFO.full           = (FIFO.count == FIFO_DEPTH);
    assign FIFO.empty          = (FIFO.count == 0);
    assign FIFO.underflow      = (FIFO.empty && !FIFO.wr_en && FIFO.rd_en); 
    assign FIFO.overflow       = (FIFO.wr_en && !FIFO.rd_en && FIFO.full);
    assign FIFO.almostfull     = (FIFO.count == FIFO_DEPTH-1); 
    assign FIFO.almostempty    = (FIFO.count == 1);

    always @(posedge FIFO.clk or negedge FIFO.rst_n) begin
        if(!FIFO.rst_n) begin
            FIFO.wr_ptr       <= 0;
            FIFO.rd_ptr       <= 0;
            FIFO.data_out     <= 0;
            FIFO.wr_ack       <= 0;
            FIFO.count        <= 0;
        end
        else if(FIFO.wr_en && FIFO.rd_en && FIFO.empty) begin
            mem[FIFO.wr_ptr]  <= FIFO.data_in;
            FIFO.wr_ack       <= 1;
            FIFO.wr_ptr       <= (FIFO.wr_ptr == FIFO_DEPTH-1) ? 0 : FIFO.wr_ptr + 1;
            FIFO.count        <= FIFO.count + 1;
        end
        else if(FIFO.wr_en && !FIFO.rd_en && !FIFO.full) begin
            FIFO.wr_ack       <= 1;
            mem[FIFO.wr_ptr]  <= FIFO.data_in;
            FIFO.wr_ptr       <= (FIFO.wr_ptr == FIFO_DEPTH-1) ? 0 : FIFO.wr_ptr + 1;
            FIFO.count        <= FIFO.count + 1;             
        end
        else if(FIFO.wr_en && !FIFO.rd_en && FIFO.full) begin  
            FIFO.wr_ack       <= 0;    
        end
        else if(FIFO.rd_en && FIFO.wr_en && FIFO.full) begin
            FIFO.data_out     <= mem[FIFO.rd_ptr];
            FIFO.rd_ptr       <= (FIFO.rd_ptr == FIFO_DEPTH-1) ? 0 : FIFO.rd_ptr + 1;
            FIFO.wr_ack       <= 0;
            FIFO.count        <= FIFO.count - 1;
        end
        else if (FIFO.rd_en && !FIFO.wr_en && !FIFO.empty) begin
            FIFO.data_out     <= mem[FIFO.rd_ptr];
            FIFO.rd_ptr       <= (FIFO.rd_ptr == FIFO_DEPTH-1) ? 0 : FIFO.rd_ptr + 1;
            FIFO.wr_ack       <= 0;
            FIFO.count        <= FIFO.count - 1;             
        end
        else begin
        	FIFO.wr_ptr       <= 0;
        	FIFO.rd_ptr       <= 0;
        end
    end
    

    // Reset Behavior
    assert property (@(posedge FIFO.clk) !FIFO.rst_n |-> (FIFO.wr_ptr==0 && FIFO.rd_ptr==0 && FIFO.count==0 && FIFO.empty));

    // Write Acknowledge
    assert property (@(posedge FIFO.clk) disable iff (!FIFO.rst_n) (FIFO.wr_en && !FIFO.rd_en && !FIFO.full) |=> FIFO.wr_ack);

    // Overflow Detection
    assert property (@(posedge FIFO.clk) disable iff (!FIFO.rst_n) (FIFO.wr_en && !FIFO.rd_en && FIFO.full) |-> FIFO.overflow);

    // Underflow Detection
    assert property (@(posedge FIFO.clk) disable iff (!FIFO.rst_n) (FIFO.rd_en && !FIFO.wr_en && FIFO.empty) |-> FIFO.underflow);

    // Empty Flag Assertion
    assert property (@(posedge FIFO.clk) disable iff (!FIFO.rst_n) (FIFO.count==0) |-> FIFO.empty);

    // Full Flag Assertion
    assert property (@(posedge FIFO.clk) disable iff (!FIFO.rst_n) (FIFO.count==FIFO_DEPTH) |-> FIFO.full);

    // Almost Full Condition
    assert property (@(posedge FIFO.clk) disable iff (!FIFO.rst_n) (FIFO.count==FIFO_DEPTH-1) |-> FIFO.almostfull);

    // Almost Empty Condition
    assert property (@(posedge FIFO.clk) disable iff (!FIFO.rst_n) (FIFO.count==1) |-> FIFO.almostempty);

    // Pointer Wraparound
    assert property (@(posedge FIFO.clk) disable iff (!FIFO.rst_n) (FIFO.wr_en && FIFO.count != FIFO_DEPTH && FIFO.wr_ptr == FIFO_DEPTH - 1)

                                                                                                                     |=> (FIFO.wr_ptr == 0));


    assert property (@(posedge FIFO.clk) disable iff (!FIFO.rst_n) (FIFO.rd_en && FIFO.count != 0 && FIFO.rd_ptr == FIFO_DEPTH - 1) 

    	                                                                                                             |=> (FIFO.rd_ptr == 0));

    // Pointer Threshold
    assert property (@(posedge FIFO.clk) disable iff (!FIFO.rst_n) (FIFO.wr_ptr <= FIFO_DEPTH-1) && (FIFO.rd_ptr <= FIFO_DEPTH-1));
    
    assert property (@(posedge FIFO.clk) (FIFO.count <= FIFO_DEPTH));
endmodule