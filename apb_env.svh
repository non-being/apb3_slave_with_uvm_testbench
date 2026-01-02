class apb_env extends uvm_env;
  `uvm_component_utils(apb_env)
  
  apb_agent apb_agent_h;
  virtual apb_if apb_vi;
  
  function new(string name, uvm_component parent);
    super.new(name, parent);
    
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    apb_agent_h = apb_agent::type_id::create("apb_agent_h",this);
    
    if (!uvm_config_db#(virtual apb_if)::get(null, "", "apb_vi", apb_vi)) begin
      `uvm_fatal(get_full_name(), "No interface (env)")
	end
  endfunction
  
endclass: apb_env