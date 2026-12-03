`ifndef _ADC_AGT
`define _ADC_AGT

`include "transaction_adc.sv"
`include "driver_adc.sv"
`include "monitor_adc.sv"

class adc_agent extends uvm_agent;
    `uvm_component_utils(adc_agent)

    adc_driver driver;
    uvm_sequencer #(adc_transaction) m_sequencer;
    adc_monitor monitor;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    function void build_phase(uvm_phase phase);
        driver = adc_driver::type_id::create("driver", this);
        m_sequencer = uvm_sequencer #(adc_transaction)::type_id::create("m_sequencer", this);
        monitor = adc_monitor::type_id::create("monitor", this);
    endfunction : build_phase

    function void connect_phase(uvm_phase phase);
        driver.seq_item_port.connect(m_sequencer.seq_item_export);
    endfunction : connect_phase
endclass : adc_agent

`endif //_ADC_AGT