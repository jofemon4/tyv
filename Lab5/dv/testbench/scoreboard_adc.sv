`ifndef _ADC_SCB
`define _ADC_SCB

`uvm_analysis_imp_decl(_in)
`uvm_analysis_imp_decl(_out)

class adc_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(adc_scoreboard)

    uvm_analysis_imp_in #(adc_mon_tr, adc_scoreboard) in_imp;
    uvm_analysis_imp_out #(adc_mon_tr, adc_scoreboard) out_imp;

    int clk = 10;
    int buffer = 2;
    real vin_at[time];
    real vref_at[time];

    int n_checked = 0;
    int n_errors = 0;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        in_imp = new("in_imp", this);
        out_imp = new("out_imp", this);
        if($test$plusargs("ADC_DELAY")) begin
            buffer = `ADC_NLEVELS + 1;
            `uvm_info("SCB", $sformatf("Modo ADC_DELAY: buffer = %0d ciclos", buffer), UVM_LOW)
        end
    endfunction

    function void write_in(adc_mon_tr tr);
        vin_at[tr.t] = tr.v_in;
        vref_at[tr.t] = tr.v_ref;
    endfunction

    function void write_out(adc_mon_tr tr);
        time t_in;
        int exp_code;
        
        t_in = tr.t - buffer * clk;                   

        if (!vin_at.exists(t_in)) begin     
            `uvm_warning("SCB", $sformatf("Sin entrada para la salida de t=%0t", tr.t))
            return;
        end

        exp_code = expected_code(vin_at[t_in], vref_at[t_in]);
        n_checked++;
        if (tr.adc_q != exp_code) begin
            n_errors++;
            `uvm_error("SCB", $sformatf("v_in=%0.3f V: adc_q=%0d, esperado=%0d", vin_at[t_in], tr.adc_q, exp_code))
        end
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("SCB", $sformatf("Muestras comprobadas: %0d, errores: %0d", n_checked, n_errors), UVM_LOW)
    endfunction

endclass : adc_scoreboard

`endif //_ADC_SCB