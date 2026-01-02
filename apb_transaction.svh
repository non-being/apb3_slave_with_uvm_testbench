class apb_transaction extends uvm_sequence_item;
  
  typedef enum logic {READ, WRITE} apb_transfer_t;
  
  `define ADDR_WIDTH 4
  `define DATA_WIDTH 32
  
  rand bit   [`ADDR_WIDTH-1:0] addr;      
  rand logic [`DATA_WIDTH-1:0] data;
  rand apb_transfer_t apb_transfer;
  
  constraint c_addr {addr[1:0] == 0;}
  
  function new(string name = "");
    super.new(name);
  endfunction
  
  `uvm_object_utils_begin(apb_transaction)
  `uvm_field_int(addr, UVM_ALL_ON + UVM_DEC)
  `uvm_field_int(data, UVM_ALL_ON + UVM_DEC)
  `uvm_field_int(apb_transfer, UVM_ALL_ON + UVM_DEC)
  `uvm_object_utils_end
endclass: apb_transaction