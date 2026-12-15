class fixed_conversion_test extends base_test;
    `uvm_component_utils(fixed_conversion_test);

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        adc_static_seq seq;
        int levels[] = '{0, 100, 200, 300, 500, 600, 999, 1000};
        int exp_code;

        phase.raise_objection(this);
        wait_unreset();
        seq = adc_static_seq::type_id::create("seq");

        foreach(levels[i]) begin

            seq.level_mv = levels[i];
            seq.start(env.adc_agt.m_sequencer);

            exp_code = expected_code(levels[i] / 1000.0, env.dut_vif.v_ref);
            output_value_chk: assert (env.dut_vif.adc_q == exp_code)
                else `uvm_error("FIXED", $sformatf("v_in = %0d mV: adc_q = %0d, esperado = %0d", levels[i], env.dut_vif.adc_q, exp_code))
        end

        phase.drop_objection(this);
    endtask : run_phase

endclass : fixed_conversion_test