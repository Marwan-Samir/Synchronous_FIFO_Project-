import FIFO_transaction_PKG::*;
import FIFO_coverage_PKG::*;
import FIFO_scoreboard_PKG::*;
import FIFO_shared_PKG::*;
module FIFO_MON(FIFO_IF.MON MON);
    FIFO_transaction F_txn = new();
    FIFO_coverage    FCC   = new();
    FIFO_scoreboard  FSS   = new();
    initial begin
        forever begin
          @(negedge MON.clk);
          F_txn.data_in        = MON.data_in;
          F_txn.wr_en          = MON.wr_en;
          F_txn.rd_en          = MON.rd_en;
          F_txn.rst_n          = MON.rst_n;
          F_txn.wr_ack         = MON.wr_ack;
          F_txn.overflow       = MON.overflow;
          F_txn.underflow      = MON.underflow;
          F_txn.full           = MON.full;
          F_txn.almostfull     = MON.almostfull;
          F_txn.empty          = MON.empty;
          F_txn.almostempty    = MON.almostempty;
          F_txn.data_out       = MON.data_out;
          F_txn.wr_ptr         = MON.wr_ptr;
          F_txn.rd_ptr         = MON.rd_ptr;
          F_txn.count          = MON.count;
          fork 
             @(FSH.sample_event);
             #1
             FCC.sample_data(F_txn);
             FSS.check_data(F_txn);
          join
          if (FSH.test_finished) begin
             $display("
                  ================== TEST FINISHED==================: CORRECT COUNT =%0d,       ERROR COUNT =%0d ", 
             FSH.correct_count, FSH.error_count);
             $stop;
          end
       end
    end
endmodule   