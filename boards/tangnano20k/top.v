// Tang Nano 20K demo: S1 resets; S2 sends "Hello, world!" over USB UART.
`default_nettype none

module tangnano20k_top (
    input  wire clk,
    input  wire rst_n,
    input  wire start_n,
    output wire uart_tx,
    output wire led_activity_n
);
  // Synchronize and debounce the active-low start button (2 ms at 27 MHz).
  reg start_meta = 1'b1;
  reg start_sync = 1'b1;
  reg start_stable = 1'b1;
  reg start_stable_prev = 1'b1;
  reg [15:0] debounce_count = 16'd0;
  localparam integer DEBOUNCE_LAST = 27_000_000 * 2 / 1000 - 1;

  always @(posedge clk) begin
    if (!rst_n) begin
      start_meta <= 1'b1;
      start_sync <= 1'b1;
      start_stable <= 1'b1;
      start_stable_prev <= 1'b1;
      debounce_count <= 16'd0;
    end else begin
      start_meta <= start_n;
      start_sync <= start_meta;
      start_stable_prev <= start_stable;
      if (start_sync == start_stable) begin
        debounce_count <= 16'd0;
      end else if (debounce_count == DEBOUNCE_LAST[15:0]) begin
        start_stable   <= start_sync;
        debounce_count <= 16'd0;
      end else begin
        debounce_count <= debounce_count + 16'd1;
      end
    end
  end

  wire start_pulse = start_stable_prev && !start_stable;
  wire uart_busy;
  reg uart_start = 1'b0;
  reg [3:0] message_index = 4'd0;
  reg [7:0] uart_data;
  reg led_state = 1'b1;

  localparam [1:0] IDLE = 2'd0;
  localparam [1:0] LAUNCH = 2'd1;
  localparam [1:0] WAIT_BUSY = 2'd2;
  localparam [1:0] WAIT_DONE = 2'd3;
  reg [1:0] send_state = IDLE;

  always @* begin
    case (message_index)
      4'd0: uart_data = "H";
      4'd1: uart_data = "e";
      4'd2: uart_data = "l";
      4'd3: uart_data = "l";
      4'd4: uart_data = "o";
      4'd5: uart_data = ",";
      4'd6: uart_data = " ";
      4'd7: uart_data = "w";
      4'd8: uart_data = "o";
      4'd9: uart_data = "r";
      4'd10: uart_data = "l";
      4'd11: uart_data = "d";
      4'd12: uart_data = "!";
      4'd13: uart_data = 8'h0D;  // carriage return
      4'd14: uart_data = 8'h0A;  // line feed
      default: uart_data = 8'h00;
    endcase
  end

  always @(posedge clk) begin
    if (!rst_n) begin
      led_state <= 1'b1;
      uart_start <= 1'b0;
      message_index <= 4'd0;
      send_state <= IDLE;
    end else begin
      uart_start <= 1'b0;
      case (send_state)
        IDLE:
        if (start_pulse) begin
          message_index <= 4'd0;
          led_state <= ~led_state;
          send_state <= LAUNCH;
        end
        LAUNCH: begin
          uart_start <= 1'b1;
          send_state <= WAIT_BUSY;
        end
        WAIT_BUSY: if (uart_busy) send_state <= WAIT_DONE;
        WAIT_DONE:
        if (!uart_busy) begin
          if (message_index == 4'd14) begin
            send_state <= IDLE;
          end else begin
            message_index <= message_index + 4'd1;
            send_state <= LAUNCH;
          end
        end
        default:   send_state <= IDLE;
      endcase
    end
  end

  uart_tx #(
      .CLOCKS_PER_BIT(27)
  ) transmitter (
      .clk(clk),
      .rst_n(rst_n),
      .start(uart_start),
      .data(uart_data),
      .tx(uart_tx),
      .busy(uart_busy)
  );

  assign led_activity_n = led_state;
endmodule
