`ifndef _ADC_TR
`define _ADC_TR

typedef enum {SIG_STATIC, SIG_RAMP, SIG_SINE} sig_type_e;

class adc_transaction extends uvm_sequence_item;
    rand sig_type_e sig_type;
    rand int dur_ns;
    rand real static_mv;
    rand real ramp_init_mv;
    rand real ramp_finish_mv;
    rand real sine_amp_mv;
    rand real sine_offset_mv;
    rand real sine_frec_khz;

    constraint c_dur {dur_ns inside {[100:5000]};}
    constraint c_volts { soft static_mv      inside {[0:1000]};
                         soft ramp_init_mv   inside {[0:1000]};
                         soft ramp_finish_mv inside {[0:1000]};
                         soft sine_offset_mv inside {[0:1000]};
                         soft sine_amp_mv    inside {[0:500]};
                         soft sine_offset_mv + sine_amp_mv <= 1000;
                         soft sine_offset_mv - sine_amp_mv >= 0; }
    constraint c_frec { sine_frec_khz inside {[100:5000]};}

    `uvm_object_utils_begin(adc_transaction)
        `uvm_field_enum(sig_type_e, sig_type, UVM_ALL_ON)
        `uvm_field_int(dur_ns, UVM_ALL_ON)
        `uvm_field_real(static_mv, UVM_ALL_ON)
        `uvm_field_real(ramp_init_mv, UVM_ALL_ON)
        `uvm_field_real(ramp_finish_mv, UVM_ALL_ON)
        `uvm_field_real(sine_amp_mv, UVM_ALL_ON)
        `uvm_field_real(sine_offset_mv, UVM_ALL_ON)
        `uvm_field_real(sine_frec_khz, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "");
        super.new(name);
    endfunction
endclass : adc_transaction

class adc_mon_tr extends uvm_sequence_item;
    real v_in;
    real v_ref;
    logic [`ADC_NLEVELS-1:0] adc_q;
    time t;
    bit is_out;

    `uvm_object_utils_begin(adc_mon_tr)
        `uvm_field_real(v_in, UVM_ALL_ON)
        `uvm_field_real(v_ref, UVM_ALL_ON)
        `uvm_field_int(adc_q, UVM_ALL_ON)
        `uvm_field_int(t, UVM_ALL_ON)
        `uvm_field_int(is_out, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "");
        super.new(name);
    endfunction: new
endclass: adc_mon_tr

`endif // _ADC_TR