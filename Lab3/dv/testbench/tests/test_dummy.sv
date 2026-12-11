class test_dummy extends base_test;
  `uvm_component_utils(test_dummy)
  
  function new(string name, uvm_component parent);
    super.new(name,parent);
  endfunction
  
  task run_phase(uvm_phase phase);
    adc_basic_seq seq;
    phase.raise_objection(this);
    `uvm_info(get_name(), "  ** TEST **", UVM_LOW)
    wait_unreset();
    `uvm_info(get_name(), "Reset free", UVM_LOW)
    seq = adc_basic_seq::type_id::create("seq");
    seq.start(env.adc_agt.m_sequencer);
	  #100us;
 	  phase.drop_objection(this);
  endtask



endclass : test_dummy
