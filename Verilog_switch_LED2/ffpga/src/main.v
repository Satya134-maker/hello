
(* top *)
module Verilog_switch_LED2 (

    // Two tactile push-button inputs
    (* iopad_external_pin *) input wire sw_in,
    (* iopad_external_pin *) input wire sw_in_1,

    // LED 1 output and output enable
    (* iopad_external_pin *) output wire ext_led,
    (* iopad_external_pin *) output wire ext_led_en,

    // LED 2 output and output enable
    (* iopad_external_pin *) output wire ext_led_1,
    (* iopad_external_pin *) output wire ext_led_en_1,

    // Buzzer output and output enable
    (* iopad_external_pin *) output wire ext_buzzer,
    (* iopad_external_pin *) output wire ext_buzzer_en

);

    // Enable all three FPGA GPIO output drivers
    assign ext_led_en     = 1'b1;
    assign ext_led_en_1   = 1'b1;
    assign ext_buzzer_en  = 1'b1;

    // Button 1 controls LED 1
    assign ext_led = ~sw_in;

    // Button 2 controls LED 2
    assign ext_led_1 = ~sw_in_1;

    // Either button activates the buzzer
    assign ext_buzzer = (~sw_in) | (~sw_in_1);

endmodule
