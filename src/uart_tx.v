// 8N1 UART transmitter. start is accepted only while idle.
`default_nettype none
module uart_tx #(
    parameter integer CLOCKS_PER_BIT = 16
) (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       start,
    input  wire [7:0] data,
    output wire       tx,
    output reg        busy
);
  // Count down as in ZipCPU's txuartlite; size the counter for this bit period.
  localparam integer TIMING_BITS = (CLOCKS_PER_BIT > 1) ? $clog2(CLOCKS_PER_BIT) : 1;
  reg [TIMING_BITS-1:0] ticks;
  reg [3:0] bit_index;
  reg [7:0] shifter;

  assign tx = !busy || bit_index == 4'd9 ? 1'b1 : bit_index == 4'd0 ? 1'b0 : shifter[0];

  always @(posedge clk) begin
    if (!rst_n) begin
      busy <= 1'b0;
      ticks <= {TIMING_BITS{1'b0}};
      bit_index <= 4'd0;
      shifter <= 8'd0;
    end else if (start && !busy) begin
      busy <= 1'b1;
      ticks <= CLOCKS_PER_BIT[TIMING_BITS-1:0] - 1'b1;
      bit_index <= 4'd0;
      shifter <= data;
    end else if (busy) begin
      if (ticks == {TIMING_BITS{1'b0}}) begin
        ticks <= CLOCKS_PER_BIT[TIMING_BITS-1:0] - 1'b1;
        if (bit_index == 4'd9) begin
          busy <= 1'b0;
        end else begin
          bit_index <= bit_index + 4'd1;
          if (bit_index >= 4'd1 && bit_index <= 4'd8) shifter <= {1'b0, shifter[7:1]};
        end
      end else begin
        ticks <= ticks - 1'b1;
      end
    end
  end
endmodule
