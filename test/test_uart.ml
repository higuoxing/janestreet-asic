open Hardcaml

let expect_port port ~expected ~context =
  let actual = Bits.to_int !port in
  if actual <> expected then
    failwith (Printf.sprintf "%s: expected %d, got %d" context expected actual)

let test_uart ~clocks_per_bit =
  let sim =
    Cyclesim.create (Protocol_emulator.Uart_tx.circuit ~clocks_per_bit ())
  in
  let rst_n = Cyclesim.in_port sim "rst_n" in
  let start = Cyclesim.in_port sim "start" in
  let data = Cyclesim.in_port sim "data" in
  let tx = Cyclesim.out_port sim "tx" in
  let busy = Cyclesim.out_port sim "busy" in
  let busy_before = Cyclesim.out_port ~clock_edge:Side.Before sim "busy" in
  rst_n := Bits.gnd;
  start := Bits.vdd;
  Cyclesim.cycle sim;
  expect_port tx ~expected:1 ~context:"reset TX";
  expect_port busy ~expected:0 ~context:"reset busy";
  rst_n := Bits.vdd;
  start := Bits.gnd;
  for byte = 0 to 255 do
    data := Bits.of_int ~width:8 byte;
    start := Bits.vdd;
    Cyclesim.cycle sim;
    start := Bits.gnd;
    for bit_number = 0 to 9 do
      let expected_bit =
        if bit_number = 0 then 0
        else if bit_number = 9 then 1
        else (byte lsr (bit_number - 1)) land 1
      in
      for tick = 0 to clocks_per_bit - 1 do
        let context =
          Printf.sprintf "byte 0x%02X bit %d tick %d" byte bit_number tick
        in
        expect_port tx ~expected:expected_bit ~context;
        expect_port busy ~expected:1 ~context:(context ^ " busy");
        Cyclesim.cycle sim
      done
    done;
    expect_port tx ~expected:1 ~context:"frame end TX";
    expect_port busy ~expected:0 ~context:"frame end busy"
  done;
  (* Reset during a frame must return the transmitter to idle. *)
  start := Bits.vdd;
  Cyclesim.cycle sim;
  start := Bits.gnd;
  for _ = 1 to 20 do
    Cyclesim.cycle sim
  done;
  rst_n := Bits.gnd;
  start := Bits.vdd;
  Cyclesim.cycle_before_clock_edge sim;
  expect_port busy_before ~expected:1 ~context:"before reset clock edge busy";
  Cyclesim.cycle_at_clock_edge sim;
  Cyclesim.cycle_after_clock_edge sim;
  expect_port tx ~expected:1 ~context:"mid-frame reset TX";
  expect_port busy ~expected:0 ~context:"mid-frame reset busy";
  rst_n := Bits.vdd;
  start := Bits.gnd;
  Printf.printf
    "OCaml Cyclesim: 256 UART frames and reset passed (%d clocks/bit)\n"
    clocks_per_bit

let () =
  test_uart ~clocks_per_bit:16;
  test_uart ~clocks_per_bit:27
