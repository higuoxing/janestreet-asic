`default_nettype none
module uart_tx_formal #(
    parameter integer CLOCKS_PER_BIT = 16
) (
    input wire       clk,
    input wire       rst_n,
    input wire       start,
    input wire [7:0] data
);
  localparam integer PHASE_BITS = (CLOCKS_PER_BIT > 1) ? $clog2(CLOCKS_PER_BIT) : 1;

  wire tx;
  wire busy;
  uart_tx #(
      .CLOCKS_PER_BIT(CLOCKS_PER_BIT)
  ) dut (
      .clk(clk),
      .rst_n(rst_n),
      .start(start),
      .data(data),
      .tx(tx),
      .busy(busy)
  );

  reg expected_busy;
  reg [PHASE_BITS-1:0] phase;
  reg [3:0] symbol;
  reg [7:0] captured_data;
  reg previous_busy;
  reg past_valid = 1'b0;
  initial assume (!rst_n);

  always @(posedge clk) begin
    past_valid <= 1'b1;
    previous_busy <= rst_n && expected_busy;
    if (!rst_n) begin
      expected_busy <= 1'b0;
      phase <= {PHASE_BITS{1'b0}};
      symbol <= 4'd0;
      captured_data <= 8'd0;
    end else if (!expected_busy && start) begin
      expected_busy <= 1'b1;
      phase <= {PHASE_BITS{1'b0}};
      symbol <= 4'd0;
      captured_data <= data;
    end else if (expected_busy) begin
      if (phase == CLOCKS_PER_BIT - 1) begin
        phase <= {PHASE_BITS{1'b0}};
        if (symbol == 4'd9) expected_busy <= 1'b0;
        else symbol <= symbol + 4'd1;
      end else phase <= phase + 1'b1;
    end
  end

  wire expected_tx = !expected_busy || symbol == 4'd9 ? 1'b1 :
                     symbol == 4'd0 ? 1'b0 : captured_data[symbol-4'd1];

  always @(posedge clk) begin
    if (past_valid) begin
      assert (busy == expected_busy);
      assert (tx == expected_tx);
    end

    cover (past_valid && rst_n && expected_busy && symbol == 4'd9 && phase == CLOCKS_PER_BIT - 1);
    cover (past_valid && !rst_n && expected_busy && symbol >= 4'd1 && symbol <= 4'd8);
    cover (past_valid && rst_n && start && expected_busy && symbol == 4'd4);
    cover (past_valid && rst_n && start && !expected_busy && previous_busy);
  end
endmodule
