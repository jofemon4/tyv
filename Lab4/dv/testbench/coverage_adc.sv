`ifndef _ADC_COV
`define _ADC_COV

class adc_coverage extends uvm_subscriber #(adc_mon_tr);
    `uvm_component_utils(adc_coverage)

    int vin_mv;
    int code;

    covergroup cg_in;
        cp_vin: coverpoint vin_mv {
            bins negative = {[$:-1]};
            bins zero = {0};
            bins low = {[1:333]};
            bins med = {[334:666]};
            bins high = {[667:999]};
            bins vref = {1000};
            bins above = {[1001:$]};
        }
    endgroup
    covergroup cg_out;
        cp_code: coverpoint code {
            bins zero = {0};
            bins codes[8] = {[1:254]};
            bins max = {255};
        }
    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg_in = new();
        cg_out = new();
    endfunction

    function void write(adc_mon_tr t);
        if(t.is_out) begin
            code = t.adc_q;
            cg_out.sample();
        end else begin
            vin_mv = int'(t.v_in * 1000);
            cg_in.sample();
        end
    endfunction
endclass : adc_coverage

`endif //_ADC_COV