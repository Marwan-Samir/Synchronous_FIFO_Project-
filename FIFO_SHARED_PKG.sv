package FIFO_shared_PKG;
  class FIFO_shared;
   // Counters for verification results
   int error_count   = 0;
   int correct_count = 0;
   event sample_event;

   // Signal to indicate end of test
   logic test_finished = 0;
  endclass
 FIFO_shared FSH = new(); 
endpackage