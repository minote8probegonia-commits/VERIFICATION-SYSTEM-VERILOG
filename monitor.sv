class monitor;
  
  mailbox mon2scb;
  virtual dp_ram_if vif;
  
  // NEW: ID to stamp on packets (0 or 1)
  int port_id; 

  // Updated Constructor
  function new(mailbox mon2scb, virtual dp_ram_if vif, int port_id);
    this.mon2scb = mon2scb;
    this.vif = vif;
    this.port_id = port_id;
  endfunction

  task main();
    transaction tra_mon; 

    forever begin
      @(vif.cb_mon); 
      
      if(vif.cb_mon.CS) begin
        tra_mon = new();
        tra_mon.port_id = this.port_id; // <--- STAMP IT HERE!
        
        tra_mon.CS     = vif.cb_mon.CS;
        tra_mon.wr_en  = vif.cb_mon.wr_en;
        tra_mon.out_en = vif.cb_mon.out_en;
        tra_mon.addr   = vif.cb_mon.addr;
        
        if(vif.cb_mon.wr_en == 1) begin
          tra_mon.wdata = vif.cb_mon.data;
        end 
        else begin
          @(vif.cb_mon); // Wait for Read Data
          tra_mon.rdata = vif.cb_mon.data;
        end
        
        mon2scb.put(tra_mon); 
      end 
    end 
  endtask
  
endclass