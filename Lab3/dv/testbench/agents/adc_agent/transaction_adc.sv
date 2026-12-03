`ifndef _ADC_TR
`define _ADC_TR

typedef enum {SIG_STATIC, SIG_RAMP, SIG_SINE} sig_type_e;

class adc_transaction extends uvm_sequence_item;
    sig_type_e sig_type;
    int dur_ns;
    real static_v;
    real ramp_init;
    real ramp_finish;
    real sine_amp;
    real sine_offset;
    real sine_frec;

    `uvm_object_utils_begin(adc_transaction)
        `uvm_field_enum(sig_type_e, sig_type, UVM_ALL_ON)
        `uvm_field_int(dur_ns, UVM_ALL_ON)
        `uvm_field_real(static_v, UVM_ALL_ON)
        `uvm_field_real(ramp_init, UVM_ALL_ON)
        `uvm_field_real(ramp_finish, UVM_ALL_ON)
        `uvm_field_real(sine_amp, UVM_ALL_ON)
        `uvm_field_real(sine_offset, UVM_ALL_ON)
        `uvm_field_real(sine_frec, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "");
        super.new(name);
    endfunction
endclass : adc_transaction

class adc_mon_tr extends uvm_sequence_item;
    real v_in;
    logic [`ADC_NLEVELS-1:0] adc_q;

    `uvm_object_utils_begin(adc_mon_tr)
        `uvm_field_real(v_in, UVM_ALL_ON)
        `uvm_field_int(adc_q, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "");
        super.new(name);
    endfunction: new
endclass: adc_mon_tr

`endif // _ADC_TR