class apb_driver extends uvm_driver #(apb_transaction);
  `uvm_component_utils(apb_driver)
  
  virtual apb_if apb_vi;
  apb_transaction apb_transaction_h;
  
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    
    if (!uvm_config_db#(virtual apb_if)::get(null, "", "apb_vi", apb_vi)) begin
      `uvm_fatal(get_full_name(), "No interface (driver)")
	end
  endfunction
  
  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever
      begin
        apb_transaction_h = apb_transaction::type_id::create("apb_transaction_h",this);
        
        seq_item_port.get_next_item(apb_transaction_h);
        
        reset_signals();
        drive_signals(apb_transaction_h);
		
        seq_item_port.item_done();
      end
  endtask: run_phase
  
  task reset_signals();
    @(posedge apb_vi.PCLK);
    apb_vi.apb.PSEL		<= 1'b0;
    apb_vi.apb.PENABLE	<= 1'b0;
    apb_vi.apb.PWRITE	<= 1'b0;
    apb_vi.apb.PADDR	<= '0;
    apb_vi.apb.PWDATA	<= '0;
  endtask: reset_signals
  
  task drive_signals(apb_transaction apb_transaction_h);
    @(posedge apb_vi.PCLK);
    apb_vi.apb.PSEL    <= 1'b1;
    apb_vi.apb.PADDR   <= apb_transaction_h.addr;
    apb_vi.apb.PWRITE  <= apb_transaction_h.apb_transfer;

    if(apb_transaction_h.apb_transfer == apb_transaction::WRITE)
      apb_vi.apb.PWDATA  <= apb_transaction_h.data;

    @(posedge apb_vi.PCLK);
    apb_vi.apb.PENABLE <= '1;

    wait(apb_vi.apb.PREADY);	

    @(posedge apb_vi.PCLK);
    apb_vi.apb.PSEL    <= '0;
    apb_vi.apb.PENABLE <= '0;
    
    `uvm_info(get_type_name(),
      $sformatf("APB %s transfer completed: ADDR=0x%0h, DATA=0x%0h",
                (apb_transaction_h.apb_transfer ? "WRITE" : "READ"),
                 apb_transaction_h.addr,
                (apb_transaction_h.apb_transfer ? apb_transaction_h.data : apb_vi.apb.PRDATA)),
      UVM_MEDIUM)
    
  endtask: drive_signals
  
endclass: apb_driver