class apb_test extends uvm_test;
  `uvm_component_utils(apb_test)
  
  apb_env apb_env_h;
  virtual apb_if apb_vi;
  
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
	super.build_phase(phase);
    apb_env_h = apb_env::type_id::create("apb_env_h", this);
    
    if (!uvm_config_db#(virtual apb_if)::get(null, "", "apb_vi", apb_vi)) begin
      `uvm_fatal(get_full_name(), "No interface (test)")
	end
  endfunction
  
  task run_phase(uvm_phase phase);
    apb_sequence apb_seq;
    apb_seq = apb_sequence::type_id::create("apb_seq");
    phase.raise_objection(this);
    apb_seq.start(apb_env_h.apb_agent_h.apb_sequencer_h);
    phase.drop_objection(this);
  endtask: run_phase
endclass: apb_test