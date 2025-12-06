class driver;
  
  mailbox gen2drv;
  virtual dp_ram_if vif;
  
  // NEW: Name to identify this driver in the log (e.g., "DRV-P0")
  string name; 

  // Updated Constructor
  function new(mailbox gen2drv, virtual dp_ram_if vif, string name);
    this.gen2drv = gen2drv;
    this.vif = vif;
    this.name = name; // Store the name
  endfunction

  task main();
    transaction t; 
    int count = 0; 
    
    // Initialize signals to IDLE
    vif.cb_drv.CS     <= 0;
    vif.cb_drv.wr_en  <= 0;
    vif.cb_drv.out_en <= 0;
    vif.cb_drv.addr   <= 0;
    vif.cb_drv.temp_o <= 0;

    forever begin
      gen2drv.get(t); 
      
      // --- SETUP PHASE ---
      @(vif.cb_drv); 
      vif.cb_drv.CS     <= 1;
      vif.cb_drv.wr_en  <= t.wr_en;
      vif.cb_drv.out_en <= t.out_en;
      vif.cb_drv.addr   <= t.addr;
      vif.cb_drv.temp_o <= t.wdata;
      
      // --- EXECUTE PHASE ---
      @(vif.cb_drv);
      if(t.wr_en == 0) @(vif.cb_drv); // Wait extra cycle for Read

      // --- IDLE PHASE ---
      vif.cb_drv.CS     <= 0; 
      vif.cb_drv.wr_en  <= 0;
      vif.cb_drv.out_en <= 0;
      
      // NEW: Use 'name' in display
      $display("[%s] Trans %0d Sent: Addr=%0d Mode=%s", name, count, t.addr, (t.wr_en ? "WR" : "RD"));
      count++;
    end
  endtask
  
endclass