// Include all class files
// Make sure environment.sv is updated to the Multi-Agent version!
`include "dp_ram_if.sv"
`include "transaction.sv"
`include "generator.sv"
`include "driver.sv"
`include "monitor.sv"
`include "scoreboard.sv"
`include "environment.sv"

module test_top;

  // 1. Clock and Reset Generation
  bit clk;
  bit reset;
  
  always #5 clk = ~clk; // 100MHz Clock
  
  initial begin
    clk = 0;
    reset = 1;
    #10 reset = 0;
  end

  // 2. Interface Instantiation (Two Interfaces for Two Ports)
  dp_ram_if intf0(clk); // Agent 0 will use this
  dp_ram_if intf1(clk); // Agent 1 will use this
  
  // 3. DUT Instantiation
  Dual_Port_RAM #(
    .DATA_SIZE(8),
    .DEPTH(16)
  ) dut (
    .clk(clk),
    
    // --- PORT 0 Connections ---
    .CS_P0     ( intf0.CS     ),
    .wr_en_P0  ( intf0.wr_en  ),
    .out_en_P0 ( intf0.out_en ),
    .addr_P0   ( intf0.addr   ),
    .data_P0   ( intf0.data   ), 
    
    // --- PORT 1 Connections ---
    .CS_P1     ( intf1.CS     ),
    .wr_en_P1  ( intf1.wr_en  ),
    .out_en_P1 ( intf1.out_en ),
    .addr_P1   ( intf1.addr   ),
    .data_P1   ( intf1.data   )
  );

  // 4. Test Program
  environment env;
  
  initial begin
    // Pass BOTH interfaces to the Environment
    env = new(intf0, intf1);
    
    // Configure Traffic:
    // We run traffic on both ports simultaneously to check for collisions
    env.gen0.repeat_count = 50; 
    env.gen1.repeat_count = 50; 
    
    // Run the test
    env.test();
    
    // Stop simulation
    $display("-----------------------------------------");
    $display("      DUAL PORT TEST COMPLETE            ");
    $display("-----------------------------------------");
    $finish;
  end
  
  // Waveform Dump
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, test_top);
  end

endmodule