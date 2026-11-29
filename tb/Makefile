.PHONY: test clean

VERILATOR ?= verilator
BUILD := build

test: $(BUILD)/uart16/Vtb_uart_tx $(BUILD)/uart27/Vtb_uart_tx
	$(BUILD)/uart16/Vtb_uart_tx
	$(BUILD)/uart27/Vtb_uart_tx

$(BUILD)/uart16/Vtb_uart_tx: tb_uart_tx.v ../rtl/uart_tx.v
	mkdir -p $(BUILD)/uart16
	$(VERILATOR) --binary --timing --language 1364-2005 --top-module tb_uart_tx -GCLOCKS_PER_BIT=16 --Mdir $(BUILD)/uart16 -o Vtb_uart_tx $^

$(BUILD)/uart27/Vtb_uart_tx: tb_uart_tx.v ../rtl/uart_tx.v
	mkdir -p $(BUILD)/uart27
	$(VERILATOR) --binary --timing --language 1364-2005 --top-module tb_uart_tx -GCLOCKS_PER_BIT=27 --Mdir $(BUILD)/uart27 -o Vtb_uart_tx $^

clean:
	rm -rf $(BUILD)
