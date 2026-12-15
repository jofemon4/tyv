class enable_test extends base_test;
    `uvm_component_utils(enable_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        adc_static_seq seq;

        phase.raise_objection(this);
        wait_unreset();
        seq = adc_static_seq::type_id::create("seq");
        seq.level_mv = 500;
        seq.dur_ns = 200;

        seq.start(env.adc_agt.m_sequencer);

        set_enable(0);
        repeat (2) @(posedge env.dut_vif.clk);
        repeat (20) begin
            @(posedge env.dut_vif.clk);
            enable_chk: assert(env.dut_vif.data_ready == 0 && env.dut_vif.adc_q == 0)
                else `uvm_error("ENABLE", $sformatf("Con enable = 0: adc_q = %0d, data_ready = %0d", env.dut_vif.adc_q, env.dut_vif.data_ready))
        end

        set_enable(1);
        seq.start(env.adc_agt.m_sequencer);

        phase.drop_objection(this);
    endtask : run_phase
endclass : enable_test