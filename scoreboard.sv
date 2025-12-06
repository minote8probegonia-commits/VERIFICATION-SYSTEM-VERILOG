class scoreboard #(parameter DATA_SIZE = 8);
  
  mailbox mon2scb;
  bit [DATA_SIZE-1:0] mem_ref [int]; 
  
  // NEW: Statistics Counters
  int no_transactions;
  int pass_count;
  int fail_count;

  function new(mailbox mon2scb);
    this.mon2scb = mon2scb;
    this.no_transactions = 0;
    this.pass_count = 0;
    this.fail_count = 0;
  endfunction

  task main();
    transaction trans;
    forever begin
      mon2scb.get(trans);
      
      if (trans.wr_en == 1) begin
        // WRITE
        mem_ref[trans.addr] = trans.wdata;
        $display("[SCB] [Port-%0d] Write: Addr=%0d Data=%0h", trans.port_id, trans.addr, trans.wdata);
      end 
      else begin
        // READ
        if(mem_ref.exists(trans.addr)) begin
            if(mem_ref[trans.addr] == trans.rdata) begin
                $display("[SCB] [Port-%0d] PASS!  Addr=%0d Data=%0h", trans.port_id, trans.addr, trans.rdata);
                pass_count++; // <--- Count PASS
            end else begin
                $error("[SCB] [Port-%0d] FAIL!  Addr=%0d Exp=%0h Act=%0h", 
                        trans.port_id, trans.addr, mem_ref[trans.addr], trans.rdata);
                fail_count++; // <--- Count FAIL
            end
        end else begin
            // Reading uninitialized memory is technically not a "Fail" of the DUT, 
            // but usually we don't count it as a Pass either.
            $display("[SCB] Warning: Read from uninitialized Addr=%0d", trans.addr);
        end
      end
      
      no_transactions++;
    end
  endtask
  
  // NEW: Report Function
  function void report();
    $display("========================================");
    $display("       VERIFICATION SUMMARY             ");
    $display("========================================");
    $display(" Total Transactions : %0d", no_transactions);
    $display(" Total Passed       : %0d", pass_count);
    $display(" Total Failed       : %0d", fail_count);
    
    if (fail_count > 0) 
        $display(" RESULT: FAILED ❌");
    else
        $display(" RESULT: PASSED ✅");
    $display("========================================");
  endfunction
  
endclass