`timescale 1ns / 1ps
module tb_uart_tx #(
    parameter integer CLOCKS_PER_BIT = 16
);
  reg clk = 1'b0;
  always #5 clk = ~clk;
  reg rst_n = 1'b0;
  reg start = 1'b0;
  reg [7:0] data = 8'd0;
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

  task tick;
    begin
      @(posedge clk);
      #1;
    end
  endtask

  task check;
    input expected_tx;
    input expected_busy;
    input integer byte_value;
    input integer bit_number;
    input integer tick_number;
    begin
      if (tx !== expected_tx || busy !== expected_busy) begin
        $display("byte=%02x bit=%0d tick=%0d: tx=%b busy=%b, expected %b/%b", byte_value,
                 bit_number, tick_number, tx, busy, expected_tx, expected_busy);
        $stop;
      end
    end
  endtask

  initial begin : test_main
    integer byte_value;
    integer bit_number;
    integer tick_number;
    reg expected_bit;

    start = 1'b1;
    tick();
    check(1'b1, 1'b0, -1, -1, -1);
    @(negedge clk);
    rst_n = 1'b1;
    start = 1'b0;

    for (byte_value = 0; byte_value < 256; byte_value = byte_value + 1) begin
      @(negedge clk);
      data  = byte_value[7:0];
      start = 1'b1;
      tick();
      @(negedge clk);
      start = 1'b0;
      for (bit_number = 0; bit_number < 10; bit_number = bit_number + 1) begin
        if (bit_number == 0) expected_bit = 1'b0;
        else if (bit_number == 9) expected_bit = 1'b1;
        else expected_bit = data[bit_number-1];
        for (tick_number = 0; tick_number < CLOCKS_PER_BIT; tick_number = tick_number + 1) begin
          check(expected_bit, 1'b1, byte_value, bit_number, tick_number);
          tick();
        end
      end
      check(1'b1, 1'b0, byte_value, 10, 0);
    end

    @(negedge clk);
    start = 1'b1;
    tick();
    @(negedge clk);
    start = 1'b0;
    repeat (20) tick();
    @(negedge clk);
    rst_n = 1'b0;
    start = 1'b1;
    if (busy !== 1'b1) begin
      $display("reset acted before a clock edge");
      $stop;
    end
    tick();
    check(1'b1, 1'b0, -1, -1, -1);
    $display("UART: 256 frames and synchronous reset passed (%0d clocks/bit)", CLOCKS_PER_BIT);
    $finish;
  end
endmodule
