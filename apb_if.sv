interface apb_if #(
    parameter ADDR_WIDTH = 4,
    parameter DATA_WIDTH = 32)
  (
    input bit PCLK,
    input bit PRESETn
  );
  
  timeunit 1ns;
  timeprecision 100ps;
  
  logic [ADDR_WIDTH-1:0] PADDR;
  logic PSEL;
  logic PENABLE;
  logic PWRITE;
  logic [DATA_WIDTH-1:0] PWDATA;
  logic [DATA_WIDTH-1:0] PRDATA;
  logic PREADY;
  logic PSLVERR;
  
  modport apb(
    input PCLK, PRESETn, PADDR, PSEL, PENABLE, PWRITE, PWDATA,
    output PRDATA, PREADY, PSLVERR
  );
  
endinterface: apb_if
