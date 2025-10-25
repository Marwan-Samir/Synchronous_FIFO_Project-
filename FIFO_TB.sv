import FIFO_transaction_PKG::*;
import FIFO_coverage_PKG::*;
import FIFO_scoreboard_PKG::*;
import FIFO_shared_PKG::*;
module FIFO_TB(FIFO_IF.TEST TEST);
	FIFO_transaction F_txn = new();
    FIFO_coverage    FCC   = new();
    FIFO_scoreboard  FSS   = new();
	initial begin
        TEST.data_in        = 0;  
        TEST.wr_en          = 0;  
        TEST.rd_en          = 0; 
        TEST.rst_n          = 0; 
        repeat (2) @(negedge TEST.clk); 
        TEST.rst_n          = 1;
        for (int i = 0; i < 20000; i++) begin
    	 assert(F_txn.randomize());
         TEST.data_in       = F_txn.data_in;
         TEST.wr_en         = F_txn.wr_en;
         TEST.rd_en         = F_txn.rd_en;
         TEST.rst_n         = F_txn.rst_n;
         @(negedge TEST.clk);
         F_txn.wr_ack       = TEST.wr_ack;
         F_txn.overflow     = TEST.overflow;
         F_txn.underflow    = TEST.underflow;
         F_txn.full         = TEST.full;
         F_txn.almostfull   = TEST.almostfull;
         F_txn.empty        = TEST.empty;
         F_txn.almostempty  = TEST.almostempty;
         F_txn.data_out     = TEST.data_out;
         F_txn.wr_ptr       = TEST.wr_ptr;
         F_txn.rd_ptr       = TEST.rd_ptr;
         F_txn.count        = TEST.count;
         -> FSH.sample_event;    
        end
     FSH.test_finished = 1;
    end
endmodule 