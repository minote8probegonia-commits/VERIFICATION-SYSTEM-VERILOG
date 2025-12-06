class environment;
  
  // AGENT 0
  generator  gen0;
  driver     drv0;
  monitor    mon0;
  mailbox    gen2drv0; 
  
  // AGENT 1
  generator  gen1;
  driver     drv1;
  monitor    mon1;
  mailbox    gen2drv1;

  // SHARED
  scoreboard scb;
  mailbox    mon2scb; 
  
  virtual dp_ram_if vif0;
  virtual dp_ram_if vif1;

  function new(virtual dp_ram_if vif0, virtual dp_ram_if vif1);
    this.vif0 = vif0;
    this.vif1 = vif1;
    
    gen2drv0 = new();
    gen2drv1 = new();
    mon2scb  = new(); 
    
    // --- BUILD AGENT 0 (Pass Name "DRV-P0" and ID 0) ---
    gen0 = new(gen2drv0);
    drv0 = new(gen2drv0, vif0, "DRV-P0"); 
    mon0 = new(mon2scb,  vif0, 0); 
    
    // --- BUILD AGENT 1 (Pass Name "DRV-P1" and ID 1) ---
    gen1 = new(gen2drv1);
    drv1 = new(gen2drv1, vif1, "DRV-P1"); 
    mon1 = new(mon2scb,  vif1, 1); 
    
    scb  = new(mon2scb);
  endfunction

  task test();
    scb.no_transactions = 0;

    fork
      gen0.main();
      drv0.main();
      mon0.main();
      
      gen1.main();
      drv1.main();
      mon1.main();
      
      scb.main();
    join_any

    $display("[ENV] Generators started...");
    wait(scb.no_transactions == (gen0.repeat_count + gen1.repeat_count));
    $display("[ENV] All transactions completed!");
    
    #100;
    
    // NEW: Print the Scoreboard Report
    scb.report(); 
    
  endtask
  
endclass