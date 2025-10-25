package FIFO_coverage_PKG;
 import FIFO_transaction_PKG::*;
  class FIFO_coverage;
     FIFO_transaction F_cvg_txn;

     covergroup FIFO_CG;
 
         // Coverpoints for inputs
         cp_wr_en       : coverpoint F_cvg_txn.wr_en {
                bins wr_active   = {1};
                bins wr_inactive = {0};
            }
         cp_rd_en       : coverpoint F_cvg_txn.rd_en {
                bins rd_active   = {1};
                bins rd_inactive = {0};
            }
  
         // Coverpoints for control outputs
         cp_wr_ack     : coverpoint F_cvg_txn.wr_ack {
                bins ack_active   = {1};
                bins ack_inactive = {0};
            }
         cp_overflow   : coverpoint F_cvg_txn.overflow {
                bins overflow_active   = {1};
                bins overflow_inactive = {0};
            }
         cp_underflow  : coverpoint F_cvg_txn.underflow {
                bins underflow_active   = {1};
                bins underflow_inactive = {0};
            }
         cp_full       : coverpoint F_cvg_txn.full {
                bins full_active   = {1};
                bins full_inactive = {0};
            }
         cp_empty      : coverpoint F_cvg_txn.empty {
                bins empty_active   = {1};
                bins empty_inactive = {0};
            }
         cp_almostfull : coverpoint F_cvg_txn.almostfull {
                bins af_active   = {1};
                bins af_inactive = {0};
            }
         cp_almostempty: coverpoint F_cvg_txn.almostempty {
                bins ae_active   = {1};
                bins ae_inactive = {0};
            }

         // Cross coverage (7 crosses total)
         cross_wr_rd_wrack : cross cp_wr_en, cp_rd_en, cp_wr_ack {
                ignore_bins idle_ack_1 = binsof(cp_wr_en.wr_inactive); 
                ignore_bins idle_ack_2 = binsof(cp_rd_en.rd_active);
            }

        cross_wr_rd_overflow : cross cp_wr_en, cp_rd_en, cp_overflow {
                ignore_bins idle_ov_1  = binsof(cp_wr_en.wr_inactive); 
                ignore_bins idle_ov_2  = binsof(cp_rd_en.rd_active);
            }

        cross_wr_rd_underflow : cross cp_wr_en, cp_rd_en, cp_underflow {
                ignore_bins idle_uf_1  = binsof(cp_wr_en.wr_active); 
                ignore_bins idle_uf_2  = binsof(cp_rd_en.rd_inactive);

            }

        cross_wr_rd_full : cross cp_wr_en, cp_rd_en, cp_full {
                ignore_bins idle_f_1   = binsof(cp_wr_en.wr_inactive); 
                ignore_bins idle_f_2   = binsof(cp_rd_en.rd_active);

            }

        cross_wr_rd_empty : cross cp_wr_en, cp_rd_en, cp_empty {
                ignore_bins idle_e_1   = binsof(cp_wr_en.wr_active); 
                ignore_bins idle_e_2   = binsof(cp_rd_en.rd_inactive);

            }

        cross_wr_rd_almostfull  : cross cp_wr_en, cp_rd_en, cp_almostfull;
        
        cross_wr_rd_almostempty : cross cp_wr_en, cp_rd_en, cp_almostempty;
     endgroup

     function new();
         FIFO_CG = new();
     endfunction 

     function void sample_data(FIFO_transaction F_txn);
         F_cvg_txn = F_txn;
         FIFO_CG.sample();
     endfunction
 endclass 
endpackage