`ifndef _ADC_MON
`define _ADC_MON

class adc_monitor extends uvm_monitor;
    `uvm_component_utils(adc_monitor)

    uvm_analysis_port #(adc_mon_tr) port;
    virtual dut_if dut_vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    function void build_phase(uvm_phase phase);
        port = new("port", this);
    endfunction: build_phase

    function void connect_phase(uvm_phase phase);
        assert(uvm_config_db #(virtual dut_if)::get(this,"", "dut_vif", dut_vif));
    endfunction: connect_phase

    task run_phase(uvm_phase phase);
        adc_mon_tr tr;

        fork
            forever begin
                @(posedge dut_vif.clk);
                if(dut_vif.data_ready == 1) begin
                    tr = new();
                    tr.v_in = dut_vif.v_in;
                    tr.v_ref = dut_vif.v_ref;
                    tr.adc_q = dut_vif.adc_q;
                    port.write(tr);
                end
            end
        join_none
    endtask: run_phase
endclass : adc_monitor

`endif //_ADC_MON