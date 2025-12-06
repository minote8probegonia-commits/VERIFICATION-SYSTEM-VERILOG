class transaction #(parameter DATA_SIZE = 8, parameter DEPTH = 16);
  
  // 1. Randomizable Fields
  rand logic                       CS;
  rand logic                       wr_en;
  rand logic                       out_en;
  randc logic [$clog2(DEPTH)-1 : 0] addr;
  rand logic  [DATA_SIZE - 1 : 0 ]  wdata;
  
  // 2. Result Fields (Not Randomized)
  logic       [DATA_SIZE - 1 : 0 ]  rdata;

  // 3. NEW: ID Card (To track which port this belongs to)
  int port_id; // 0 or 1

  // 4. Constraints
  constraint c_cs_dist { CS dist {1:=90, 0:=10}; }
  constraint c_wr_dist { wr_en dist {1:=50, 0:=50}; }
  constraint c_valid_ops {
    (wr_en == 1) -> (out_en == 0);
    (wr_en == 0) -> (out_en == 1);
  }

  // 5. Display Method (Updated to show Port ID)
  function void display(string tag="");
    $display("[%s] [Port-%0d] Time=%0t | CS=%b WR=%b | Addr=%0d | WData=%0h | RData=%0h", 
             tag, port_id, $time, CS, wr_en, addr, wdata, rdata);
  endfunction
  
endclass