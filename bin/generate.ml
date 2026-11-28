let () =
  let circuit =
    match Array.to_list Sys.argv with
    | [ _ ] -> Protocol_emulator.Uart_tx.circuit ()
    | [ _; "tangnano20k" ] ->
        Protocol_emulator.Uart_tx.circuit ~clocks_per_bit:27
          ~name:"uart_tx_27mhz" ()
    | _ -> failwith "usage: generate.exe [tangnano20k]"
  in
  Hardcaml.Rtl.print Hardcaml.Rtl.Language.Verilog circuit
