`ifndef _DUT_IF
`define _DUT_IF
`define ADC_NLEVELS 8

interface dut_if();
  logic reset_n;
  logic clk;
  logic enable;
  real v_in;
  real v_ref;

  logic data_ready;
  logic[`ADC_NLEVELS-1:0] adc_q;

  bit delay_mode;
  initial delay_mode = $test$plusargs("ADC_DELAY");

  dr_reset_chk: assert property (@(posedge clk) !reset_n |-> !data_ready)
    else `uvm_error("SVA", "data_ready activo durante el reset")

  dr_enable_chk: assert property (@(posedge clk) disable iff (!reset_n) !enable |=> !data_ready)
    else `uvm_error("SVA", "data_ready activo con enable = 0")

  dr_ready_chk: assert property (@(posedge clk) disable iff(!reset_n || delay_mode) enable |=> data_ready)
    else `uvm_error("SVA", "Sin delay: data_ready no se activa con enable = 1")

  dr_delay_chk: assert property (@(posedge clk) disable iff(!reset_n || !delay_mode || !enable) $rose(data_ready) |=> !data_ready[*8] ##1 data_ready)
    else `uvm_error("SVA", "Con delay: data_ready no sigue el patron 1 ciclo / 8 ciclos")  

  covergroup cg_enable @(posedge clk);
    cp_enable: coverpoint enable;
    cp_trans: coverpoint enable {
      bins on_off = (1 => 0);
      bins off_on = (0 => 1);
    }
  endgroup
  cg_enable cg_enable_inst = new();

endinterface

`endif // _DUT_IF