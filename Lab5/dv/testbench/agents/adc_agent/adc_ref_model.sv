`ifndef _ADC_REF_MODEL
`define _ADC_REF_MODEL

function automatic int expected_code(real v_in, real v_ref);
    int max_code;
    real delta;

    max_code = 2**`ADC_NLEVELS - 1;
    delta = v_ref / (max_code + 1);

    if(v_in <= 0.0)           return 0;
    else if (v_in >= v_ref)   return max_code;
    else return int'($floor(v_in / delta));
endfunction : expected_code

`endif //_ADC_REF_MODEL