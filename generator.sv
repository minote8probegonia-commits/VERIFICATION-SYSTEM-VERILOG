class generator;
  
  // 1. Class Properties
  mailbox gen2drv;
  event ended;
  int repeat_count;
  
  // 2. Constructor
  function new(mailbox gen2drv);
    this.gen2drv = gen2drv;
  endfunction

  // 3. Main Task (No arguments needed)
  task main(); 
    transaction t; // Declare handle locally
    
    repeat(repeat_count) begin  // <--- CRITICAL: Start of loop block
      
      t = new();      // 1. Create fresh box
      t.randomize();  // 2. Add toppings
      t.display();
      gen2drv.put(t); // 3. Send to driver
      
    end // <--- CRITICAL: End of loop block
    
    -> ended; // Trigger event when ALL packets are sent
    
  endtask
  
endclass