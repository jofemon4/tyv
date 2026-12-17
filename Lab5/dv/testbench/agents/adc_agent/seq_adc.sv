`ifndef _ADC_SEQ
`define _ADC_SEQ

`include "transaction_adc.sv"

class adc_basic_seq extends uvm_sequence #(adc_transaction);
    `uvm_object_utils(adc_basic_seq)

    function new(string name = "adc_basic_seq");
        super.new(name);
    endfunction

    virtual task body();
        `uvm_info(get_type_name(), "adc_basic_seq started", UVM_LOW)

        `uvm_do_with(req, { req.sig_type == SIG_STATIC;
                            req.dur_ns == 3000;
                            req.static_mv == 500;})

        `uvm_do_with(req, { req.sig_type == SIG_RAMP;
                            req.dur_ns == 3000;
                            req.ramp_init_mv == 0;
                            req.ramp_finish_mv == 1000;})
        
        `uvm_do_with(req, { req.sig_type == SIG_SINE;
                            req.dur_ns == 3000;
                            req.sine_amp_mv == 200;
                            req.sine_offset_mv == 500;
                            req.sine_frec_khz == 1000;})
    endtask : body
endclass : adc_basic_seq

class adc_static_seq extends uvm_sequence #(adc_transaction);
    `uvm_object_utils(adc_static_seq);

    function new(string name = "adc_static_seq");
        super.new(name);
    endfunction

    int level_mv = 500;
    int dur_ns = 200;

    virtual task body();
        `uvm_do_with(req, { req.sig_type == SIG_STATIC;
                            req.static_mv == local::level_mv;
                            req.dur_ns == local::dur_ns;})
    endtask
endclass : adc_static_seq

class adc_ramp_seq extends uvm_sequence #(adc_transaction);
    `uvm_object_utils(adc_ramp_seq);

    function new(string name = "adc_ramp_seq");
        super.new(name);
    endfunction

    int dur_ns = 3000;
    int init_mv = 0;
    int finish_mv = 1000;

    virtual task body();
        `uvm_do_with(req, { req.sig_type == SIG_RAMP;
                            req.ramp_init_mv == local::init_mv;
                            req.ramp_finish_mv == local::finish_mv;
                            req.dur_ns == local::dur_ns;})
    endtask
endclass : adc_ramp_seq

class adc_sine_seq extends uvm_sequence #(adc_transaction);
    `uvm_object_utils(adc_sine_seq);

    function new(string name = "adc_sine_seq");
        super.new(name);
    endfunction

    int dur_ns = 3000;
    int offset_mv = 500;
    int amp_mv = 200;
    int frec_khz = 1000;

    virtual task body();
        `uvm_do_with(req, { req.sig_type == SIG_SINE;
                            req.dur_ns == local::dur_ns;
                            req.sine_offset_mv == local::offset_mv;
                            req.sine_amp_mv == local::amp_mv;
                            req.sine_frec_khz == local::frec_khz;})
    endtask
endclass : adc_sine_seq

`endif // _ADC_SEQ