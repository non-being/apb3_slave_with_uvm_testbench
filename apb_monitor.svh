class apb_monitor extends uvm_monitor;
  `uvm_component_utils(apb_monitor)
  
  uvm_analysis_port#(apb_transaction) a_port;
  
  virtual apb_if apb_vi;
  apb_transaction apb_transaction_h;
  
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
	super.build_phase(phase);
    a_port = new("a_port", this);
    
    if (!uvm_config_db#(virtual apb_if)::get(null, "", "apb_vi", apb_vi)) begin
		`uvm_fatal(get_full_name(), "No virtual interface specified for env")
	end
  endfunction
  
  task run_phase(uvm_phase phase);
    forever
      begin
        sample_signals();
      end
  endtask
  
  task sample_signals();
    wait (apb_vi.apb.PSEL === 1'b1);
		
    apb_transaction_h = apb_transaction::type_id::create("apb_transaction_h", this);
    apb_transaction_h.apb_transfer = (this.apb_vi.apb.PWRITE) ? apb_transaction::WRITE : apb_transaction::READ;
    apb_transaction_h.addr = this.apb_vi.apb.PADDR;

    @ (posedge apb_vi.PCLK);
    wait (this.apb_vi.apb.PENABLE === 1'b1 && this.apb_vi.apb.PREADY === 1'b1);

    if(this.apb_vi.apb.PWRITE) 	
      apb_transaction_h.data = this.apb_vi.apb.PWDATA; 
    else 
      apb_transaction_h.data = this.apb_vi.apb.PRDATA;

    wait  (this.apb_vi.apb.PENABLE === 1'b0)
    `uvm_info(get_type_name(),
      $sformatf("APB %s transfer completed: ADDR=0x%0h, DATA=0x%0h",
                (apb_transaction_h.apb_transfer ? "WRITE" : "READ"),
                 apb_transaction_h.addr,
                (apb_transaction_h.apb_transfer ? apb_transaction_h.data : apb_vi.apb.PRDATA)),
      UVM_MEDIUM)
    
    a_port.write(apb_transaction_h);
  endtask: sample_signals
  
endclass: apb_monitor