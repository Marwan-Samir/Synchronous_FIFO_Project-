package FIFO_scoreboard_PKG;
    import FIFO_transaction_PKG::*;
    import FIFO_shared_PKG::*;

    parameter FIFO_WIDTH_REF = 16;
    parameter FIFO_DEPTH_REF = 8; 

    class FIFO_scoreboard;

        // Transaction object
        FIFO_transaction FTT = new();

        logic [FIFO_WIDTH_REF-1:0] data_out_ref;
        logic [FIFO_WIDTH_REF-1:0] mem_ref [FIFO_DEPTH_REF-1:0];
        localparam max_fifo_addr = $clog2(FIFO_DEPTH_REF);
        logic [max_fifo_addr-1:0] wr_ptr_ref, rd_ptr_ref;
        logic [max_fifo_addr:0] count_ref;
        logic wr_ack_ref, overflow_ref, underflow_ref;          
        logic full_ref, empty_ref, almostfull_ref, almostempty_ref;


        task reference_model(FIFO_transaction FTT);
            // Always reset first if rst_n = 0
            if (!FTT.rst_n) begin
                wr_ptr_ref          = 0;
                rd_ptr_ref          = 0;
                data_out_ref        = 0;
                wr_ack_ref          = 0;
                count_ref           = 0;
                full_ref            = 0;
                empty_ref           = 1;
                underflow_ref       = 0; 
                almostfull_ref      = 0; 
                almostempty_ref     = 0;
                overflow_ref        = 0; 
                FTT.data_out        = 0;   
            end

            else begin    
                // Simultaneous read & write handling
                if (FTT.wr_en && FTT.rd_en && empty_ref) begin
                    mem_ref[wr_ptr_ref] = FTT.data_in;
                    wr_ptr_ref          = (wr_ptr_ref == FIFO_DEPTH_REF-1) ? 0 : wr_ptr_ref + 1;
                    count_ref           = count_ref + 1;
                    wr_ack_ref          = 1;
                    full_ref            = (count_ref == FIFO_DEPTH_REF);
                    empty_ref           = (count_ref == 0);
                    underflow_ref       = 1; 
                    almostfull_ref      = (count_ref == FIFO_DEPTH_REF-1); 
                    almostempty_ref     = (count_ref == 1);
               end 

                // Handle write
                else if (FTT.wr_en && !FTT.rd_en && !full_ref) begin
                    mem_ref[wr_ptr_ref] = FTT.data_in;
                    wr_ptr_ref          = (wr_ptr_ref == FIFO_DEPTH_REF-1) ? 0 : wr_ptr_ref + 1;
                    count_ref           = count_ref + 1;
                    wr_ack_ref          = 1;
                    full_ref            = (count_ref == FIFO_DEPTH_REF);
                    empty_ref           = (count_ref == 0);
                    underflow_ref       = (empty_ref && FTT.rd_en); 
                    almostfull_ref      = (count_ref == FIFO_DEPTH_REF-1); 
                    almostempty_ref     = (count_ref == 1);
                end  

                else if(FTT.wr_en && !FTT.rd_en && full_ref) begin  
                    wr_ack_ref          = 0;
                    overflow_ref        = 1;
                end 

                // Handle read
                else if (FTT.wr_en && FTT.rd_en && full_ref) begin
                    data_out_ref        = mem_ref[rd_ptr_ref];
                    rd_ptr_ref          = (rd_ptr_ref == FIFO_DEPTH_REF-1) ? 0 : rd_ptr_ref + 1;
                    count_ref           = count_ref - 1;
                    wr_ack_ref          = 0;
                    full_ref            = (count_ref == FIFO_DEPTH_REF);
                    empty_ref           = (count_ref == 0);
                    underflow_ref       = 0; 
                    almostfull_ref      = (count_ref == FIFO_DEPTH_REF-1); 
                    almostempty_ref     = (count_ref == 1);
               end 

                else if (FTT.rd_en && !FTT.wr_en && !empty_ref) begin
                    data_out_ref        = mem_ref[rd_ptr_ref];
                    rd_ptr_ref          = (rd_ptr_ref == FIFO_DEPTH_REF-1) ? 0 : rd_ptr_ref + 1;
                    count_ref           = count_ref - 1;
                    wr_ack_ref          = 0;
                    full_ref            = (count_ref == FIFO_DEPTH_REF);
                    empty_ref           = (count_ref == 0);
                    underflow_ref       = (empty_ref && FTT.rd_en); 
                    almostfull_ref      = (count_ref == FIFO_DEPTH_REF-1); 
                    almostempty_ref     = (count_ref == 1);
                end
                else begin
                    wr_ptr_ref          = 0;
                    rd_ptr_ref          = 0;
                end  
            end
        endtask


        task check_data(FIFO_transaction FTT);
            reference_model(FTT);
            if(FTT.data_out !== data_out_ref) begin
                FSH.error_count = FSH.error_count + 1;
                $display("     *************ERROR************* : OUTPUT MISMATCH  , expected = %0h      ,       got = %0h", data_out_ref, FTT.data_out);
            end
            else begin
                FSH.correct_count = FSH.correct_count + 1;
                $display("     ------------CORRECT------------ : OUTPUT MATCH     , expected = %0000h      ,       got = %000h ", data_out_ref, FTT.data_out);
            end 
        endtask
    endclass
endpackage