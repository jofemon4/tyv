`include "agent_adc.sv"
`include "adc_ref_model.sv"
`include "scoreboard_adc.sv"

class environment extends uvm_env;  
  `uvm_component_utils(environment)
  
  adc_agent adc_agt;
  adc_scoreboard adc_scb;
  //other agents

  virtual dut_if dut_vif;
  
  function new(string name, uvm_component parent);
    super.new(name,parent);
  endfunction
	
  function void build_phase(uvm_phase phase);
    adc_agt = adc_agent::type_id::create("adc_agt", this); 
    adc_scb = adc_scoreboard::type_id::create("adc_scb", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    assert(uvm_config_db #(virtual dut_if)::get(this,"", "dut_vif", dut_vif));
    adc_agt.monitor.port.connect(adc_scb.item_imp);
  endfunction
endclass : environment
