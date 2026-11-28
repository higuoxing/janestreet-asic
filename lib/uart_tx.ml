open Hardcaml
open Signal

(* First milestone: an 8N1 UART transmitter. *)
let circuit ?(clocks_per_bit = 16) ?(name = "uart_tx") () =
  if clocks_per_bit < 2 then invalid_arg "clocks_per_bit must be at least 2";
  let rec bits_needed n =
    if n <= 1 then 0 else 1 + bits_needed ((n / 2) + (n mod 2))
  in
  let clk = Signal.input "clk" 1 in
  let rst_n = Signal.input "rst_n" 1 in
  let start = Signal.input "start" 1 in
  let data = Signal.input "data" 8 in
  let spec = Reg_spec.create ~clock:clk ~clear:~:rst_n () in
  let busy = Always.Variable.reg ~width:1 spec in
  let ticks = Always.Variable.reg ~width:(bits_needed clocks_per_bit) spec in
  let bit_index = Always.Variable.reg ~width:4 spec in
  let shifter = Always.Variable.reg ~width:8 spec in
  let tx = Always.Variable.wire ~default:Signal.vdd in
  let launch = start &: ~:(busy.value) in
  let bit_end = ticks.value ==:. clocks_per_bit - 1 in
  let open Always in
  compile
    [
      if_ launch
        [
          busy <-- Signal.vdd; ticks <--. 0; bit_index <--. 0; shifter <-- data;
        ]
        [
          when_ busy.value
            [
              if_ bit_end
                [
                  ticks <--. 0;
                  if_ (bit_index.value ==:. 9)
                    [ busy <--. 0 ]
                    [
                      bit_index <-- bit_index.value +:. 1;
                      when_
                        (bit_index.value >=:. 1 &: (bit_index.value <=:. 8))
                        [
                          shifter
                          <-- Signal.gnd @: Signal.select shifter.value 7 1;
                        ];
                    ];
                ]
                [ ticks <-- ticks.value +:. 1 ];
            ];
        ];
      when_ busy.value
        [
          if_ (bit_index.value ==:. 0)
            [ tx <-- Signal.gnd ]
            [
              if_ (bit_index.value ==:. 9)
                [ tx <-- Signal.vdd ]
                [ tx <-- Signal.select shifter.value 0 0 ];
            ];
        ];
    ];
  Circuit.create_exn ~name
    [ Signal.output "tx" tx.value; Signal.output "busy" busy.value ]
