class delay_test extends base_test;
    `uvm_component_utils(delay_test);

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        adc_static_seq seq;
        int levels[] = '{0, 100, 200, 300, 500, 600, 999, 1000};

        phase.raise_objection(this);
        wait_unreset();
        seq = adc_static_seq::type_id::create("seq");

        foreach(levels[i]) begin

            seq.level_mv = levels[i];
            seq.dur_ns = 500;
            seq.start(env.adc_agt.m_sequencer);
        end

        phase.drop_objection(this);
    endtask
endclass