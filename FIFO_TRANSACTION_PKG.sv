package FIFO_transaction_PKG;
    class FIFO_transaction;
        parameter FIFO_WIDTH = 16;
        parameter FIFO_DEPTH = 8;  
        localparam max_fifo_addr = $clog2(FIFO_DEPTH);
        logic [max_fifo_addr-1:0] wr_ptr, rd_ptr;
        logic [max_fifo_addr:0] count;
        rand logic [FIFO_WIDTH-1:0] data_in;
        rand logic rst_n;
        rand logic wr_en;
        rand logic rd_en;

        logic [FIFO_WIDTH-1:0] data_out;
        logic wr_ack, overflow, underflow;          
        logic full, empty, almostfull, almostempty;

        int RD_EN_ON_DIST;
        int WR_EN_ON_DIST;

        function new (int RD_EN_ON_DIST = 30, int WR_EN_ON_DIST = 70);
            this.RD_EN_ON_DIST = RD_EN_ON_DIST;
            this.WR_EN_ON_DIST = WR_EN_ON_DIST;
        endfunction 

        constraint rst_n_C {
            rst_n dist {1 := 98, 0 :=2};
        }

        constraint WR_C {
            wr_en dist {1 := WR_EN_ON_DIST, 0 := 100 - WR_EN_ON_DIST};
        }

        constraint RD_C {
            rd_en dist {1 := RD_EN_ON_DIST, 0 := 100 - RD_EN_ON_DIST};
        }
    endclass  
endpackage 