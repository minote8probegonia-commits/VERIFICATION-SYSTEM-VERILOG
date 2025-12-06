interface dp_ram_if  #(parameter DATA_SIZE = 8 , DEPTH = 16)(input bit clk);

            
            logic CS;
            logic  wr_en;
           logic  out_en;
            logic  [$clog2(DEPTH)-1 : 0] addr;
          wire  [DATA_SIZE - 1 : 0 ]  data;
            logic  [DATA_SIZE - 1 : 0 ]  temp_o;
           
            
assign data = (CS && wr_en) ? temp_o : 'bz;
clocking cb_drv @(posedge clk);
    output CS;
    output wr_en;
    output out_en;
    output addr;
    inout  data;
    output temp_o; // <--- ADD THIS LINE
endclocking

clocking cb_mon @(posedge clk);
           input CS;
           input wr_en;
           input out_en;
           input  addr;
            input  data;
        endclocking

// clocking cb_dut @(posedge  clk)
//             input CS_P0,
//             input CS_P1,
//             input wr_en_P0,
//             input wr_en_P1,
//             input out_en_P0,
//             input out_en_P1,
//             input clk,
//             input [$clog2(DEPTH)-1 : 0] addr_P0,
//             input [$clog2(DEPTH)-1 : 0] addr_P1,
//             inout [DATA_SIZE - 1 : 0 ]  data_P0,
//             inout [DATA_SIZE - 1 : 0 ]  data_P1

// endclocking  

 modport mp_drv (
    clocking cb_drv
    //output temp_o     // <--- Add this so the driver can control the data
);
    modport mp_mon (
        clocking cb_mon
       
    );      
endinterface : dp_ram_if