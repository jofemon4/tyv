`ifndef _ADC_SCB
`define _ADC_SCB

class adc_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(adc_scoreboard)

    uvm_analysis_imp #(adc_mon_tr, adc_scoreboard) item_imp;

    int buffer = 2;
    real vin_q[$];
    real vref_q[$];

    int n_checked = 0;
    int n_errors = 0;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        item_imp = new("item_imp", this);
        if($test$plusargs("ADC_DELAY")) begin
            buffer = 1;
            `uvm_info("SCB", "Modo ADC_DELAY: buffer = 1 muestra", UVM_LOW)
        end
    endfunction

    function void write(adc_mon_tr tr);
        real v_in_old, v_ref_old;
        int exp_code;
        
        vin_q.push_back(tr.v_in);
        vref_q.push_back(tr.v_ref);

        if (vin_q.size() > buffer) begin
            v_in_old = vin_q.pop_front();
            v_ref_old = vref_q.pop_front();


            exp_code = expected_code(v_in_old, v_ref_old);
            n_checked++;

            if(tr.adc_q != exp_code) begin
                n_errors++;
                `uvm_error("SCB", $sformatf("v_in=%0.3f V: adc_q=%0d, esperando=%0d", v_in_old, tr.adc_q, exp_code))
            end
        end
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("SCB", $sformatf("Muestras comprobadas: %0d, errores: %0d", n_checked, n_errors), UVM_LOW)
    endfunction

endclass : adc_scoreboard

`endif //_ADC_SCB