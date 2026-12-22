`ifndef _ADC_DRV
`define _ADC_DRV

class adc_driver extends uvm_driver #(adc_transaction);
    `uvm_component_utils(adc_driver)

    virtual dut_if dut_vif;
    int clk_ns = 10;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    function void connect_phase(uvm_phase phase);
        assert(uvm_config_db #(virtual dut_if)::get(this,"", "dut_vif", dut_vif)); 
    endfunction : connect_phase

    task run_phase(uvm_phase phase);
        adc_transaction req;
    
        forever begin
            fork
                forever begin
                    seq_item_port.get_next_item(req);
                    `uvm_info("DRV", $sformatf("Generando %s", req.sig_type.name()), UVM_LOW);


                    case(req.sig_type)
                        SIG_STATIC: static_signal(req);
                        SIG_RAMP: ramp_signal(req);
                        SIG_SINE: sine_signal(req);
                    endcase

                    seq_item_port.item_done();
                end
            join_any;
        end
  endtask : run_phase

  task static_signal(adc_transaction req);
    int n_ciclos = req.dur_ns / clk_ns;
    for (int i = 0; i < n_ciclos; i++) begin
        dut_vif.v_in = req.static_mv/1000.0;
        @(posedge dut_vif.clk);
    end
  endtask: static_signal

  task ramp_signal(adc_transaction req);
    int n_ciclos = req.dur_ns / clk_ns;
    for (int i = 0; i < n_ciclos; i++) begin
        dut_vif.v_in = (req.ramp_init_mv + (req.ramp_finish_mv - req.ramp_init_mv) * real'(i) / n_ciclos) / 1000.0;
        @(posedge dut_vif.clk);
    end
  endtask: ramp_signal

  task sine_signal(adc_transaction req);
    int n_ciclos = req.dur_ns / clk_ns;
    real t;
    for (int i = 0; i < n_ciclos; i++) begin
        t = i * clk_ns * 1e-9;
        dut_vif.v_in = (req.sine_offset_mv + req.sine_amp_mv * $sin(2 * 3.1416 * req.sine_frec_khz * 1e3 * t)) / 1000.0;
        @(posedge dut_vif.clk);
    end
  endtask: sine_signal
endclass : adc_driver

`endif //_ADC_DRV