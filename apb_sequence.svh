class apb_sequence extends uvm_sequence#(apb_transaction);
  `uvm_object_utils(apb_sequence)
  
  function new(string name = "");
    super.new(name);
  endfunction
  
  task body;
    apb_transaction apb_transaction_h;
    repeat(20) begin
      apb_transaction_h = apb_transaction::type_id::create("apb_transaction_h");
      start_item(apb_transaction_h);
      assert(apb_transaction_h.randomize());
      finish_item(apb_transaction_h);
    end
  endtask: body
  
endclass: apb_sequence