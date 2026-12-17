`include "agent_adc.sv"
`include "adc_ref_model.sv"
`include "scoreboard_adc.sv"
`include "coverage_adc.sv"

class environment extends uvm_env;  
  `uvm_component_utils(environment)
  
  adc_agent adc_agt;
  adc_scoreboard adc_scb;
  adc_coverage adc_cov;
  //other agents

  virtual dut_if dut_vif;
  
  function new(string name, uvm_component parent);
    super.new(name,parent);
  endfunction
	
  function void build_phase(uvm_phase phase);
    adc_agt = adc_agent::type_id::create("adc_agt", this); 
    adc_scb = adc_scoreboard::type_id::create("adc_scb", this);
    adc_cov = adc_coverage::type_id::create("adc_cov", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    assert(uvm_config_db #(virtual dut_if)::get(this,"", "dut_vif", dut_vif));
    adc_agt.monitor_in.port.connect(adc_scb.in_imp);
    adc_agt.monitor_out.port.connect(adc_scb.out_imp);
    adc_agt.monitor_in.port.connect(adc_cov.analysis_export);
    adc_agt.monitor_out.port.connect(adc_cov.analysis_export);
  endfunction
endclass : environment
