module FIFO_TOB();
    bit clk = 0;

 initial begin
     forever #1 clk = ~clk;
 end

 FIFO_IF   IF   (clk);
 FIFO      DUT  (IF);
 FIFO_TB   TEST (IF);
 FIFO_MON  MON  (IF);

 // Reset clears flags
 assert property (@(posedge clk) disable iff (IF.rst_n)
                 (!IF.rst_n |-> (IF.wr_ack==0 
                                 && IF.full==0 
                                 && IF.empty==1 && 
                                 IF.almostfull==0
                                 && IF.almostempty==0)));
endmodule 