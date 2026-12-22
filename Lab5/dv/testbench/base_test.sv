`include "environment.sv"

class base_test extends uvm_test;
  
  environment env;
  
  `uvm_component_utils(base_test)
  
  function new(string name, uvm_component parent);
    super.new(name,parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
    env = environment::type_id::create("env", this);
  endfunction
  
  task wait_unreset();
    @(posedge env.dut_vif.reset_n);
  endtask

  task set_vref(real v);
    @(negedge env.dut_vif.clk);
    env.dut_vif.v_ref = v;
    `uvm_info("BASE", $sformatf("v_ref = %0.03f V", v), UVM_LOW)
  endtask : set_vref

  task set_enable(bit e);
    @(negedge env.dut_vif.clk);
    env.dut_vif.enable = e;
    `uvm_info("BASE", $sformatf("enable = %0d", e), UVM_LOW)
  endtask

  task set_reset(bit r);
   @(negedge env.dut_vif.clk);
   env.dut_vif.reset_n = r;
   `uvm_info("BASE", $sformatf("reset = %0d", r), UVM_LOW) 
  endtask : set_reset

  function void end_of_elaboration_phase(uvm_phase phase);
    uvm_top.print_topology();
  endfunction

endclass
