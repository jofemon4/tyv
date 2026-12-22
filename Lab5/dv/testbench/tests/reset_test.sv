class reset_test extends base_test;
    `uvm_component_utils(reset_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        adc_static_seq seq;

        phase.raise_objection(this);
        wait_unreset();
        seq = adc_static_seq::type_id::create("seq");
        seq.level_mv = 1000;
        seq.dur_ns = 200;

        seq.start(env.adc_agt.m_sequencer);

        set_reset(0);
        repeat (5) begin
           @(posedge env.dut_vif.clk);
           reset_chk: assert (env.dut_vif.data_ready == 0 && env.dut_vif.adc_q == 0) 
           else `uvm_error("RESET", $sformatf("En reset: adc_q = %0d, data_ready = %0d", env.dut_vif.adc_q, env.dut_vif.data_ready))
        end

        set_reset(1);
        seq.start(env.adc_agt.m_sequencer);
        recover_chk: assert(env.dut_vif.adc_q == 255)
            else `uvm_error("RESET", $sformatf("Tras el reset: adc_q = %0d, esperado = 255", env.dut_vif.adc_q))

        phase.drop_objection(this);
    endtask : run_phase

endclass : reset_test