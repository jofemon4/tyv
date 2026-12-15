`include "agent_adc.sv"
`include "adc_ref_model.sv"

class environment extends uvm_env;  
  `uvm_component_utils(environment)
  
  adc_agent adc_agt;
  //other agents

  virtual dut_if dut_vif;
  
  function new(string name, uvm_component parent);
    super.new(name,parent);
  endfunction
	
  function void build_phase(uvm_phase phase);
    adc_agt = adc_agent::type_id::create("adc_agt", this); 

  endfunction

  function void connect_phase(uvm_phase phase);
    assert(uvm_config_db #(virtual dut_if)::get(this,"", "dut_vif", dut_vif));
  endfunction
endclass : environment
