`ifndef _ADC_SEQ
`define _ADC_SEQ

`include "transaction_adc.sv"

class adc_basic_seq extends uvm_sequence #(adc_transaction);
    `uvm_object_utils(adc_basic_seq)

    function new(string name = "adc_basic_seq");
        super.new(name);
    endfunction

    task body();
        adc_transaction tr;

        // Static voltage
        tr = adc_transaction::type_id::create("tr");
        start_item(tr);
        tr.sig_type = SIG_STATIC;
        tr.dur_ns = 3000;
        tr.static_v = 0.5;
        finish_item(tr);
        // Ramp
        tr = adc_transaction::type_id::create("tr");
        start_item(tr);
        tr.sig_type = SIG_RAMP;
        tr.dur_ns = 3000;
        tr.ramp_init = 0;
        tr.ramp_finish = 1;
        finish_item(tr);
        // Sine
        tr = adc_transaction::type_id::create("tr");
        start_item(tr);
        tr.sig_type = SIG_SINE;
        tr.dur_ns = 3000;
        tr.sine_amp = 0.2;
        tr.sine_offset = 0.5;
        tr.sine_frec = 1e6;
        finish_item(tr);
    endtask : body
endclass : adc_basic_seq

`endif // _ADC_SEQ