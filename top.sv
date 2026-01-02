module top;
  
  timeunit 1ns;
  timeprecision 100ps;
  
  import uvm_pkg::*;
  import apb_pkg::*;
  
  bit PCLK = 0;
  bit PRESETn;
  
  `define PERIOD 10
  always #(`PERIOD/2) PCLK = ~PCLK;
  
  apb_if apb (PCLK, PRESETn);
  apb_slave apb_dut (.apb(apb));
  
  initial begin
    PRESETn = 0;
    repeat(5) @(posedge PCLK);
    PRESETn = 1;
  end
  
  initial begin
    uvm_config_db #(virtual apb_if)::set(null,"","apb_vi",apb);
    run_test("apb_test");
  end
  
endmodule
