class conversion_test extends base_test;
`uvm_component_utils(conversion_test)

function new(string name, uvm_component parent);
    super.new(name, parent);
endfunction

task run_phase(uvm_phase phase);
    adc_ramp_seq ramp_seq;
    adc_sine_seq sine_seq;
    adc_static_seq static_seq;

    phase.raise_objection(this);
    wait_unreset();

    ramp_seq = adc_ramp_seq::type_id::create("ramp_seq");
    sine_seq = adc_sine_seq::type_id::create("sine_seq");
    static_seq = adc_static_seq::type_id::create("static_seq");

    ramp_seq.init_mv = 0;
    ramp_seq.finish_mv = 1000;
    ramp_seq.dur_ns = 5000;
    ramp_seq.start(env.adc_agt.m_sequencer);

    sine_seq.start(env.adc_agt.m_sequencer);

    static_seq.level_mv = 1500;
    static_seq.start(env.adc_agt.m_sequencer);

    static_seq.level_mv = -100;
    static_seq.start(env.adc_agt.m_sequencer);

    set_vref(0.5);
    static_seq.level_mv = 250;
    static_seq.start(env.adc_agt.m_sequencer);

    phase.drop_objection(this);

endtask

endclass : conversion_test