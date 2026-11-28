// Tiny Tapeout CMOS5L top level. uart_tx.v is generated from lib/uart_tx.ml.
`default_nettype none
module tt_um_protocol_emulator (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);
  wire tx;
  wire busy;

  uart_tx transmitter (
      .clk(clk),
      .rst_n(rst_n),
      .start(uio_in[0]),
      .data(ui_in),
      .tx(tx),
      .busy(busy)
  );

  assign uo_out  = {6'b0, busy, tx};
  assign uio_out = 8'b0;
  assign uio_oe  = 8'b0;
  wire _unused = &{ena, uio_in[7:1], 1'b0};
endmodule
`default_nettype wire
